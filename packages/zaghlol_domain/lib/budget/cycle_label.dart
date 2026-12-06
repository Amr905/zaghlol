// T-247 (D-82): the calendar month a payday cycle is named after. A cycle
// that starts on day 21 or later is the next month's ("payday 24 Nov" opens
// the December cycle); one that starts on day 1..20 is named by its own
// month. Pure; every screen that shows a cycle as a month goes through here.

import 'civil_date.dart';
import 'payday_schedule.dart';

/// The first day of a cycle that belongs to the next month (D-82).
const int cycleNextMonthFromDay = 21;

/// A named calendar month.
typedef CycleMonth = ({int year, int month});

/// The month a cycle that starts on [cycleStart] is named after.
CycleMonth cycleLabelMonth(CivilDate cycleStart) {
  if (cycleStart.day < cycleNextMonthFromDay) {
    return (year: cycleStart.year, month: cycleStart.month);
  }
  return cycleStart.month == 12
      ? (year: cycleStart.year + 1, month: 1)
      : (year: cycleStart.year, month: cycleStart.month + 1);
}

/// The cycle named after [month] of [year] (D-82), or null when none of the
/// cycles around the middle of that month is (an odd payday history, e.g. an
/// era change skipped the name).
Cycle? cycleNamed(PaydaySchedule schedule, int year, int month) {
  final mid = schedule.cycleOn(CivilDate(year, month, 15));
  for (final c in [mid, schedule.before(mid), schedule.after(mid)]) {
    final m = cycleLabelMonth(c.start);
    if (m.year == year && m.month == month) return c;
  }
  return null;
}
