import '../budget/civil_date.dart';
import '../money/money.dart';

/// Milestone run lengths (D-105); each fires once per run.
const List<int> streakMilestones = [7, 14, 30];

/// Days older than this many days before yesterday are skipped, not guessed.
const int streakMaxCloseDays = 35;

/// Whether a day counts (BR-STK-01): spend at or under the limit the user
/// saw that morning. A negative limit is treated as zero. Both amounts must
/// share a currency (a mismatch throws, as with all [Money] arithmetic).
bool dayKept({required Money limit, required Money spend}) {
  final cap = limit.minor < 0 ? Money.zero(limit.currency) : limit;
  return spend <= cap;
}

/// One written (closed) day.
final class StreakDay {
  const StreakDay(this.date, this.kept);
  final CivilDate date;
  final bool kept;

  @override
  bool operator ==(Object other) =>
      other is StreakDay && other.date == date && other.kept == kept;

  @override
  int get hashCode => Object.hash(date, kept);
}

Map<int, bool> _index(Iterable<StreakDay> days) => {
  for (final d in days) d.date.epochDay: d.kept,
};

/// Consecutive kept days ending [yesterday]. A missing (unwritten) day or a
/// missed day ends the run; days after [yesterday] (today) are ignored.
int currentRun(Iterable<StreakDay> days, CivilDate yesterday) {
  final byDay = _index(days);
  var run = 0;
  var cursor = yesterday.epochDay;
  while (byDay[cursor] == true) {
    run++;
    cursor--;
  }
  return run;
}

/// Longest run of consecutive kept written days.
int longestRun(Iterable<StreakDay> days) {
  final byDay = _index(days);
  final starts = byDay.entries.where((e) => e.value).map((e) => e.key);
  var best = 0;
  for (final s in starts) {
    if (byDay[s - 1] == true) continue; // not the start of a run
    var len = 0;
    while (byDay[s + len] == true) {
      len++;
    }
    if (len > best) best = len;
  }
  return best;
}

/// `streak.best` only grows.
int bestRun({required int previousBest, required Iterable<StreakDay> days}) {
  final l = longestRun(days);
  return l > previousBest ? l : previousBest;
}

/// Milestones reached by [run] that have not fired yet in this run.
List<int> newStreakMilestones({required int run, required Set<int> fired}) => [
  for (final m in streakMilestones)
    if (run >= m && !fired.contains(m)) m,
];

/// Days to close, oldest first: from the day after [lastClosed] (or the
/// bound when null or older) up to [yesterday].
List<CivilDate> daysToClose({
  required CivilDate? lastClosed,
  required CivilDate yesterday,
}) {
  final floor = yesterday.plusDays(-(streakMaxCloseDays - 1));
  var start = lastClosed == null ? floor : lastClosed.plusDays(1);
  if (start < floor) start = floor;
  return [for (var d = start; d <= yesterday; d = d.plusDays(1)) d];
}

/// State of one dot on the Home card. [today] is the open day (not judged
/// yet) and [future] a day still to come (T-392, FU-493; C-39).
enum StreakDot { kept, missed, none, today, future }

/// The last 7 days ending [yesterday], oldest first.
List<StreakDot> lastSevenDots(Iterable<StreakDay> days, CivilDate yesterday) {
  final byDay = _index(days);
  return [
    for (var i = 6; i >= 0; i--)
      switch (byDay[yesterday.epochDay - i]) {
        true => StreakDot.kept,
        false => StreakDot.missed,
        null => StreakDot.none,
      },
  ];
}

/// ISO weekday (1 = Monday .. 7 = Sunday) of [date].
int civilIsoWeekday(CivilDate date) => ((date.epochDay + 3) % 7) + 1;

/// The 7-day strip of the Home card: the week that holds [today], starting on
/// [weekStartIso] (ISO weekday, 6 = Saturday for Egypt), oldest first. Days
/// before [today] show their written verdict (or [StreakDot.none]), [today]
/// is [StreakDot.today] and later days [StreakDot.future].
List<StreakDot> weekStrip(
  Iterable<StreakDay> days,
  CivilDate today, {
  int weekStartIso = 6,
}) {
  if (weekStartIso < 1 || weekStartIso > 7) {
    throw ArgumentError('weekStartIso must be 1..7');
  }
  final back = (civilIsoWeekday(today) - weekStartIso + 7) % 7;
  final first = today.plusDays(-back);
  final byDay = _index(days);
  return [
    for (var i = 0; i < 7; i++)
      switch (first.plusDays(i)) {
        final d when d == today => StreakDot.today,
        final d when d > today => StreakDot.future,
        final d => switch (byDay[d.epochDay]) {
          true => StreakDot.kept,
          false => StreakDot.missed,
          null => StreakDot.none,
        },
      },
  ];
}
