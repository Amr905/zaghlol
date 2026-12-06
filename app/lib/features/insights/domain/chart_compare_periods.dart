// T-413 (charts-plus §2.2, BR-CHT-01/02, A-80): which periods a chart is
// compared with. Pure Dart; each period comes from the payday schedule, only
// the elapsed-day count is carried across (EC-86). Nothing here logs.

import 'package:zaghlol_domain/zaghlol_domain.dart';

import 'chart_models.dart';
import 'chart_period_selection.dart';

/// What the chart is compared with. The names are the stored text of
/// `charts.compare`.
enum CompareBasis { previous, average, lastYear }

/// The compared period(s). [periods] holds one period, or 2..3 for the
/// average; [capped] is true when the open period made each one shorter.
final class CompareTarget {
  const CompareTarget(this.periods, {required this.capped});

  final List<ChartPeriod> periods;
  final bool capped;
}

bool _isOpen(ResolvedChartPeriod r, CivilDate today) =>
    r.period.from <= today && today <= r.period.to;

/// [c] cut to the days elapsed in the open period (to-date against to-date);
/// unchanged when the period is closed or [c] is not longer.
ChartPeriod cutToElapsed(
  ChartPeriod c,
  ResolvedChartPeriod r,
  CivilDate today,
) {
  if (!_isOpen(r, today)) return c;
  final elapsed = today.difference(r.period.from) + 1;
  final end = c.from.plusDays(elapsed - 1);
  return end < c.to ? ChartPeriod(c.from, end) : c;
}

/// The same day one year back; 29 Feb becomes 28 Feb.
CivilDate _yearBack(CivilDate d) {
  final y = d.year - 1;
  final last = CivilDate.daysInMonth(y, d.month);
  return CivilDate(y, d.month, d.day > last ? last : d.day);
}

/// The periods [b] compares [r] with on [today], or null when [b] is not
/// offered for this period. [firstDataDay] is the local day of the first
/// counted transaction (any currency), null when there is none.
///
/// "previous" is always a target here; whether it has data is the compare
/// query's answer (it runs it anyway).
CompareTarget? compareTarget(
  CompareBasis b,
  ResolvedChartPeriod r,
  CivilDate today,
  PaydaySchedule s, {
  required CivilDate? firstDataDay,
}) {
  switch (b) {
    case CompareBasis.previous:
      return CompareTarget([r.previous], capped: r.previousCapped);
    case CompareBasis.average:
      if (firstDataDay == null) return null;
      final List<ChartPeriod> priors;
      if (r.kind == ChartPeriodKind.cycle) {
        priors = [];
        var c = r.cycle!;
        for (var i = 0; i < ChartThresholds.averageMaxCycles; i++) {
          c = s.before(c);
          priors.add(ChartPeriod.cycle(c));
        }
      } else if (r.kind == ChartPeriodKind.month) {
        priors = [];
        var idx = r.period.from.year * 12 + r.period.from.month - 1;
        for (var i = 0; i < ChartThresholds.averageMaxCycles; i++) {
          idx -= 1;
          priors.add(ChartPeriod.month(idx ~/ 12, idx % 12 + 1));
        }
      } else {
        return null;
      }
      // A period counts only when the data starts on or before its first day
      // (the monthVsAverage rule, EC-23).
      final counted = [
        for (final c in priors)
          if (firstDataDay <= c.from) cutToElapsed(c, r, today),
      ];
      if (counted.length < ChartThresholds.averageMinCycles) return null;
      return CompareTarget(counted, capped: _isOpen(r, today));
    case CompareBasis.lastYear:
      if (firstDataDay == null) return null;
      final ChartPeriod c;
      if (r.kind == ChartPeriodKind.cycle) {
        final label = cycleLabelMonth(r.period.from);
        final named = cycleNamed(s, label.year - 1, label.month);
        if (named == null) return null;
        c = ChartPeriod.cycle(named);
      } else if (r.kind == ChartPeriodKind.month) {
        c = ChartPeriod.month(r.period.from.year - 1, r.period.from.month);
      } else {
        c = ChartPeriod(_yearBack(r.period.from), _yearBack(r.period.to));
      }
      if (firstDataDay > c.from) return null;
      final cut = cutToElapsed(c, r, today);
      // Same dates as "previous" (this year, last 12 months): hidden (UX-D-19).
      if (c == r.previous ||
          c == r.previousFull ||
          cut == r.previous ||
          cut == r.previousFull) {
        return null;
      }
      return CompareTarget([cut], capped: cut != c);
  }
}
