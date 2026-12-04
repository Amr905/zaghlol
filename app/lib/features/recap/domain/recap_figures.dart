// T-394 (PLAN-AHEAD, D-106; FR-RCP-01/06, plan-ahead.md §3.6): the pure
// figure rules of the recap builder and the payload of a stored recap. Pure
// Dart, integer minor units only; the 10 000x products use BigInt so a huge
// amount cannot overflow. The payload holds figures and ids, never text.

import 'package:zaghlol_domain/zaghlol_domain.dart';

/// Payload schema version.
const int recapPayloadVersion = 1;

/// Longest merchant key kept in a payload.
const int recapMerchantKeyMax = 80;

/// Saved share of income in basis points (toward zero); null without income.
/// Negative when more was spent than earned.
int? savedBps(Money income, Money netSpend) {
  if (income.currency != netSpend.currency) {
    throw ArgumentError('recap figures mix currencies');
  }
  if (income.minor <= 0) return null;
  return _bps(income.minor - netSpend.minor, income.minor);
}

/// Change of [current] against [previous] in basis points (toward zero);
/// null when there was nothing to compare with.
int? changeBps(int current, int previous) {
  if (previous <= 0) return null;
  return _bps(current - previous, previous);
}

/// Largest basis-point figure kept (a change from 1 minor unit to a huge one
/// would otherwise overflow).
const int recapBpsLimit = 1 << 31;

int _bps(int part, int whole) {
  final v = BigInt.from(part) * BigInt.from(10000) ~/ BigInt.from(whole);
  final limit = BigInt.from(recapBpsLimit);
  return (v > limit ? limit : (v < -limit ? -limit : v)).toInt();
}

/// Days of [txns] in [currency] with at least one posted or pending row that
/// is not an internal transfer.
int daysWithData(Iterable<CycleTxn> txns, Currency currency) {
  final days = <int>{};
  for (final t in txns) {
    if (t.amount.currency != currency || t.isInternal || t.isDeleted) continue;
    if (t.status != CycleStatus.posted && t.status != CycleStatus.pending) {
      continue;
    }
    days.add(t.date.epochDay);
  }
  return days.length;
}

/// 1 = Monday .. 7 = Sunday.
int weekdayOf(CivilDate d) => (d.epochDay + 3) % 7 + 1;

/// The weekday with the lowest average spend per occurrence in [cycle]
/// ([spendByDay]: 1-based cycle day to net spend, see `netSpendByDay`). Ties
/// go to the earlier weekday. Null for an empty cycle.
int? quietestWeekday(Cycle cycle, Map<int, int> spendByDay) {
  final sum = List<int>.filled(8, 0);
  final count = List<int>.filled(8, 0);
  for (var n = 1; n <= cycle.length; n++) {
    final w = weekdayOf(cycle.start.plusDays(n - 1));
    sum[w] += spendByDay[n] ?? 0;
    count[w]++;
  }
  int? best;
  for (var w = 1; w <= 7; w++) {
    if (count[w] == 0) continue;
    if (best == null ||
        BigInt.from(sum[w]) * BigInt.from(count[best]) <
            BigInt.from(sum[best]) * BigInt.from(count[w])) {
      best = w;
    }
  }
  return best;
}

/// The most visited merchant among [keys] (one entry per transaction; null
/// or empty keys are unnamed and skipped). Ties go to the smaller key.
({String key, int visits})? topMerchant(Iterable<String?> keys) {
  final counts = <String, int>{};
  for (final k in keys) {
    if (k == null || k.isEmpty) continue;
    counts[k] = (counts[k] ?? 0) + 1;
  }
  String? best;
  for (final e in counts.entries) {
    final b = best;
    if (b == null ||
        e.value > counts[b]! ||
        (e.value == counts[b] && e.key.compareTo(b) < 0)) {
      best = e.key;
    }
  }
  return best == null ? null : (key: best, visits: counts[best]!);
}

/// The category with the largest absolute change against the previous period,
/// among categories that had spend in the previous one ([current] and
/// [previous]: net spend per category id; the uncategorised bucket is
/// ignored). Ties go to the smaller id. Null when nothing changed.
({String id, int bps})? biggestCategoryChange(
  Map<String, int> current,
  Map<String, int> previous,
) {
  String? best;
  var bestAbs = 0;
  for (final e in previous.entries) {
    if (e.key == CycleTotals.noCategory || e.value <= 0) continue;
    final delta = (current[e.key] ?? 0) - e.value;
    final abs = delta.abs();
    if (abs == 0) continue;
    if (abs > bestAbs || (abs == bestAbs && e.key.compareTo(best!) < 0)) {
      best = e.key;
      bestAbs = abs;
    }
  }
  if (best == null) return null;
  final bps = changeBps(current[best] ?? 0, previous[best]!);
  return bps == null ? null : (id: best, bps: bps);
}

/// What a stored recap row holds: [RecapFigures] plus the cycle end.
final class RecapPayload {
  const RecapPayload({required this.cycleEnd, required this.figures});

  /// The last day of the recap's cycle.
  final CivilDate cycleEnd;
  final RecapFigures figures;

  Map<String, Object?> toJson() {
    final f = figures;
    return {
      'v': recapPayloadVersion,
      'end': cycleEnd.toIso(),
      'income': f.income.minor,
      'spend': f.netSpend.minor,
      'over': f.overBudget,
      'days': f.daysWithData,
      'saved_bps': f.savedBps,
      'best_bps': f.previousBestSavedBps,
      'merchant': f.topMerchantKey,
      'visits': f.topMerchantVisits,
      'weekday': f.quietestWeekday,
      'cat': f.categoryChangeId,
      'cat_bps': f.categoryChangeBps,
      'goals': f.goalEntriesTotal?.minor,
    };
  }

  /// Null for anything that is not a version-1 payload.
  static RecapPayload? tryFromJson(
    Map<String, Object?> json,
    Currency currency,
  ) {
    int? i(String k) => json[k] is int ? json[k]! as int : null;
    String? s(String k) => json[k] is String ? json[k]! as String : null;
    if (json['v'] != recapPayloadVersion) return null;
    final end = CivilDate.tryParse(s('end') ?? '');
    final income = i('income');
    final spend = i('spend');
    final days = i('days');
    final over = json['over'];
    if (end == null || income == null || spend == null || days == null) {
      return null;
    }
    if (over is! bool) return null;
    final goals = i('goals');
    try {
      return _build(json, end, income, spend, days, over, goals, currency);
    } on Object {
      return null;
    }
  }

  static RecapPayload _build(
    Map<String, Object?> json,
    CivilDate end,
    int income,
    int spend,
    int days,
    bool over,
    int? goals,
    Currency currency,
  ) {
    int? i(String k) => json[k] is int ? json[k]! as int : null;
    String? s(String k) => json[k] is String ? json[k]! as String : null;
    return RecapPayload(
      cycleEnd: end,
      figures: RecapFigures(
        income: Money(currency, income),
        netSpend: Money(currency, spend),
        overBudget: over,
        daysWithData: days,
        savedBps: i('saved_bps'),
        previousBestSavedBps: i('best_bps'),
        topMerchantKey: s('merchant'),
        topMerchantVisits: i('visits') ?? 0,
        quietestWeekday: i('weekday'),
        categoryChangeId: s('cat'),
        categoryChangeBps: i('cat_bps'),
        goalEntriesTotal: goals == null ? null : Money(currency, goals),
      ),
    );
  }
}
