import 'dart:math';

import 'package:test/test.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

final egp = Currency.of('EGP');
final usd = Currency.of('USD');
Money m(int minor, [Currency? c]) => Money(c ?? egp, minor);
CivilDate d(int y, int mo, int day) => CivilDate(y, mo, day);
GoalEntry e(CivilDate date, GoalEntryKind k, int minor) =>
    GoalEntry(date: date, kind: k, minor: minor);

GoalPlan plan(
  int planned, {
  bool reserve = true,
  bool active = true,
  bool linked = false,
  bool gold = false,
  Currency? c,
}) => GoalPlan(
  currency: c ?? egp,
  planned: m(planned, c),
  reserve: reserve,
  active: active,
  linked: linked,
  isGold: gold,
);

void main() {
  final cycle = PaydaySchedule.single(25).cycleOn(d(2026, 11, 18));
  final inside = d(2026, 11, 20);

  group('savedAmount', () {
    test('manual + transaction - withdraw', () {
      expect(
        savedAmount([
          e(d(2026, 1, 1), GoalEntryKind.manual, 1000),
          e(d(2026, 1, 2), GoalEntryKind.transaction, 500),
          e(d(2026, 1, 3), GoalEntryKind.withdraw, 300),
        ]),
        1200,
      );
    });
    test('never below zero; later deposits count from zero', () {
      expect(
        savedAmount([
          e(d(2026, 1, 1), GoalEntryKind.manual, 100),
          e(d(2026, 1, 2), GoalEntryKind.withdraw, 500),
          e(d(2026, 1, 3), GoalEntryKind.manual, 50),
        ]),
        50,
      );
      expect(savedAmount([e(d(2026, 1, 1), GoalEntryKind.withdraw, 5)]), 0);
    });
    test('order of the list does not matter; same day deposit first', () {
      expect(
        savedAmount([
          e(d(2026, 1, 1), GoalEntryKind.withdraw, 100),
          e(d(2026, 1, 1), GoalEntryKind.manual, 100),
        ]),
        0,
      );
    });
    test('empty and negative entry', () {
      expect(savedAmount(const []), 0);
      expect(
        () => GoalEntry(
          date: d(2026, 1, 1),
          kind: GoalEntryKind.manual,
          minor: -1,
        ),
        throwsArgumentError,
      );
      expect(savedMoney(egp, const []), m(0));
    });
  });

  group('goalSetAside / setAsideTotal', () {
    test('planned minus recorded this cycle', () {
      final s = goalSetAside(
        plan: plan(1000),
        budgetCurrency: egp,
        entries: [
          e(inside, GoalEntryKind.manual, 300),
          e(d(2026, 10, 1), GoalEntryKind.manual, 9000), // other cycle
        ],
        cycle: cycle,
      );
      expect(s, m(700));
    });
    test('fully met or exceeded sets nothing aside', () {
      for (final amount in [1000, 5000]) {
        expect(
          goalSetAside(
            plan: plan(1000),
            budgetCurrency: egp,
            entries: [e(inside, GoalEntryKind.manual, amount)],
            cycle: cycle,
          ),
          m(0),
        );
      }
    });
    test('withdrawal in the cycle cannot push it above planned', () {
      expect(
        goalSetAside(
          plan: plan(1000),
          budgetCurrency: egp,
          entries: [e(inside, GoalEntryKind.withdraw, 400)],
          cycle: cycle,
        ),
        m(1000),
      );
    });
    test('off, inactive, linked, gold, other currency, no plan: zero', () {
      for (final p in [
        plan(1000, reserve: false),
        plan(1000, active: false),
        plan(1000, linked: true),
        plan(1000, gold: true),
        plan(1000, c: usd), // EC-74
        plan(0),
      ]) {
        expect(
          goalSetAside(
            plan: p,
            budgetCurrency: egp,
            entries: const [],
            cycle: cycle,
          ),
          m(0),
        );
      }
    });
    test('total sums goals; list lengths must match', () {
      final t = setAsideTotal(
        budgetCurrency: egp,
        plans: [plan(1000), plan(500), plan(900, reserve: false)],
        entriesOf: [
          [e(inside, GoalEntryKind.manual, 250)],
          const [],
          const [],
        ],
        cycle: cycle,
      );
      expect(t, m(1250));
      expect(
        () => setAsideTotal(
          budgetCurrency: egp,
          plans: [plan(1)],
          entriesOf: const [],
          cycle: cycle,
        ),
        throwsArgumentError,
      );
      expect(
        setAsideTotal(
          budgetCurrency: egp,
          plans: const [],
          entriesOf: const [],
          cycle: cycle,
        ),
        m(0),
      );
    });
  });

  group('safeToSpend with set-aside', () {
    final today = d(2026, 11, 18); // 7 days left in the 25th cycle
    test('SRS FR-GOAL-05: 2,200 left, 7 days, 310 set aside -> 270', () {
      final c = PaydaySchedule.single(25).cycleOn(today);
      expect(c.daysRemaining(today), 7);
      expect(
        safeToSpend(
          budget: m(500000),
          spend: m(280000),
          setAside: m(31000),
          cycle: c,
          today: today,
        ),
        m(27000),
      );
    });
    test('set-aside above what is left floors at zero', () {
      expect(
        safeToSpend(
          budget: m(1000),
          spend: m(900),
          setAside: m(500),
          cycle: cycle,
          today: inside,
        ),
        m(0),
      );
    });
  });

  group('monthsLeft / needed', () {
    final sched = PaydaySchedule.single(25);
    test('same cycle, next cycles, boundary', () {
      final today = d(2026, 11, 18); // cycle 10-25 .. 11-24
      expect(
        monthsLeft(schedule: sched, today: today, target: d(2026, 11, 20)),
        1,
      );
      expect(
        monthsLeft(schedule: sched, today: today, target: d(2026, 11, 25)),
        2,
      );
      expect(
        monthsLeft(schedule: sched, today: today, target: d(2027, 4, 24)),
        6,
      );
      expect(
        monthsLeft(schedule: sched, today: today, target: d(2027, 4, 25)),
        7,
      );
    });
    test('target in the past counts as 1', () {
      expect(
        monthsLeft(
          schedule: sched,
          today: d(2026, 11, 18),
          target: d(2025, 1, 1),
        ),
        1,
      );
    });
    test('payday 28 across February and leap years', () {
      final s31 = PaydaySchedule.single(28);
      final n = monthsLeft(
        schedule: s31,
        today: d(2027, 1, 28),
        target: d(2028, 1, 27),
      );
      expect(n, 12);
    });
    test('FR-GOAL-04: 9,500 of 30,000, 6 cycles -> 3,417', () {
      expect(
        neededPerPeriod(target: m(3000000), saved: m(950000), monthsLeft: 6),
        m(341667),
      );
    });
    test('ceil, reached -> zero, bad monthsLeft throws', () {
      expect(neededPerPeriod(target: m(10), saved: m(0), monthsLeft: 3), m(4));
      expect(neededPerPeriod(target: m(10), saved: m(12), monthsLeft: 3), m(0));
      expect(
        () => neededPerPeriod(target: m(10), saved: m(0), monthsLeft: 0),
        throwsArgumentError,
      );
    });
    test('gold in milligrams', () {
      expect(
        neededMilligrams(targetMg: 10000, savedMg: 0, monthsLeft: 3),
        3334,
      );
      expect(
        neededMilligrams(targetMg: 10000, savedMg: 10000, monthsLeft: 3),
        0,
      );
      expect(
        () => neededMilligrams(targetMg: 1, savedMg: 0, monthsLeft: 0),
        throwsArgumentError,
      );
    });
  });

  group('behind / reached / milestones', () {
    test('plan lower than needed is behind; no target date never', () {
      expect(
        isBehind(
          hasTargetDate: true,
          needed: 100,
          planned: 99,
          averageLast3: 500,
        ),
        isTrue,
      );
      expect(
        isBehind(
          hasTargetDate: true,
          needed: 100,
          planned: 100,
          averageLast3: 0,
        ),
        isFalse,
      );
      expect(
        isBehind(
          hasTargetDate: false,
          needed: 100,
          planned: 0,
          averageLast3: 0,
        ),
        isFalse,
      );
    });
    test('no plan falls back to the average of 3 periods', () {
      expect(
        isBehind(
          hasTargetDate: true,
          needed: 100,
          planned: 0,
          averageLast3: 99,
        ),
        isTrue,
      );
      expect(
        isBehind(
          hasTargetDate: true,
          needed: 100,
          planned: 0,
          averageLast3: 100,
        ),
        isFalse,
      );
      expect(averageLast3([100, 200, 300, 400]), 300);
      expect(averageLast3([300]), 100);
      expect(averageLast3([-500, 300, 300]), 200);
      expect(averageLast3(const []), 0);
    });
    test('reached', () {
      expect(isReached(saved: 100, target: 100), isTrue);
      expect(isReached(saved: 99, target: 100), isFalse);
      expect(isReached(saved: 0, target: 0), isFalse);
    });
    test('milestones fire once each', () {
      expect(milestonesReached(saved: 24, target: 100), isEmpty);
      expect(milestonesReached(saved: 25, target: 100), [25]);
      expect(milestonesReached(saved: 76, target: 100), [25, 50, 75]);
      expect(milestonesReached(saved: 150, target: 100), [25, 50, 75, 100]);
      expect(milestonesReached(saved: 5, target: 0), isEmpty);
      expect(newMilestones(saved: 76, target: 100, fired: {25}), [50, 75]);
      expect(
        newMilestones(saved: 76, target: 100, fired: {25, 50, 75}),
        isEmpty,
      );
    });
  });

  group('properties (seeded)', () {
    final rnd = Random(382);
    test('set-aside within [0, planned]', () {
      for (var i = 0; i < 500; i++) {
        final planned = rnd.nextInt(100000);
        final entries = [
          for (var k = 0; k < rnd.nextInt(6); k++)
            e(
              cycle.start.epochDay + rnd.nextInt(40) - 5 > 0
                  ? CivilDate.fromEpochDay(
                      cycle.start.epochDay + rnd.nextInt(40) - 5,
                    )
                  : cycle.start,
              GoalEntryKind.values[rnd.nextInt(3)],
              rnd.nextInt(50000),
            ),
        ];
        final s = goalSetAside(
          plan: plan(planned),
          budgetCurrency: egp,
          entries: entries,
          cycle: cycle,
        );
        expect(s.minor, inInclusiveRange(0, planned));
      }
    });
    test('safeToSpend never rises when set-aside rises', () {
      final today = d(2026, 11, 18);
      final c = PaydaySchedule.single(25).cycleOn(today);
      for (var i = 0; i < 500; i++) {
        final budget = 1 + rnd.nextInt(1000000);
        final spend = rnd.nextInt(1200000);
        final a = rnd.nextInt(300000);
        final b = a + rnd.nextInt(300000);
        Money? f(int aside) => safeToSpend(
          budget: m(budget),
          spend: m(spend),
          setAside: m(aside),
          cycle: c,
          today: today,
        );
        expect(f(b)!.minor, lessThanOrEqualTo(f(a)!.minor));
        expect(f(b)!.minor, greaterThanOrEqualTo(0));
      }
    });
    test('needed x monthsLeft covers what remains', () {
      for (var i = 0; i < 1000; i++) {
        final target = 1 + rnd.nextInt(100000000);
        final saved = rnd.nextInt(100000000);
        final n = 1 + rnd.nextInt(60);
        final need = neededPerPeriod(
          target: m(target),
          saved: m(saved),
          monthsLeft: n,
        );
        final remaining = target > saved ? target - saved : 0;
        expect(need.minor * n, greaterThanOrEqualTo(remaining));
        expect(need.minor * n - remaining, lessThan(n));
      }
    });
    test('saved is never negative', () {
      for (var i = 0; i < 300; i++) {
        final entries = [
          for (var k = 0; k < rnd.nextInt(8); k++)
            e(
              CivilDate.fromEpochDay(20000 + rnd.nextInt(10)),
              GoalEntryKind.values[rnd.nextInt(3)],
              rnd.nextInt(1000),
            ),
        ];
        expect(savedAmount(entries), greaterThanOrEqualTo(0));
      }
    });
  });
}
