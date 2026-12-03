import '../budget/civil_date.dart';
import '../budget/payday_schedule.dart';
import '../money/currency.dart';
import '../money/money.dart';
import '../money/rounding.dart';

/// How a goal entry moved progress (FR-GOAL-02).
enum GoalEntryKind { manual, transaction, withdraw }

/// One dated progress entry of a goal. [minor] is a positive amount in the
/// goal's currency (or milligrams for a gold goal); [kind] gives the sign.
final class GoalEntry {
  GoalEntry({required this.date, required this.kind, required this.minor}) {
    if (minor < 0) throw ArgumentError('entry amount must not be negative');
  }

  final CivilDate date;
  final GoalEntryKind kind;
  final int minor;

  int get signed => kind == GoalEntryKind.withdraw ? -minor : minor;
}

/// What the set-aside rule needs to know about a goal (BR-GOAL-01).
final class GoalPlan {
  const GoalPlan({
    required this.currency,
    required this.planned,
    required this.reserve,
    required this.active,
    required this.linked,
    this.isGold = false,
  });

  /// Currency of the goal (ignored for gold goals).
  final Currency currency;

  /// Planned contribution per cycle; zero when none.
  final Money planned;

  /// The per-goal "set aside" switch (FR-GOAL-05).
  final bool reserve;

  /// Active goals only: a reached or archived goal sets nothing aside.
  final bool active;

  /// Linked to an account (FR-GOAL-03): its money is already out of the
  /// spending accounts, so nothing is set aside.
  final bool linked;

  /// Gold goals (milligrams) never set money aside.
  final bool isGold;
}

/// Running total of [entries] in date order, never below zero (BR-GOAL-04).
/// On one day, additions are applied before withdrawals. Works on minor units
/// or milligrams.
int savedAmount(Iterable<GoalEntry> entries) {
  final sorted = entries.toList()
    ..sort((a, b) {
      final c = a.date.compareTo(b.date);
      if (c != 0) return c;
      final ak = a.kind == GoalEntryKind.withdraw ? 1 : 0;
      final bk = b.kind == GoalEntryKind.withdraw ? 1 : 0;
      return ak.compareTo(bk);
    });
  var total = 0;
  for (final e in sorted) {
    total += e.signed;
    if (total < 0) total = 0;
  }
  return total;
}

/// Saved so far as money.
Money savedMoney(Currency currency, Iterable<GoalEntry> entries) =>
    Money(currency, savedAmount(entries));

/// Net of the entries dated inside [cycle], never below zero.
int netInCycle(Iterable<GoalEntry> entries, Cycle cycle) {
  var net = 0;
  for (final e in entries) {
    if (cycle.contains(e.date)) net += e.signed;
  }
  return net < 0 ? 0 : net;
}

/// What one goal still sets aside this cycle: `max(0, planned - recorded)`,
/// within `[0, planned]`. Zero when the goal does not qualify.
Money goalSetAside({
  required GoalPlan plan,
  required Currency budgetCurrency,
  required Iterable<GoalEntry> entries,
  required Cycle cycle,
}) {
  final zero = Money.zero(budgetCurrency);
  if (!plan.active ||
      !plan.reserve ||
      plan.linked ||
      plan.isGold ||
      plan.currency != budgetCurrency ||
      plan.planned.currency != budgetCurrency ||
      plan.planned.minor <= 0) {
    return zero;
  }
  final left = plan.planned.minor - netInCycle(entries, cycle);
  if (left <= 0) return zero;
  return Money(
    budgetCurrency,
    left > plan.planned.minor ? plan.planned.minor : left,
  );
}

/// Sum of [goalSetAside] over goals (BR-GOAL-01). [entriesOf] gives the
/// entries of the goal at the same index.
Money setAsideTotal({
  required Currency budgetCurrency,
  required List<GoalPlan> plans,
  required List<List<GoalEntry>> entriesOf,
  required Cycle cycle,
}) {
  if (plans.length != entriesOf.length) {
    throw ArgumentError('one entry list per goal');
  }
  var sum = Money.zero(budgetCurrency);
  for (var i = 0; i < plans.length; i++) {
    sum =
        sum +
        goalSetAside(
          plan: plans[i],
          budgetCurrency: budgetCurrency,
          entries: entriesOf[i],
          cycle: cycle,
        );
  }
  return sum;
}

/// Budget periods from today's period up to the one holding [target]:
/// those whose start is on or after today's period start and on or before the
/// target date; at least 1.
int monthsLeft({
  required PaydaySchedule schedule,
  required CivilDate today,
  required CivilDate target,
}) {
  var cycle = schedule.cycleOn(today);
  var n = 0;
  while (cycle.start <= target) {
    n++;
    if (n > 1200) break; // 100 years of cycles: a hard stop
    cycle = schedule.cycleOn(CivilDate.fromEpochDay(cycle.end.epochDay + 1));
  }
  return n < 1 ? 1 : n;
}

/// `ceil((target - saved) / monthsLeft)`; zero once reached.
Money neededPerPeriod({
  required Money target,
  required Money saved,
  required int monthsLeft,
}) {
  if (monthsLeft < 1) throw ArgumentError('monthsLeft must be at least 1');
  final left = target - saved;
  if (left.minor <= 0) return Money.zero(target.currency);
  return left.mulDiv(1, monthsLeft, MoneyRounding.ceil);
}

/// Gold goals: `ceil((targetMg - savedMg) / monthsLeft)` in milligrams.
int neededMilligrams({
  required int targetMg,
  required int savedMg,
  required int monthsLeft,
}) {
  if (monthsLeft < 1) throw ArgumentError('monthsLeft must be at least 1');
  final left = targetMg - savedMg;
  if (left <= 0) return 0;
  return (left + monthsLeft - 1) ~/ monthsLeft;
}

/// Behind (BR-GOAL-02): a target date is set and the plan, or if none the
/// average of the last 3 periods, is lower than [needed]. Amounts in one unit.
bool isBehind({
  required bool hasTargetDate,
  required int needed,
  required int planned,
  required int averageLast3,
}) {
  if (!hasTargetDate || needed <= 0) return false;
  return needed > (planned > 0 ? planned : averageLast3);
}

/// Average (floor) of the last 3 periods' net entries, each clamped at 0;
/// fewer than 3 periods are padded with zeros.
int averageLast3(List<int> nets) {
  final last = nets.length > 3 ? nets.sublist(nets.length - 3) : nets;
  var sum = 0;
  for (final n in last) {
    sum += n < 0 ? 0 : n;
  }
  return sum ~/ 3;
}

/// Reached: saved is at least the target (and the target is positive).
bool isReached({required int saved, required int target}) =>
    target > 0 && saved >= target;

/// The milestone percentages.
const List<int> goalMilestones = [25, 50, 75, 100];

/// Milestones met by [saved] of [target], by integer arithmetic.
List<int> milestonesReached({required int saved, required int target}) {
  if (target <= 0) return const [];
  return [
    for (final p in goalMilestones)
      if (saved * 100 >= target * p) p,
  ];
}

/// Milestones met and not yet fired (each fires once per goal).
List<int> newMilestones({
  required int saved,
  required int target,
  required Set<int> fired,
}) => [
  for (final p in milestonesReached(saved: saved, target: target))
    if (!fired.contains(p)) p,
];
