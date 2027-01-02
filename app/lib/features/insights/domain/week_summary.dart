// The weekly summary (FR-NTF-01) as the app shows it: the same seven days and
// the same figures as the Friday notification. Pure Dart; one entry per
// currency, never summed across currencies.

import 'package:zaghlol_domain/zaghlol_domain.dart';

import 'chart_models.dart';

/// The seven local days ending the day before [today]. Run on a Friday, that
/// is Friday to Thursday.
ChartPeriod weeklySummaryPeriod(CivilDate today) =>
    ChartPeriod(today.plusDays(-7), today.plusDays(-1));

/// The Friday on or before [day]: the day a summary goes out.
CivilDate summaryFridayOn(CivilDate day) =>
    day.plusDays(-((day.epochDay + 3 - 4) % 7)); // Mon = 0, Fri = 4

/// The Friday a route asked for ([day], `YYYY-MM-DD`), never later than the
/// newest summary; the newest one when [day] is null or not a date.
CivilDate summaryFridayFor(String? day, CivilDate today) {
  final latest = summaryFridayOn(today);
  final asked = day == null ? null : CivilDate.tryParse(day);
  if (asked == null) return latest;
  final friday = summaryFridayOn(asked);
  return friday > latest ? latest : friday;
}

/// One currency's week.
final class WeekSummary {
  const WeekSummary({
    required this.donut,
    required this.daily,
    required this.previousSpent,
    this.previousDonut,
  });

  final CategoryDonut donut;

  /// Spend of each of the seven days, first day first (minor units).
  final List<int> daily;

  /// The seven days before.
  final Money previousSpent;
  final CategoryDonut? previousDonut;

  /// The figure the notification quotes.
  Money get spent => donut.total;
}
