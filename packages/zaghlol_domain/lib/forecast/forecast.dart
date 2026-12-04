import '../budget/civil_date.dart';
import '../money/money.dart';
import '../money/money_errors.dart';

/// Longest forecast horizon in days (FR-FCST-01).
const int maxForecastDays = 35;

/// A known due or an expected income on one civil day.
///
/// [id] identifies the source (recurring occurrence, payout, salary plan);
/// two items with the same id are one item (BR-FCST-03: never counted twice).
final class ForecastItem {
  const ForecastItem({
    required this.id,
    required this.date,
    required this.amount,
    this.estimated = false,
    this.label,
    this.originalDate,
  });

  final String id;
  final CivilDate date;

  /// Magnitude of the item; a negative amount is rejected by [buildForecast].
  final Money amount;

  /// True when the amount is an estimate (shown with "≈").
  final bool estimated;

  /// The user's name for the item (a bill, a subscription); null for the
  /// salary and payouts, which the screen names itself.
  final String? label;

  /// The real due date when it was in the past and [date] was moved to day 0
  /// (FU-510): the item is overdue. Null otherwise.
  final CivilDate? originalDate;

  /// True when the item is still owed from before today.
  bool get overdue => originalDate != null && originalDate! < date;
}

/// One day of the series: the estimated money left at the end of [date].
final class ForecastDay {
  const ForecastDay({
    required this.date,
    required this.left,
    required this.dues,
    required this.income,
    required this.hasEstimate,
  });

  final CivilDate date;
  final Money left;

  /// Dues counted on this day (without everyday spending).
  final Money dues;
  final Money income;

  /// True when any item of this day, or the everyday figure, is an estimate.
  final bool hasEstimate;
}

/// The forecast for one currency (BR-FCST-01).
final class ForecastResult {
  const ForecastResult({
    required this.days,
    required this.tightest,
    required this.belowThreshold,
    required this.dueItems,
    required this.incomeItems,
  });

  final List<ForecastDay> days;

  /// The day with the lowest estimate; the earliest one on a tie.
  final ForecastDay tightest;

  /// True when the tightest day is strictly below the warn threshold.
  final bool belowThreshold;

  /// Items actually counted, de-duplicated and date-ordered (FR-FCST-04).
  final List<ForecastItem> dueItems;
  final List<ForecastItem> incomeItems;
}

/// Builds the day-by-day series from [today] to [lastDay] inclusive.
///
/// left(0) = start - setAside - dues(today) + income(today) - 0 everyday
/// left(i) = left(i-1) - everyday - dues(d_i) + income(d_i)
///
/// Per currency: every amount must share [start]'s currency, otherwise
/// [CurrencyMismatch] is thrown. Items outside [today]..[lastDay] are
/// ignored. Items repeating an id count once (the first in input order).
/// Throws [ArgumentError] for a horizon outside 1..[maxForecastDays] or a
/// negative item/everyday/setAside amount.
ForecastResult buildForecast({
  required Money start,
  required CivilDate today,
  required CivilDate lastDay,
  required Iterable<ForecastItem> dues,
  required Iterable<ForecastItem> incomes,
  required Money setAside,
  required Money everydayPerDay,
  required Money warnBelow,
  bool everydayIsEstimate = true,
}) {
  final currency = start.currency;
  final length = lastDay.difference(today) + 1;
  if (length < 1 || length > maxForecastDays) {
    throw ArgumentError('forecast horizon must be 1..$maxForecastDays days');
  }
  void same(Money m) {
    if (m.currency != currency) throw CurrencyMismatch(currency, m.currency);
  }

  same(setAside);
  same(everydayPerDay);
  same(warnBelow);
  if (setAside.isNegative || everydayPerDay.isNegative) {
    throw ArgumentError('amount must not be negative');
  }

  List<ForecastItem> clean(Iterable<ForecastItem> items) {
    final seen = <String>{};
    final out = <ForecastItem>[];
    for (final item in items) {
      same(item.amount);
      if (item.amount.isNegative) {
        throw ArgumentError('amount must not be negative');
      }
      if (item.date < today || item.date > lastDay) continue;
      if (!seen.add(item.id)) continue;
      out.add(item);
    }
    // Stable: List.sort is not stable, so tie-break on input position.
    final order = {for (var i = 0; i < out.length; i++) out[i]: i};
    out.sort((a, b) {
      final c = a.date.compareTo(b.date);
      return c != 0 ? c : order[a]!.compareTo(order[b]!);
    });
    return out;
  }

  final dueItems = clean(dues);
  final incomeItems = clean(incomes);

  final dueByDay = List<Money>.filled(length, Money.zero(currency));
  final incByDay = List<Money>.filled(length, Money.zero(currency));
  final estByDay = List<bool>.filled(length, everydayIsEstimate);
  for (final d in dueItems) {
    final i = d.date.difference(today);
    dueByDay[i] += d.amount;
    if (d.estimated) estByDay[i] = true;
  }
  for (final d in incomeItems) {
    final i = d.date.difference(today);
    incByDay[i] += d.amount;
    if (d.estimated) estByDay[i] = true;
  }

  final days = <ForecastDay>[];
  var left = start;
  for (var i = 0; i < length; i++) {
    if (i == 0) {
      left = left - setAside;
    } else {
      left = left - everydayPerDay;
    }
    left = left - dueByDay[i] + incByDay[i];
    days.add(
      ForecastDay(
        date: today.plusDays(i),
        left: left,
        dues: dueByDay[i],
        income: incByDay[i],
        hasEstimate: estByDay[i],
      ),
    );
  }

  var tightest = days.first;
  for (final d in days) {
    if (d.left < tightest.left) tightest = d;
  }
  return ForecastResult(
    days: List.unmodifiable(days),
    tightest: tightest,
    belowThreshold: tightest.left < warnBelow,
    dueItems: List.unmodifiable(dueItems),
    incomeItems: List.unmodifiable(incomeItems),
  );
}
