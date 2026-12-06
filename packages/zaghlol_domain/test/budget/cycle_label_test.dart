import 'package:test/test.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

void main() {
  cycleNamedTests();
  group('cycleLabelMonth (D-82)', () {
    test('start day 20 or earlier is its own month', () {
      expect(cycleLabelMonth(CivilDate(2026, 11, 1)), (year: 2026, month: 11));
      expect(cycleLabelMonth(CivilDate(2026, 11, 15)), (year: 2026, month: 11));
      expect(cycleLabelMonth(CivilDate(2026, 11, 20)), (year: 2026, month: 11));
    });

    test('start day 21 or later is the next month', () {
      expect(cycleLabelMonth(CivilDate(2026, 11, 21)), (year: 2026, month: 12));
      expect(cycleLabelMonth(CivilDate(2026, 11, 24)), (year: 2026, month: 12));
      expect(cycleLabelMonth(CivilDate(2026, 11, 28)), (year: 2026, month: 12));
    });

    test('24 Dec is January of the next year', () {
      expect(cycleLabelMonth(CivilDate(2026, 12, 24)), (year: 2027, month: 1));
      expect(cycleLabelMonth(CivilDate(2026, 12, 20)), (year: 2026, month: 12));
    });

    test('February and 31-day months follow the same rule', () {
      expect(cycleLabelMonth(CivilDate(2027, 1, 28)), (year: 2027, month: 2));
      expect(cycleLabelMonth(CivilDate(2027, 2, 28)), (year: 2027, month: 3));
    });
  });
}

void cycleNamedTests() {
  group('cycleNamed (T-407)', () {
    test('finds the cycle named after a month', () {
      final s = PaydaySchedule.single(25);
      final c = cycleNamed(s, 2026, 12)!;
      expect(c.start, CivilDate(2026, 11, 25));
      expect(cycleLabelMonth(c.start), (year: 2026, month: 12));
    });

    test('null for a name an era change skipped', () {
      final s = PaydaySchedule([
        PaydayEra(null, 1),
        PaydayEra(CivilDate(2026, 3, 1), 21),
      ]);
      expect(cycleNamed(s, 2026, 3), isNull);
      expect(cycleNamed(s, 2026, 2), isNotNull);
      expect(cycleNamed(s, 2026, 5), isNotNull);
    });
  });
}
