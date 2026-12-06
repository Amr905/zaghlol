// T-420 (charts-plus UX §1.5): the real names of the two periods, for the
// legend, the tooltip, the line and the control. A single budget or calendar
// month is named by its month (D-82 for a payday cycle); the year shows only
// when the two are in different years. Any other period is its date range.

import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../../../core/l10n/date_format.dart';
import '../../../application/chart_compare_providers.dart';
import '../../../domain/chart_compare_periods.dart';
import '../../../domain/chart_models.dart';
import '../../../domain/chart_period_selection.dart';
import '../chart_period_text.dart';
import 'compare_cases.dart';

final class CompareNames {
  const CompareNames({
    required this.now,
    required this.then,
    required this.thenInSentence,
    required this.singleMonth,
  });

  /// The shown period's name ("December").
  final String now;

  /// The compared period's name for the legend and tooltip ("November",
  /// "Average of 3 months").
  final String then;

  /// The compared period inside a sentence ("November", "your average").
  final String thenInSentence;

  /// The shown period is one budget or calendar month.
  final bool singleMonth;

  CompareKindCase get kindCase =>
      singleMonth ? CompareKindCase.month : CompareKindCase.other;

  static bool isSingleMonth(ResolvedChartPeriod r) =>
      r.kind == ChartPeriodKind.cycle || r.kind == ChartPeriodKind.month;

  static ({int year, int month}) _label(ChartPeriod p, bool cycle) {
    if (cycle) {
      final m = cycleLabelMonth(p.from);
      return (year: m.year, month: m.month);
    }
    return (year: p.from.year, month: p.from.month);
  }

  static String _monthName(
    ChartPeriodText t,
    ({int year, int month}) m, {
    required bool withYear,
  }) => withYear
      ? ZDateFormat.monthYear(DateTime(m.year, m.month), t.lang, t.digits)
      : ZDateFormat.cycleMonthName(CivilDate(m.year, m.month, 1), t.lang);

  /// The average's count label ("3 months").
  static String averageName(ChartPeriodText t, int months) =>
      t.l.insightsCompareAverage(
        t.l.insightsChartsMonthsCount(months, t.digits.render('$months')),
      );

  static CompareNames of(
    ChartPeriodText t,
    ResolvedChartPeriod resolved,
    CompareData data,
  ) {
    final single = isSingleMonth(resolved);
    final avg = data.basis == CompareBasis.average;
    final thenPeriod = data.thenPeriods.first;
    final String now;
    final String then;
    if (single) {
      final cycle = resolved.kind == ChartPeriodKind.cycle;
      final p = _label(resolved.period, cycle);
      final c = _label(thenPeriod, cycle);
      final withYear = !avg && p.year != c.year;
      now = _monthName(t, p, withYear: withYear);
      then = avg
          ? averageName(t, data.countedPeriods)
          : _monthName(t, c, withYear: withYear);
    } else {
      now = t.range(resolved.period);
      then = avg ? averageName(t, data.countedPeriods) : t.range(thenPeriod);
    }
    final inSentence = avg
        ? (t.lang == 'en'
              ? t.l.insightsLegendAverage.toLowerCase()
              : t.l.insightsLegendAverage)
        : then;
    return CompareNames(
      now: now,
      then: then,
      thenInSentence: inSentence,
      singleMonth: single,
    );
  }
}
