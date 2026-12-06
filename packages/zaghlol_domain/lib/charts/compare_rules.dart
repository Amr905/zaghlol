// T-407 (CHARTS-PLUS §2.4): the pure maths behind compare. Integer minor
// units of one currency per call, ids as strings, no double, no logging.

import '../money/rounding.dart';

/// (now - then) / |then| in basis points, rounded half away from zero.
/// [then] must not be zero (callers branch first).
int changeBp(int now, int then) {
  if (then == 0) throw ArgumentError('then must not be zero');
  final diff = BigInt.from(now) - BigInt.from(then);
  // Magnitude first, then the sign: identical to the old `deltaBp`, also for
  // results beyond the int range (clamped the same way).
  final q = roundDiv(
    diff.abs() * BigInt.from(10000),
    BigInt.from(then).abs(),
    MoneyRounding.halfAwayFromZero,
  ).toInt();
  return diff.isNegative ? -q : q;
}

/// Mean of [sum] over [n] periods (n >= 1), halves away from zero (BR-CHT-03).
int meanMinor(int sum, int n) {
  if (n < 1) throw ArgumentError('n must be at least 1');
  return roundDiv(
    BigInt.from(sum),
    BigInt.from(n),
    MoneyRounding.halfAwayFromZero,
  ).toInt();
}

enum CompareTrend { up, down, same, isNew, gone }

/// A change of this many basis points or more (1,000 %) is shown as new.
const int compareNewFromBp = 100000;

/// How [now] moved against [then] (BR-CHT-04). Both zero (or negative) is
/// `same` with no bp; callers don't list such items.
({CompareTrend trend, int? bp}) compareChange(int now, int then) {
  if (then <= 0) {
    return now > 0
        ? (trend: CompareTrend.isNew, bp: null)
        : (trend: CompareTrend.same, bp: null);
  }
  if (now <= 0) return (trend: CompareTrend.gone, bp: -10000);
  final bp = changeBp(now, then);
  if (bp.abs() >= compareNewFromBp) {
    return (trend: CompareTrend.isNew, bp: null);
  }
  if (bp == 0) return (trend: CompareTrend.same, bp: 0);
  return (trend: bp > 0 ? CompareTrend.up : CompareTrend.down, bp: bp);
}

/// One drawn group; [id] null is "Other". '' is uncategorised.
final class CompareGroup {
  const CompareGroup(this.id, this.now, this.then);
  final String? id;
  final int now;
  final int then;

  @override
  bool operator ==(Object other) =>
      other is CompareGroup &&
      other.id == id &&
      other.now == now &&
      other.then == then;

  @override
  int get hashCode => Object.hash(id, now, then);

  @override
  String toString() => 'CompareGroup($id, $now, $then)';
}

/// Ranks P items by `now` desc (tie: id), then C-only items by `then` desc
/// (tie: id); the first [maxGroups] stay named and the rest fold into one
/// Other group on both sides. Sides <= 0 count as absent. Other is last and
/// only present when something was folded.
List<CompareGroup> groupForCompare(
  Map<String, int> now,
  Map<String, int> then, {
  required int maxGroups,
}) {
  final n = {
    for (final e in now.entries)
      if (e.value > 0) e.key: e.value,
  };
  final t = {
    for (final e in then.entries)
      if (e.value > 0) e.key: e.value,
  };
  final pIds = n.keys.toList()
    ..sort((a, b) {
      final c = n[b]!.compareTo(n[a]!);
      return c != 0 ? c : a.compareTo(b);
    });
  final cIds = t.keys.where((k) => !n.containsKey(k)).toList()
    ..sort((a, b) {
      final c = t[b]!.compareTo(t[a]!);
      return c != 0 ? c : a.compareTo(b);
    });
  final ids = [...pIds, ...cIds];
  final cap = maxGroups < 0 ? 0 : maxGroups;
  final out = <CompareGroup>[
    for (final id in ids.take(cap)) CompareGroup(id, n[id] ?? 0, t[id] ?? 0),
  ];
  var restNow = 0;
  var restThen = 0;
  for (final id in ids.skip(cap)) {
    restNow += n[id] ?? 0;
    restThen += t[id] ?? 0;
  }
  if (ids.length > cap) out.add(CompareGroup(null, restNow, restThen));
  return out;
}

enum HeadlineKind { flat, changed }

/// How the rest of the groups moved against the winner (same thresholds).
enum RestTrend { up, down, close }

final class CompareHeadline {
  const CompareHeadline.flat()
    : kind = HeadlineKind.flat,
      id = null,
      delta = 0,
      trend = null,
      bp = null,
      rest = null;
  const CompareHeadline.changed({
    required this.id,
    required this.delta,
    required this.trend,
    required this.bp,
    required this.rest,
  }) : kind = HeadlineKind.changed;

  final HeadlineKind kind;
  final String? id;
  final int delta;
  final CompareTrend? trend;
  final int? bp;
  final RestTrend? rest;
}

bool _passes(
  int delta,
  int now,
  int then,
  int minBp,
  int bigger,
  int permille,
) {
  final c = compareChange(now, then);
  final big = c.trend == CompareTrend.isNew || (c.bp ?? 0).abs() >= minBp;
  return big &&
      BigInt.from(delta).abs() * BigInt.from(1000) >=
          BigInt.from(permille) * BigInt.from(bigger);
}

/// BR-CHT-05 / A-82: the named group (never Other; '' can win) with the
/// largest |now - then| (tie: larger now, then id), when it changed by
/// [minBp] and by [minTotalPermille] of the larger total. Else flat.
CompareHeadline headline(
  List<CompareGroup> groups, {
  int minBp = 1000,
  int minTotalPermille = 10,
}) {
  final totalNow = groups.fold<int>(0, (a, g) => a + g.now);
  final totalThen = groups.fold<int>(0, (a, g) => a + g.then);
  if (totalNow <= 0) return const CompareHeadline.flat();
  final bigger = totalNow > totalThen ? totalNow : totalThen;
  CompareGroup? best;
  for (final g in groups) {
    if (g.id == null) continue;
    if (best == null) {
      best = g;
      continue;
    }
    final d = (g.now - g.then).abs().compareTo((best.now - best.then).abs());
    final better = d != 0
        ? d > 0
        : (g.now != best.now
              ? g.now > best.now
              : g.id!.compareTo(best.id!) < 0);
    if (better) best = g;
  }
  if (best == null) return const CompareHeadline.flat();
  final delta = best.now - best.then;
  if (!_passes(delta, best.now, best.then, minBp, bigger, minTotalPermille)) {
    return const CompareHeadline.flat();
  }
  final c = compareChange(best.now, best.then);
  var restNow = 0;
  var restThen = 0;
  for (final g in groups) {
    if (identical(g, best)) continue;
    restNow += g.now;
    restThen += g.then;
  }
  final restDelta = restNow - restThen;
  final RestTrend rest;
  if (restThen <= 0 && restNow <= 0) {
    rest = RestTrend.close;
  } else if (restDelta != 0 &&
      _passes(restDelta, restNow, restThen, minBp, bigger, minTotalPermille)) {
    rest = restDelta > 0 ? RestTrend.up : RestTrend.down;
  } else {
    rest = RestTrend.close;
  }
  return CompareHeadline.changed(
    id: best.id,
    delta: delta,
    trend: c.trend,
    bp: c.bp,
    rest: rest,
  );
}
