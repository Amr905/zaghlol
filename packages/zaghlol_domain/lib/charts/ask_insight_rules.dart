// T-407 (CHARTS-PLUS §2.4, §4.3): pace and top-day rules for the Ask chips.
// Integer minor units of one currency, ids as strings, no double.

import '../budget/civil_date.dart';
import '../money/rounding.dart';
import 'compare_rules.dart';

/// "On pace" band: within +-3 % (BR-CHT / §9 #5).
const int paceBandBp = 300;

enum PaceState { faster, slower, onPace }

typedef PaceResult = ({PaceState state, int? bp});

/// Pace of [spent] after [elapsed] of [length] days. With a [budget] > 0 it is
/// measured against `ideal = budget * elapsed / length` (half away from
/// zero); otherwise against [prevSpent] (the previous cycle cut to the same
/// days). A zero base with spend > 0 is faster with no bp.
PaceResult paceState({
  required int spent,
  required int elapsed,
  required int length,
  int? budget,
  required int prevSpent,
}) {
  final int base;
  if (budget != null && budget > 0) {
    if (length < 1) throw ArgumentError('length must be at least 1');
    base = roundDiv(
      BigInt.from(budget) * BigInt.from(elapsed),
      BigInt.from(length),
      MoneyRounding.halfAwayFromZero,
    ).toInt();
  } else {
    base = prevSpent;
  }
  if (base <= 0) {
    return spent > 0
        ? (state: PaceState.faster, bp: null)
        : (state: PaceState.onPace, bp: null);
  }
  final bp = changeBp(spent, base);
  if (bp >= paceBandBp) return (state: PaceState.faster, bp: bp);
  if (bp <= -paceBandBp) return (state: PaceState.slower, bp: bp);
  return (state: PaceState.onPace, bp: bp);
}

final class PaceDriver {
  const PaceDriver(this.id, this.delta, this.trend, this.bp);
  final String id;
  final int delta;
  final CompareTrend trend;
  final int? bp;
}

/// Up to two categories behind a faster pace: delta > 0, changed by 10 % (or
/// new) and by 1 % of [spent] (A-82); biggest delta first, tie by id.
/// Empty unless [state] is faster.
List<PaceDriver> paceDrivers({
  required PaceState state,
  required Map<String, int> now,
  required Map<String, int> prev,
  required int spent,
}) {
  if (state != PaceState.faster) return const [];
  final out = <PaceDriver>[];
  for (final e in now.entries) {
    final p = prev[e.key] ?? 0;
    final delta = e.value - (p > 0 ? p : 0);
    if (e.value <= 0 || delta <= 0) continue;
    final c = compareChange(e.value, p);
    final big = c.trend == CompareTrend.isNew || (c.bp ?? 0) >= 1000;
    if (!big || delta * 100 < spent) continue;
    out.add(PaceDriver(e.key, delta, c.trend, c.bp));
  }
  out.sort((a, b) {
    final c = b.delta.compareTo(a.delta);
    return c != 0 ? c : a.id.compareTo(b.id);
  });
  return out.take(2).toList();
}

/// The day with the most spend among days with spend > 0; ties go to the
/// later day. Null when no day has spend.
CivilDate? topSpendDay(Iterable<({CivilDate day, int spent})> days) {
  ({CivilDate day, int spent})? best;
  for (final d in days) {
    if (d.spent <= 0) continue;
    if (best == null ||
        d.spent > best.spent ||
        (d.spent == best.spent && d.day > best.day)) {
      best = d;
    }
  }
  return best?.day;
}

/// The category with the largest positive total on a day (tie: smaller id).
String? topCategoryOfDay(Map<String, int> totals) {
  String? id;
  var top = 0;
  for (final e in totals.entries) {
    if (e.value <= 0) continue;
    if (e.value > top || (e.value == top && e.key.compareTo(id!) < 0)) {
      id = e.key;
      top = e.value;
    }
  }
  return id;
}
