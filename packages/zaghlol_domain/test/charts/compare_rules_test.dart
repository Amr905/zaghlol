import 'dart:math';

import 'package:test/test.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

/// Copy of the pre-T-407 `deltaBp` (app chart_rules) for the parity property.
int _oldDeltaBp(int current, int base) {
  final a = current - base;
  final neg = (a < 0) != (10000 < 0);
  final num =
      (BigInt.from(a).abs() * BigInt.from(10000)) +
      BigInt.from(base.abs()) ~/ BigInt.two;
  final q = (num ~/ BigInt.from(base.abs())).toInt();
  return neg ? -q : q;
}

void main() {
  group('changeBp', () {
    test('matches the old deltaBp on random ints incl. negatives and 2^53', () {
      final r = Random(7);
      const big = 9007199254740992;
      int pick() {
        switch (r.nextInt(4)) {
          case 0:
            return r.nextInt(2000001) - 1000000;
          case 1:
            return big - r.nextInt(1000) * (r.nextBool() ? 1 : -1);
          case 2:
            return -(big - r.nextInt(1000));
          default:
            return r.nextInt(100) - 50;
        }
      }

      for (var i = 0; i < 5000; i++) {
        final a = pick();
        final b = pick();
        if (b == 0) continue;
        expect(changeBp(a, b), _oldDeltaBp(a, b), reason: '$a $b');
      }
    });

    test('negative then divides by its absolute value', () {
      expect(changeBp(-50, -100), 5000);
      expect(changeBp(-150, -100), -5000);
    });

    test('zero then throws', () {
      expect(() => changeBp(5, 0), throwsArgumentError);
    });
  });

  group('meanMinor', () {
    test('three and two periods', () {
      expect(meanMinor(90000 + 100000 + 110000, 3), 100000);
      expect(meanMinor(100000 + 110000, 2), 105000);
    });
    test('halves round away from zero', () {
      expect(meanMinor(3, 2), 2);
      expect(meanMinor(-3, 2), -2);
      expect(meanMinor(5, 2), 3);
      expect(meanMinor(-5, 2), -3);
      expect(meanMinor(4, 3), 1);
    });
    test(
      'n < 1 throws',
      () => expect(() => meanMinor(1, 0), throwsArgumentError),
    );
  });

  group('compareChange', () {
    test('up 3115 bp', () {
      expect(compareChange(120000, 91500), (trend: CompareTrend.up, bp: 3115));
    });
    test('down', () {
      expect(compareChange(50000, 100000), (
        trend: CompareTrend.down,
        bp: -5000,
      ));
    });
    test('new and gone and same', () {
      expect(compareChange(500, 0), (trend: CompareTrend.isNew, bp: null));
      expect(compareChange(0, 500), (trend: CompareTrend.gone, bp: -10000));
      expect(compareChange(700, 700), (trend: CompareTrend.same, bp: 0));
      expect(compareChange(0, 0).trend, CompareTrend.same);
    });
    test('tiny base: >= 1000 % is new, just under is not', () {
      expect(compareChange(1100, 100).trend, CompareTrend.isNew);
      expect(compareChange(1099, 100), (trend: CompareTrend.up, bp: 99900));
      expect(compareChange(100000, 1).trend, CompareTrend.isNew);
    });
  });

  group('groupForCompare', () {
    test('order, folding and fixed example', () {
      final g = groupForCompare(
        {'a': 500, 'b': 900, 'c': 900, 'd': 10},
        {'a': 400, 'x': 300, 'y': 700, 'd': 5},
        maxGroups: 4,
      );
      expect(g.map((e) => e.id).toList(), ['b', 'c', 'a', 'd', null]);
      expect(g.last, const CompareGroup(null, 0, 1000));
    });

    test('no Other when everything fits; non-positive sides are absent', () {
      final g = groupForCompare(
        {'a': 5, 'b': -3},
        {'a': 0, 'c': 4},
        maxGroups: 5,
      );
      expect(g, [const CompareGroup('a', 5, 0), const CompareGroup('c', 0, 4)]);
    });

    test('properties: sums kept, P before C-only, cap', () {
      final r = Random(11);
      const pool = ['', 'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h'];
      for (var i = 0; i < 500; i++) {
        final now = {
          for (final id in pool)
            if (r.nextBool()) id: r.nextInt(1 << 30) * 1000 + 1,
        };
        final then = {
          for (final id in pool)
            if (r.nextBool()) id: r.nextInt(1 << 30) * 1000 + 1,
        };
        final max = r.nextInt(7);
        final g = groupForCompare(now, then, maxGroups: max);
        expect(
          g.fold<int>(0, (a, e) => a + e.now),
          now.values.fold<int>(0, (a, b) => a + b),
        );
        expect(
          g.fold<int>(0, (a, e) => a + e.then),
          then.values.fold<int>(0, (a, b) => a + b),
        );
        final named = g.where((e) => e.id != null).toList();
        expect(named.length <= max, isTrue);
        final ids = named.map((e) => e.id).toSet();
        expect(ids.length, named.length);
        final pNamed = named.where((e) => now.containsKey(e.id)).toList();
        for (var k = 1; k < pNamed.length; k++) {
          final a = pNamed[k - 1], b = pNamed[k];
          expect(
            a.now > b.now || (a.now == b.now && a.id!.compareTo(b.id!) < 0),
            isTrue,
          );
        }
        final cNamed = named.where((e) => !now.containsKey(e.id)).toList();
        final firstC = named.indexWhere((e) => !now.containsKey(e.id));
        if (firstC >= 0) {
          expect(
            named.sublist(firstC).every((e) => !now.containsKey(e.id)),
            isTrue,
          );
        }
        for (var k = 1; k < cNamed.length; k++) {
          final a = cNamed[k - 1], b = cNamed[k];
          expect(
            a.then > b.then || (a.then == b.then && a.id!.compareTo(b.id!) < 0),
            isTrue,
          );
        }
        // Folded items are never ranked above a named P item.
        if (g.length > named.length) {
          expect(g.last.id, isNull);
        }
      }
    });
  });

  group('headline', () {
    test('Other never wins even when it changed most', () {
      final h = headline([
        const CompareGroup('a', 1000, 1000),
        const CompareGroup(null, 9000, 1000),
      ]);
      expect(h.kind, HeadlineKind.flat);
    });

    test('uncategorised can win', () {
      final h = headline([
        const CompareGroup('', 5000, 1000),
        const CompareGroup('a', 1000, 1000),
      ]);
      expect(h.kind, HeadlineKind.changed);
      expect(h.id, '');
      expect(
        h.trend,
        CompareTrend.isNew == h.trend ? h.trend : CompareTrend.up,
      );
    });

    test('Bills +285.00 is the largest change', () {
      final h = headline([
        const CompareGroup('food', 100000, 90000),
        const CompareGroup('bills', 60000, 31500),
        const CompareGroup('fun', 20000, 25000),
      ]);
      expect(h.id, 'bills');
      expect(h.delta, 28500);
      expect(h.bp, 9048);
      expect(h.trend, CompareTrend.up);
      expect(h.rest, RestTrend.close);
    });

    test('ties go to larger now, then id', () {
      final a = headline([
        const CompareGroup('x', 2000, 1000),
        const CompareGroup('y', 3000, 2000),
      ]);
      expect(a.id, 'y');
      final b = headline([
        const CompareGroup('y', 2000, 1000),
        const CompareGroup('x', 2000, 1000),
      ]);
      expect(b.id, 'x');
    });

    test('P total 0 is flat (EC-84)', () {
      expect(
        headline([const CompareGroup('a', 0, 5000)]).kind,
        HeadlineKind.flat,
      );
      expect(headline(const []).kind, HeadlineKind.flat);
    });

    test('small change against a large total is flat (EC-85)', () {
      final h = headline([
        const CompareGroup('a', 51, 50),
        const CompareGroup('b', 1000000, 1000000),
      ]);
      expect(h.kind, HeadlineKind.flat);
      // Day 1 of a period: tiny P against a big C total.
      final t = headline([
        const CompareGroup('a', 3, 3),
        const CompareGroup('b', 1, 1),
      ]);
      expect(t.kind, HeadlineKind.flat);
    });

    test('threshold uses the larger total', () {
      // Change 1000 is exactly 1 % of max(totalNow 100000, totalThen 99000).
      final at = headline([
        const CompareGroup('a', 11000, 10000),
        const CompareGroup('b', 89000, 89000),
      ]);
      expect(at.kind, HeadlineKind.changed);
      expect(at.id, 'a');
      expect(at.rest, RestTrend.close);
      // 999 is just under 1 % of 99999.
      final under = headline([
        const CompareGroup('a', 10999, 10000),
        const CompareGroup('b', 89000, 89000),
      ]);
      expect(under.kind, HeadlineKind.flat);
      // 10 % rule: +5 % of an item is not enough even with a big delta.
      final pct = headline([
        const CompareGroup('a', 105000, 100000),
        const CompareGroup('b', 100000, 100000),
      ]);
      expect(pct.kind, HeadlineKind.flat);
    });

    test('rest sentence', () {
      final down = headline([
        const CompareGroup('a', 50000, 10000),
        const CompareGroup('b', 20000, 40000),
      ]);
      expect(down.id, 'a');
      expect(down.rest, RestTrend.down);
      final up = headline([
        const CompareGroup('a', 10000, 50000),
        const CompareGroup('b', 40000, 20000),
      ]);
      expect(up.id, 'a');
      expect(up.rest, RestTrend.up);
    });
  });
}
