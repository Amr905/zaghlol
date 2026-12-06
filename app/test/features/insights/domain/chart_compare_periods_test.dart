// T-413 (charts-plus §2.2, BR-CHT-01/02): the compared periods. Pure.

import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/features/insights/domain/chart_compare_periods.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol/features/insights/domain/chart_period_selection.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

CivilDate d(int y, int m, int day) => CivilDate(y, m, day);
String k(ChartPeriod p) => p.key;

CompareTarget? target(
  CompareBasis b,
  ChartPeriodSelection sel,
  CivilDate today, {
  PaydaySchedule? schedule,
  CivilDate? first,
}) {
  final s = schedule ?? PaydaySchedule.single(25);
  return compareTarget(
    b,
    sel.resolveAll(today, s),
    today,
    s,
    firstDataDay: first,
  );
}

void main() {
  final old = d(2020, 1, 1);

  group('previous', () {
    test('December (25 Nov - 24 Dec) on 6 Dec compares 25 Oct - 5 Nov', () {
      final s = PaydaySchedule.single(25);
      final r = ChartPeriodSelection.thisCycle.resolveAll(d(2026, 12, 6), s);
      expect(k(r.period), '2026-11-25..2026-12-24');
      final t = compareTarget(
        CompareBasis.previous,
        r,
        d(2026, 12, 6),
        s,
        firstDataDay: old,
      )!;
      expect(t.periods.map(k), ['2026-10-25..2026-11-05']);
      expect(t.capped, isTrue);
    });

    test('a closed period is compared whole', () {
      final t = target(
        CompareBasis.previous,
        const ChartPeriodSelection(ChartPreset.lastCycle),
        d(2026, 12, 6),
      )!;
      expect(t.periods.map(k), ['2026-09-25..2026-10-24']);
      expect(t.capped, isFalse);
    });

    test('EC-86: each period keeps its own dates after a payday change', () {
      // Payday 25, then 5 from 1 Nov 2026.
      final s = PaydaySchedule([
        PaydayEra(null, 25),
        PaydayEra(d(2026, 11, 1), 5),
      ]);
      final today = d(2026, 11, 20);
      final r = ChartPeriodSelection.thisCycle.resolveAll(today, s);
      final cur = s.cycleOn(today);
      final prev = s.before(cur);
      expect(r.period, ChartPeriod.cycle(cur));
      expect(cur.start.day, isNot(prev.start.day));
      final t = compareTarget(
        CompareBasis.previous,
        r,
        today,
        s,
        firstDataDay: old,
      )!;
      final elapsed = today.difference(cur.start) + 1;
      expect(t.periods.single.from, prev.start);
      expect(
        t.periods.single.to,
        prev.start.plusDays(elapsed - 1) < prev.end
            ? prev.start.plusDays(elapsed - 1)
            : prev.end,
      );
    });
  });

  group('average', () {
    final today = d(2026, 11, 10);
    const cycle = ChartPeriodSelection.thisCycle;

    test('three complete cycles, each cut to the 17 elapsed days', () {
      final t = target(CompareBasis.average, cycle, today, first: old)!;
      expect(t.periods.map(k), [
        '2026-09-25..2026-10-11',
        '2026-08-25..2026-09-10',
        '2026-07-25..2026-08-10',
      ]);
    });

    test('data from 20 Aug: two cycles count', () {
      final t = target(
        CompareBasis.average,
        cycle,
        today,
        first: d(2026, 8, 20),
      )!;
      expect(t.periods.length, 2);
    });

    test('fewer than two counted cycles: unavailable (EC-87)', () {
      expect(
        target(CompareBasis.average, cycle, today, first: d(2026, 9, 20)),
        isNull,
      );
      expect(target(CompareBasis.average, cycle, today, first: null), isNull);
    });

    test('a calendar month uses the three months before it', () {
      final t = target(
        CompareBasis.average,
        const ChartPeriodSelection(ChartPreset.thisMonth),
        today,
        first: old,
      )!;
      expect(t.periods.map(k), [
        '2026-10-01..2026-10-10',
        '2026-09-01..2026-09-10',
        '2026-08-01..2026-08-10',
      ]);
    });

    test('only for one cycle or one calendar month', () {
      for (final p in [
        ChartPreset.last3Months,
        ChartPreset.thisYear,
        ChartPreset.last6Cycles,
      ]) {
        expect(
          target(
            CompareBasis.average,
            ChartPeriodSelection(p),
            today,
            first: old,
          ),
          isNull,
          reason: '$p',
        );
      }
      expect(
        target(
          CompareBasis.average,
          ChartPeriodSelection.custom(d(2026, 10, 1), d(2026, 10, 20)),
          today,
          first: old,
        ),
        isNull,
      );
    });
  });

  group('last year', () {
    final today = d(2026, 11, 10);

    test('first transaction 1 Mar 2026: hidden for November 2026', () {
      for (final sel in [
        ChartPeriodSelection.thisCycle,
        const ChartPeriodSelection(ChartPreset.thisMonth),
      ]) {
        expect(
          target(CompareBasis.lastYear, sel, today, first: d(2026, 3, 1)),
          isNull,
        );
      }
    });

    test('a calendar month uses the same month a year back, cut', () {
      final t = target(
        CompareBasis.lastYear,
        const ChartPeriodSelection(ChartPreset.thisMonth),
        today,
        first: old,
      )!;
      expect(t.periods.map(k), ['2025-11-01..2025-11-10']);
    });

    test('a cycle uses the cycle with the same name last year', () {
      final t = target(
        CompareBasis.lastYear,
        ChartPeriodSelection.thisCycle,
        today,
        first: old,
      )!;
      // Named November (payday 25): 25 Oct 2025 - 24 Nov 2025, cut to 17 days.
      expect(t.periods.map(k), ['2025-10-25..2025-11-10']);
    });

    test(
      'hidden when its dates equal previous (this year, last 12 months)',
      () {
        for (final p in [ChartPreset.thisYear, ChartPreset.last12Months]) {
          expect(
            target(
              CompareBasis.lastYear,
              ChartPeriodSelection(p),
              today,
              first: old,
            ),
            isNull,
            reason: '$p',
          );
        }
      },
    );

    test('hidden when no cycle carries the name (era change)', () {
      final s = PaydaySchedule([
        PaydayEra(null, 5),
        PaydayEra(d(2025, 10, 3), 25),
      ]);
      expect(cycleNamed(s, 2025, 10), isNull);
      final t = target(
        CompareBasis.lastYear,
        ChartPeriodSelection.thisCycle,
        d(2026, 10, 10),
        schedule: s,
        first: old,
      );
      expect(t, isNull);
    });

    test('29 Feb goes to 28 Feb', () {
      final t = target(
        CompareBasis.lastYear,
        ChartPeriodSelection.custom(d(2028, 2, 29), d(2028, 3, 5)),
        d(2028, 6, 1),
        first: old,
      )!;
      expect(t.periods.map(k), ['2027-02-28..2027-03-05']);
      final u = target(
        CompareBasis.lastYear,
        ChartPeriodSelection.custom(d(2028, 2, 10), d(2028, 2, 29)),
        d(2028, 6, 1),
        first: old,
      )!;
      expect(u.periods.map(k), ['2027-02-10..2027-02-28']);
    });

    test('the data must reach back to the compared period', () {
      expect(
        target(
          CompareBasis.lastYear,
          const ChartPeriodSelection(ChartPreset.thisMonth),
          today,
          first: null,
        ),
        isNull,
      );
    });
  });
}
