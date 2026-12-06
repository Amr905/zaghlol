import 'package:test/test.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

void main() {
  group('paceState with a budget', () {
    PaceResult at(int spent) => paceState(
      spent: spent,
      elapsed: 12,
      length: 30,
      budget: 1200000,
      prevSpent: 0,
    );
    test('ideal 4,800.00: 5,184.00 is faster +800 bp', () {
      expect(at(518400), (state: PaceState.faster, bp: 800));
    });
    test('4,500.00 is slower', () {
      expect(at(450000).state, PaceState.slower);
    });
    test('4,900.00 is on pace', () {
      expect(at(490000).state, PaceState.onPace);
    });
    test('band edges are +-300 bp inclusive', () {
      expect(at(494400).state, PaceState.faster);
      expect(at(494375).state, PaceState.onPace);
      expect(at(465600).state, PaceState.slower);
      expect(at(465625).state, PaceState.onPace);
    });
    test('ideal rounds half away from zero', () {
      // 5 * 1 / 2 = 2.5 -> 3
      final r = paceState(
        spent: 3,
        elapsed: 1,
        length: 2,
        budget: 5,
        prevSpent: 0,
      );
      expect(r, (state: PaceState.onPace, bp: 0));
    });
    test('tiny budget with ideal 0', () {
      expect(
        paceState(
          spent: 5,
          elapsed: 1,
          length: 30,
          budget: 1,
          prevSpent: 0,
        ).state,
        PaceState.faster,
      );
      expect(
        paceState(spent: 0, elapsed: 1, length: 30, budget: 1, prevSpent: 0),
        (state: PaceState.onPace, bp: null),
      );
    });
  });

  group('paceState without a budget', () {
    test('against the previous cut', () {
      expect(paceState(spent: 5184, elapsed: 12, length: 30, prevSpent: 4800), (
        state: PaceState.faster,
        bp: 800,
      ));
      expect(
        paceState(spent: 100, elapsed: 12, length: 30, prevSpent: 4800).state,
        PaceState.slower,
      );
    });
    test('prev 0 and spent > 0 is faster; both 0 is on pace', () {
      expect(paceState(spent: 1, elapsed: 1, length: 30, prevSpent: 0), (
        state: PaceState.faster,
        bp: null,
      ));
      expect(
        paceState(spent: 0, elapsed: 1, length: 30, prevSpent: 0).state,
        PaceState.onPace,
      );
    });
    test('budget 0 counts as no budget', () {
      expect(
        paceState(
          spent: 5,
          elapsed: 1,
          length: 30,
          budget: 0,
          prevSpent: 100,
        ).state,
        PaceState.slower,
      );
    });
  });

  group('paceDrivers', () {
    final now = {'a': 30000, 'b': 20000, 'c': 10000, 'd': 5000, 'e': 1000};
    final prev = {'a': 10000, 'b': 10000, 'c': 9500, 'd': 5000};
    test('none unless faster', () {
      for (final s in [PaceState.slower, PaceState.onPace]) {
        expect(
          paceDrivers(state: s, now: now, prev: prev, spent: 66000),
          isEmpty,
        );
      }
    });
    test('top 2 by delta passing A-82', () {
      final d = paceDrivers(
        state: PaceState.faster,
        now: now,
        prev: prev,
        spent: 66000,
      );
      expect(d.map((e) => e.id), ['a', 'b']);
      expect(d.first.delta, 20000);
      expect(d.first.bp, 20000);
    });
    test('c +5 % fails the 10 % test; e is new but under 1 % of spent', () {
      final d = paceDrivers(
        state: PaceState.faster,
        now: {'c': 10000, 'e': 1000},
        prev: {'c': 9500},
        spent: 200000,
      );
      expect(d, isEmpty);
    });
    test('new category qualifies; ties by id', () {
      final d = paceDrivers(
        state: PaceState.faster,
        now: {'z': 5000, 'm': 5000, '': 5000},
        prev: const {},
        spent: 15000,
      );
      expect(d.map((e) => e.id), ['', 'm']);
      expect(d.first.trend, CompareTrend.isNew);
    });
  });

  group('topSpendDay', () {
    final d1 = CivilDate(2026, 11, 3), d2 = CivilDate(2026, 11, 9);
    test('equal spend goes to the later day (any order)', () {
      expect(topSpendDay([(day: d1, spent: 500), (day: d2, spent: 500)]), d2);
      expect(topSpendDay([(day: d2, spent: 500), (day: d1, spent: 500)]), d2);
    });
    test('max wins; zero and negative days ignored', () {
      expect(topSpendDay([(day: d1, spent: 900), (day: d2, spent: 500)]), d1);
    });
    test('all days <= 0 or none: null', () {
      expect(topSpendDay([(day: d1, spent: 0), (day: d2, spent: -4)]), isNull);
      expect(topSpendDay(const []), isNull);
    });
    test('top category ties by id; uncategorised can win', () {
      expect(topCategoryOfDay({'b': 5, 'a': 5, 'c': 1}), 'a');
      expect(topCategoryOfDay({'': 9, 'a': 5}), '');
      expect(topCategoryOfDay({'a': 0, 'b': -2}), isNull);
    });
  });
}
