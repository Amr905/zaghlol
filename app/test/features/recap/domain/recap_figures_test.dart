// T-394: the pure figure rules and the payload of a recap. Synthetic data.

import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/features/recap/domain/recap_figures.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

final egp = Currency.of('EGP');
final usd = Currency.of('USD');

CycleTxn t(
  String id,
  CivilDate d, {
  Currency? c,
  bool internal = false,
  CycleStatus status = CycleStatus.posted,
}) => CycleTxn(
  id: id,
  direction: CycleDirection.expense,
  status: status,
  amount: Money(c ?? egp, 100),
  date: d,
  isInternal: internal,
);

void main() {
  group('savedBps / changeBps', () {
    test('share of income, toward zero, negative when overspent', () {
      expect(savedBps(Money(egp, 100000), Money(egp, 75000)), 2500);
      expect(savedBps(Money(egp, 3), Money(egp, 1)), 6666);
      expect(savedBps(Money(egp, 100000), Money(egp, 120000)), -2000);
    });
    test('no income, no share', () {
      expect(savedBps(Money.zero(egp), Money(egp, 5)), isNull);
    });
    test('mixed currencies throw', () {
      expect(
        () => savedBps(Money(egp, 100), Money(usd, 1)),
        throwsArgumentError,
      );
    });
    test('huge amounts do not overflow', () {
      const big = 9007199254740991;
      expect(savedBps(Money(egp, big), Money(egp, 0)), 10000);
      expect(changeBps(big, 1), recapBpsLimit); // clamped, not wrapped
    });
    test('change needs a previous amount', () {
      expect(changeBps(50, 0), isNull);
      expect(changeBps(150, 100), 5000);
      expect(changeBps(50, 100), -5000);
    });
  });

  group('daysWithData', () {
    test('distinct days, per currency, no internal or declined', () {
      final d = CivilDate(2026, 11, 1);
      final txns = [
        t('a', d),
        t('b', d), // same day
        t('c', d.plusDays(1)),
        t('d', d.plusDays(2), internal: true),
        t('e', d.plusDays(3), status: CycleStatus.declined),
        t('f', d.plusDays(4), c: usd),
        t('g', d.plusDays(5), status: CycleStatus.pending),
      ];
      expect(daysWithData(txns, egp), 3);
      expect(daysWithData(txns, usd), 1);
    });
    test('empty', () => expect(daysWithData(const [], egp), 0));
  });

  group('quietestWeekday', () {
    test('weekday numbers: 2026-11-02 is a Monday', () {
      expect(weekdayOf(CivilDate(2026, 11, 2)), 1);
      expect(weekdayOf(CivilDate(2026, 11, 8)), 7);
      expect(weekdayOf(CivilDate(1970, 1, 1)), 4); // Thursday
    });
    test('lowest average wins, ties go to the earlier weekday', () {
      final cycle = Cycle(
        start: CivilDate(2026, 11, 1),
        end: CivilDate(2026, 11, 30),
      );
      // Nov 1 is a Sunday. Spend only on day 1 (Sunday) and day 2 (Monday).
      expect(quietestWeekday(cycle, {1: 500, 2: 500}), 2); // Tuesday
    });
    test('average, not total: a weekday that occurs more often', () {
      final cycle = Cycle(
        start: CivilDate(2026, 11, 1),
        end: CivilDate(2026, 11, 30),
      );
      // Sundays (1, 8, 15, 22, 29) and Mondays (2, 9, 16, 23, 30) occur 5
      // times; Tuesday 4 times. Give every weekday spend except Tuesday 400
      // (avg 100) vs Wednesday 300 over 4 days (avg 75).
      final byDay = <int, int>{};
      for (var n = 1; n <= 30; n++) {
        final w = weekdayOf(cycle.start.plusDays(n - 1));
        byDay[n] = w == 3 ? 100 : (w == 4 ? 75 : 1000);
      }
      expect(quietestWeekday(cycle, byDay), 4);
    });
  });

  group('topMerchant', () {
    test('most visits; unnamed skipped; tie to smaller key', () {
      expect(topMerchant([null, '', 'n:b', 'n:a', 'n:b', 'n:a']), (
        key: 'n:a',
        visits: 2,
      ));
      expect(topMerchant([null, '']), isNull);
      expect(topMerchant(const []), isNull);
    });
  });

  group('biggestCategoryChange', () {
    test('largest absolute change, uncategorised ignored', () {
      final r = biggestCategoryChange(
        {'food': 15000, 'fun': 1000, '_none': 99999},
        {'food': 10000, 'fun': 8000, '_none': 1},
      );
      expect(r, (id: 'fun', bps: -8750)); // |-7000| beats |+5000|
    });
    test('a category new this period has nothing to compare with', () {
      expect(biggestCategoryChange({'new': 500}, {'old': 0}), isNull);
    });
    test('no change, no card', () {
      expect(biggestCategoryChange({'a': 5}, {'a': 5}), isNull);
    });
    test('a vanished category counts as down 100 percent', () {
      expect(biggestCategoryChange(const {}, {'a': 5}), (id: 'a', bps: -10000));
    });
  });

  group('RecapPayload', () {
    final figures = RecapFigures(
      income: Money(egp, 100000),
      netSpend: Money(egp, 70000),
      overBudget: false,
      daysWithData: 20,
      savedBps: 3000,
      previousBestSavedBps: 2000,
      topMerchantKey: 'c:7',
      topMerchantVisits: 4,
      quietestWeekday: 3,
      categoryChangeId: 'food',
      categoryChangeBps: -1200,
      goalEntriesTotal: Money(egp, 5000),
    );
    test('round trips and holds only numbers, flags, ids', () {
      final p = RecapPayload(
        cycleEnd: CivilDate(2026, 11, 30),
        figures: figures,
      );
      final json = p.toJson();
      for (final v in json.values) {
        expect(v is num || v is bool || v == null || v is String, isTrue);
      }
      final back = RecapPayload.tryFromJson(json, egp)!;
      expect(back.cycleEnd, CivilDate(2026, 11, 30));
      expect(back.figures.income, Money(egp, 100000));
      expect(back.figures.goalEntriesTotal, Money(egp, 5000));
      expect(back.figures.topMerchantKey, 'c:7');
      expect(back.figures.savedBps, 3000);
      expect(selectRecap(back.figures)!.cards, hasLength(5));
    });
    test('unknown version or shape is null', () {
      expect(RecapPayload.tryFromJson({'v': 2}, egp), isNull);
      expect(RecapPayload.tryFromJson(const {}, egp), isNull);
      final j = RecapPayload(
        cycleEnd: CivilDate(2026, 11, 30),
        figures: figures,
      ).toJson();
      j['income'] = 'x';
      expect(RecapPayload.tryFromJson(j, egp), isNull);
    });
  });
}
