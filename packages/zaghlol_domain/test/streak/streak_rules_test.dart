import 'package:test/test.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

final egp = Currency.of('EGP');
Money m(int v) => Money(egp, v);
final y = CivilDate(2026, 3, 1); // yesterday; crosses a month boundary back
StreakDay d(int back, bool k) => StreakDay(y.plusDays(-back), k);

void main() {
  group('dayKept', () {
    test('at limit counts, above does not', () {
      expect(dayKept(limit: m(100), spend: m(100)), isTrue);
      expect(dayKept(limit: m(100), spend: m(101)), isFalse);
    });
    test('zero spend and refunds count; negative limit acts as zero', () {
      expect(dayKept(limit: m(0), spend: m(0)), isTrue);
      expect(dayKept(limit: m(100), spend: m(-50)), isTrue);
      expect(dayKept(limit: m(-5), spend: m(1)), isFalse);
      expect(dayKept(limit: m(-5), spend: m(0)), isTrue);
    });
    test('idempotent: same inputs, same verdict and same row', () {
      final a = dayKept(limit: m(10), spend: m(9));
      final b = dayKept(limit: m(10), spend: m(9));
      expect(StreakDay(y, a), StreakDay(y, b));
    });
    test('currency mismatch throws', () {
      expect(
        () => dayKept(limit: m(1), spend: Money(Currency.of('USD'), 1)),
        throwsA(anything),
      );
    });
  });

  group('currentRun', () {
    test('counts consecutive kept days ending yesterday', () {
      expect(currentRun([d(0, true), d(1, true), d(2, true)], y), 3);
    });
    test('missed day ends it', () {
      expect(currentRun([d(0, true), d(1, false), d(2, true)], y), 1);
    });
    test('gap of unwritten days ends it and is never counted', () {
      expect(currentRun([d(0, true), d(2, true), d(3, true)], y), 1);
      expect(currentRun([d(1, true), d(2, true)], y), 0);
    });
    test('today is ignored; empty is zero', () {
      expect(currentRun([StreakDay(y.plusDays(1), true), d(0, true)], y), 1);
      expect(currentRun(const [], y), 0);
    });
    test('order of input does not matter', () {
      expect(currentRun([d(2, true), d(0, true), d(1, true)], y), 3);
    });
  });

  group('best and milestones', () {
    test('longestRun splits on gaps and misses', () {
      final days = [d(0, true), d(1, true), d(3, true), d(4, true), d(5, true)];
      expect(longestRun(days), 3);
      expect(longestRun([d(0, false)]), 0);
    });
    test('best only grows', () {
      expect(bestRun(previousBest: 10, days: [d(0, true)]), 10);
      expect(bestRun(previousBest: 1, days: [d(0, true), d(1, true)]), 2);
    });
    test('milestones 7/14/30 fire once', () {
      expect(newStreakMilestones(run: 6, fired: {}), isEmpty);
      expect(newStreakMilestones(run: 7, fired: {}), [7]);
      expect(newStreakMilestones(run: 8, fired: {7}), isEmpty);
      expect(newStreakMilestones(run: 30, fired: {7}), [14, 30]);
      expect(newStreakMilestones(run: 30, fired: {7, 14, 30}), isEmpty);
    });
  });

  group('daysToClose', () {
    test('oldest first from day after last closed', () {
      final r = daysToClose(lastClosed: y.plusDays(-3), yesterday: y);
      expect(r, [y.plusDays(-2), y.plusDays(-1), y]);
    });
    test('nothing to close when up to date', () {
      expect(daysToClose(lastClosed: y, yesterday: y), isEmpty);
    });
    test('bounded to 35 days; null starts at the bound', () {
      expect(
        daysToClose(lastClosed: y.plusDays(-100), yesterday: y).length,
        35,
      );
      expect(daysToClose(lastClosed: null, yesterday: y).length, 35);
    });
  });

  test('lastSevenDots', () {
    expect(lastSevenDots([d(0, true), d(1, false), d(6, true)], y), [
      StreakDot.kept,
      StreakDot.none,
      StreakDot.none,
      StreakDot.none,
      StreakDot.none,
      StreakDot.missed,
      StreakDot.kept,
    ]);
  });

  group('weekStrip (FU-493)', () {
    // 2026-03-01 is a Sunday (ISO 7); Saturday-start week = Sat 02-28 .. Fri 03-06.
    final sun = CivilDate(2026, 3, 1);
    test('civilIsoWeekday', () {
      expect(civilIsoWeekday(sun), 7);
      expect(civilIsoWeekday(CivilDate(1970, 1, 1)), 4);
      expect(civilIsoWeekday(CivilDate(2026, 2, 28)), 6);
    });
    test('past verdicts, open today, future dots', () {
      final days = [
        StreakDay(CivilDate(2026, 2, 28), true),
        StreakDay(CivilDate(2026, 3, 1).plusDays(-0), true), // today: ignored
      ];
      expect(weekStrip(days, sun), [
        StreakDot.kept,
        StreakDot.today,
        StreakDot.future,
        StreakDot.future,
        StreakDot.future,
        StreakDot.future,
        StreakDot.future,
      ]);
    });
    test('today on the first and on the last day of the week', () {
      final sat = CivilDate(2026, 2, 28);
      expect(weekStrip(const [], sat).first, StreakDot.today);
      final fri = CivilDate(2026, 3, 6);
      expect(weekStrip([StreakDay(CivilDate(2026, 3, 5), false)], fri), [
        StreakDot.none,
        StreakDot.none,
        StreakDot.none,
        StreakDot.none,
        StreakDot.none,
        StreakDot.missed,
        StreakDot.today,
      ]);
    });
    test('Monday start and a month boundary', () {
      final strip = weekStrip(const [], CivilDate(2026, 3, 3), weekStartIso: 1);
      expect(
        strip.indexOf(StreakDot.today),
        1,
      ); // Tue 03-03, week starts Mon 03-02
      expect(
        () => weekStrip(const [], sun, weekStartIso: 0),
        throwsArgumentError,
      );
    });
  });
}
