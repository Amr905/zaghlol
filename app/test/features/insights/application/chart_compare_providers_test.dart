// T-413 (charts-plus §2, D-110): the compare read model on a seeded
// encrypted database. Synthetic data only.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart' hide Settings;
import 'package:zaghlol/core/db/app_database_providers.dart';
import 'package:zaghlol/core/db/daos/settings_dao.dart';
import 'package:zaghlol/core/settings/settings_repository.dart';
import 'package:zaghlol/features/backup/application/backup_contents.dart';
import 'package:zaghlol/features/budget/application/budget_providers.dart';
import 'package:zaghlol/features/gold/application/gating.dart';
import 'package:zaghlol/features/insights/application/chart_compare_providers.dart';
import 'package:zaghlol/features/insights/data/chart_providers.dart';
import 'package:zaghlol/features/insights/domain/chart_compare_periods.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol/features/insights/domain/chart_period_selection.dart';
import 'package:zaghlol/features/insights/presentation/charts/charts_providers.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/financial_fixtures.dart';

int at(int y, int m, int d) => DateTime.utc(y, m, d, 10).millisecondsSinceEpoch;

class _Today extends TodayNotifier {
  _Today(this.day);
  final CivilDate day;
  @override
  CivilDate build() => day;
}

void main() {
  late EncryptedDb edb;
  late AppDatabase db;
  final egp = Currency.of('EGP');
  final f = ChartFilter(currency: egp);
  final nov = ChartPeriod(CivilDate(2026, 10, 25), CivilDate(2026, 11, 10));
  var n = 0;

  setUp(() async {
    edb = await EncryptedDb.open(background: false);
    db = edb.db;
    await db.into(db.accounts).insert(account('a1'));
    await db.into(db.accounts).insert(account('a2', last4: '5555'));
    await db
        .into(db.accounts)
        .insert(
          account('hid', last4: '9999').copyWith(isHidden: const Value(1)),
        );
    for (final c in ['bills', 'dining', 'groceries', 'other']) {
      await db
          .into(db.categories)
          .insert(
            CategoriesCompanion.insert(
              id: c,
              nameAr: c,
              nameEn: c,
              icon: 'x',
              color: '#000000',
              bucket: 'wants',
              sort: 0,
            ),
          );
    }
  });
  tearDown(() => edb.close());

  Future<void> add(
    int y,
    int m,
    int d,
    int amount, {
    String category = 'other',
    String? norm,
    String account = 'a1',
    String currency = 'EGP',
    String status = 'posted',
    bool internal = false,
  }) => db
      .into(db.transactions)
      .insert(
        txn(
          't${n++}',
          accountId: account,
          amountMinor: amount,
          currency: currency,
        ).copyWith(
          occurredAt: Value(at(y, m, d)),
          categoryId: Value(category),
          merchantNorm: Value(norm),
          merchantRaw: Value(norm),
          status: Value(status),
          isInternal: Value(internal ? 1 : 0),
        ),
      );

  /// Bills in the Nov-named cycle (now) and the three before it.
  Future<void> seedBills({bool withAugust = true}) async {
    await add(2026, 10, 27, 120000, category: 'bills'); // now: 1,200.00
    await add(2026, 9, 27, 110000, category: 'bills'); // Oct cycle
    await add(2026, 8, 27, 100000, category: 'bills'); // Sep cycle
    if (withAugust) {
      await add(2026, 7, 27, 90000, category: 'bills'); // Aug cycle
      await add(2026, 7, 1, 1000); // data starts before 25 Jul
    } else {
      await add(2026, 8, 20, 1000); // data starts 20 Aug
    }
  }

  ProviderContainer open({
    bool plus = true,
    bool gold = false,
    CivilDate? today,
    PaydaySchedule? schedule,
  }) {
    final c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWith((ref) async => edb.db),
        paydayScheduleProvider.overrideWith(
          (ref) async => schedule ?? PaydaySchedule.single(25),
        ),
        todayProvider.overrideWith(
          () => _Today(today ?? CivilDate(2026, 11, 10)),
        ),
        chartsPlusEnabledProvider.overrideWithValue(plus),
      ],
    );
    addTearDown(c.dispose);
    if (gold) {
      c.read(entitlementStateProvider.notifier).debugOverride(true);
    }
    return c;
  }

  Future<ProviderContainer> openWith(
    ChartPeriodSelection selection, {
    bool plus = true,
    bool gold = false,
    CivilDate? today,
    PaydaySchedule? schedule,
  }) async {
    final c = open(plus: plus, gold: gold, today: today, schedule: schedule);
    await c.read(chartPeriodSelectionProvider.future);
    await c.read(chartPeriodSelectionProvider.notifier).select(selection);
    return c;
  }

  Future<CompareData?> compare(
    ProviderContainer c,
    ChartId chart,
    CompareBasis b, {
    String code = 'EGP',
  }) => c.read(chartCompareProvider((chart, code, b)).future);

  int then(CompareData d, String id) => d.then[id] ?? 0;

  group('previous', () {
    test('December on 6 Dec compares 25 Oct - 5 Nov', () async {
      await add(2026, 12, 1, 5000, category: 'dining');
      await add(2026, 10, 30, 3000, category: 'dining');
      await add(2026, 11, 20, 9000, category: 'dining'); // after the cut
      final c = await openWith(
        ChartPeriodSelection.thisCycle,
        today: CivilDate(2026, 12, 6),
      );
      final d = (await compare(
        c,
        ChartId.categoryDonut,
        CompareBasis.previous,
      ))!;
      expect(d.thenPeriods.single.key, '2026-10-25..2026-11-05');
      expect(d.now, {'dining': 5000});
      expect(d.then, {'dining': 3000});
    });
  });

  group('average', () {
    test(
      'Bills 900 / 1,000 / 1,100 before November 1,200: then 1,000, +20 %',
      () async {
        await seedBills();
        final c = await openWith(ChartPeriodSelection.thisCycle);
        final d = (await compare(
          c,
          ChartId.categoryDonut,
          CompareBasis.average,
        ))!;
        expect(d.countedPeriods, 3);
        expect(d.now['bills'], 120000);
        expect(then(d, 'bills'), 100000);
        expect(changeBp(120000, 100000), 2000);
      },
    );

    test(
      'data from 20 Aug: two cycles, 1,050.00, +14 %, label count 2',
      () async {
        await seedBills(withAugust: false);
        final c = await openWith(ChartPeriodSelection.thisCycle);
        final d = (await compare(
          c,
          ChartId.categoryDonut,
          CompareBasis.average,
        ))!;
        expect(d.countedPeriods, 2);
        expect(then(d, 'bills'), 105000);
        expect(changeBp(d.now['bills']!, then(d, 'bills')), 1429);
        final g = d.grouped(maxGroups: 6);
        expect(g.groups.first, const CompareGroup('bills', 120000, 105000));
      },
    );

    test('rounds the per-item mean half away from zero', () async {
      await seedBills();
      // 3 periods: 1000 + 1100 + 901 -> mean 1000.33 -> 100033? use odd sum
      await add(2026, 9, 28, 1, category: 'dining'); // Oct cycle: 0.01
      await add(2026, 8, 28, 1, category: 'dining'); // Sep cycle: 0.01
      await add(2026, 7, 28, 1, category: 'dining'); // Aug cycle: 0.01
      await add(2026, 7, 29, 1, category: 'groceries'); // sum 1 / 3 -> 0
      await add(2026, 8, 29, 1, category: 'groceries'); // sum 2 / 3 -> 1
      final c = await openWith(ChartPeriodSelection.thisCycle);
      final d = (await compare(
        c,
        ChartId.categoryDonut,
        CompareBasis.average,
      ))!;
      expect(then(d, 'dining'), 1);
      expect(then(d, 'groceries'), 1);
    });

    test('offered only with at least two counted periods (EC-87)', () async {
      await add(2026, 9, 20, 1000); // data starts 20 Sep: one cycle counts
      await add(2026, 10, 27, 5000, category: 'bills');
      final c = await openWith(ChartPeriodSelection.thisCycle);
      expect(
        await compare(c, ChartId.categoryDonut, CompareBasis.average),
        isNull,
      );
      final o = await c.read(
        compareOptionsProvider((ChartId.categoryDonut, 'EGP')).future,
      );
      expect(o, isNot(contains(CompareBasis.average)));
    });

    test('a calendar month averages the months before it', () async {
      await add(2026, 7, 1, 100);
      await add(2026, 10, 3, 3000, category: 'bills');
      await add(2026, 9, 3, 6000, category: 'bills');
      await add(2026, 8, 3, 9000, category: 'bills');
      await add(2026, 11, 4, 7000, category: 'bills');
      final c = await openWith(
        const ChartPeriodSelection(ChartPreset.thisMonth),
      );
      final d = (await compare(
        c,
        ChartId.categoryDonut,
        CompareBasis.average,
      ))!;
      expect(d.countedPeriods, 3);
      expect(then(d, 'bills'), 6000);
    });
  });

  group('last year', () {
    test('first transaction 1 Mar 2026: hidden for November 2026', () async {
      await add(2026, 3, 1, 1000);
      await add(2026, 10, 27, 5000, category: 'bills');
      final c = await openWith(ChartPeriodSelection.thisCycle);
      expect(
        await compare(c, ChartId.categoryDonut, CompareBasis.lastYear),
        isNull,
      );
      final o = await c.read(
        compareOptionsProvider((ChartId.categoryDonut, 'EGP')).future,
      );
      expect(o, isNot(contains(CompareBasis.lastYear)));
    });

    test('a cycle compares with the cycle of the same name, cut', () async {
      await add(2025, 10, 20, 100); // data starts before that cycle
      await add(2025, 10, 26, 7000, category: 'dining');
      await add(2025, 11, 20, 9000, category: 'dining'); // after the cut
      await add(2026, 10, 27, 5000, category: 'dining');
      final c = await openWith(ChartPeriodSelection.thisCycle);
      final d = (await compare(
        c,
        ChartId.categoryDonut,
        CompareBasis.lastYear,
      ))!;
      expect(d.thenPeriods.single.key, '2025-10-25..2025-11-10');
      expect(d.then, {'dining': 7000});
    });

    test('a calendar month uses the same month a year back', () async {
      await add(2025, 10, 15, 100); // data starts before that month
      await add(2025, 11, 3, 4000, category: 'dining');
      await add(2025, 11, 25, 8000, category: 'dining');
      await add(2026, 11, 2, 5000, category: 'dining');
      final c = await openWith(
        const ChartPeriodSelection(ChartPreset.thisMonth),
      );
      final d = (await compare(
        c,
        ChartId.categoryDonut,
        CompareBasis.lastYear,
      ))!;
      expect(d.thenPeriods.single.key, '2025-11-01..2025-11-10');
      expect(d.then, {'dining': 4000});
    });

    test('hidden when its dates equal previous (this year)', () async {
      await add(2020, 1, 1, 100);
      await add(2026, 3, 3, 5000, category: 'dining');
      await add(2025, 3, 3, 5000, category: 'dining');
      final c = await openWith(
        const ChartPeriodSelection(ChartPreset.thisYear),
      );
      final o = await c.read(
        compareOptionsProvider((ChartId.categoryDonut, 'EGP')).future,
      );
      expect(o, [CompareBasis.previous]);
    });

    test('29 Feb compares with 28 Feb', () async {
      await add(2027, 2, 28, 4000, category: 'dining');
      await add(2028, 2, 29, 5000, category: 'dining');
      final c = await openWith(
        ChartPeriodSelection.custom(
          CivilDate(2028, 2, 29),
          CivilDate(2028, 2, 29),
        ),
        today: CivilDate(2028, 6, 1),
      );
      final d = (await compare(
        c,
        ChartId.categoryDonut,
        CompareBasis.lastYear,
      ))!;
      expect(d.thenPeriods.single.key, '2027-02-28..2027-02-28');
      expect(d.then, {'dining': 4000});
      expect(d.now, {'dining': 5000});
    });
  });

  group('previous availability and options', () {
    test('hidden when the compared period has no spend', () async {
      await add(2026, 10, 27, 5000, category: 'bills');
      final c = await openWith(ChartPeriodSelection.thisCycle);
      final o = await c.read(
        compareOptionsProvider((ChartId.categoryDonut, 'EGP')).future,
      );
      expect(o, isEmpty);
      expect(
        await c.read(
          chartCompareEffectiveProvider((ChartId.categoryDonut, 'EGP')).future,
        ),
        isNull,
      );
    });

    test('everything on offer, in order', () async {
      await seedBills();
      await add(2025, 10, 28, 2000, category: 'bills');
      await add(2025, 6, 1, 100);
      final c = await openWith(ChartPeriodSelection.thisCycle);
      final o = await c.read(
        compareOptionsProvider((ChartId.categoryDonut, 'EGP')).future,
      );
      expect(o, [
        CompareBasis.previous,
        CompareBasis.average,
        CompareBasis.lastYear,
      ]);
    });

    test('gate off: no options', () async {
      await seedBills();
      final c = await openWith(ChartPeriodSelection.thisCycle, plus: false);
      expect(
        await c.read(
          compareOptionsProvider((ChartId.categoryDonut, 'EGP')).future,
        ),
        isEmpty,
      );
    });

    test('a chart without compare is refused', () async {
      final c = await openWith(ChartPeriodSelection.thisCycle);
      await expectLater(
        compare(c, ChartId.cashFlow, CompareBasis.previous),
        throwsA(isA<ArgumentError>()),
      );
    });
  });

  group('EC-86 payday change', () {
    test('each period keeps its own dates', () async {
      final s = PaydaySchedule([
        PaydayEra(null, 25),
        PaydayEra(CivilDate(2026, 11, 1), 5),
      ]);
      final today = CivilDate(2026, 11, 20);
      final cur = s.cycleOn(today);
      final prev = s.before(cur);
      await add(
        cur.start.year,
        cur.start.month,
        cur.start.day,
        2000,
        category: 'dining',
      );
      await add(
        prev.start.year,
        prev.start.month,
        prev.start.day,
        1500,
        category: 'dining',
      );
      final c = await openWith(
        ChartPeriodSelection.thisCycle,
        today: today,
        schedule: s,
      );
      final d = (await compare(
        c,
        ChartId.categoryDonut,
        CompareBasis.previous,
      ))!;
      expect(d.thenPeriods.single.from, prev.start);
      expect(d.now, {'dining': 2000});
      expect(d.then, {'dining': 1500});
    });
  });

  group('EC-88 hidden account', () {
    test('a Talabat row on a hidden account is in neither side', () async {
      await add(2026, 10, 28, 30000, norm: 'talabat', account: 'hid');
      await add(2026, 9, 28, 30000, norm: 'talabat', account: 'hid');
      await add(2025, 10, 28, 30000, norm: 'talabat', account: 'hid');
      await seedBills();
      await add(2026, 10, 29, 4000, norm: 'cafe');
      await add(2025, 10, 29, 4000, norm: 'cafe');
      await add(2025, 6, 1, 100);
      final c = await openWith(ChartPeriodSelection.thisCycle);
      for (final b in CompareBasis.values) {
        for (final ch in [
          ChartId.topMerchants,
          ChartId.cardsSplit,
          ChartId.categoryDonut,
        ]) {
          final d = (await compare(c, ch, b))!;
          expect(d.now.containsKey('talabat'), isFalse, reason: '$b $ch');
          expect(d.then.containsKey('talabat'), isFalse, reason: '$b $ch');
          expect(d.now.containsKey('hid'), isFalse);
          expect(d.then.containsKey('hid'), isFalse);
        }
      }
      expect(
        (await compare(
          c,
          ChartId.topMerchants,
          CompareBasis.previous,
        ))!.now['cafe'],
        4000,
      );
    });
  });

  group('FR-CHT-13 now equals the chart value', () {
    test('categories, places and cards', () async {
      await add(2026, 10, 27, 12000, category: 'bills', norm: 'telco');
      await add(
        2026,
        10,
        28,
        8000,
        category: 'dining',
        norm: 'cafe',
        account: 'a2',
      );
      await add(2026, 10, 29, 3000, category: 'dining', norm: 'cafe');
      await add(2026, 10, 30, 500, category: 'groceries');
      await add(
        2026,
        10,
        30,
        7700,
        norm: 'cafe',
        internal: true,
      ); // not counted
      await add(2026, 10, 31, 6600, norm: 'gone', status: 'declined');
      await add(2026, 9, 27, 4000, category: 'bills', norm: 'telco');
      final c = await openWith(ChartPeriodSelection.thisCycle);
      final repo = await c.read(chartRepositoryProvider.future);

      final cats =
          (await repo.categoryDonut(nov, f) as ChartReady<CategoryDonut>).data;
      final dc = (await compare(
        c,
        ChartId.categoryDonut,
        CompareBasis.previous,
      ))!;
      expect(dc.now, {
        for (final s in cats.slices) s.categoryId ?? '': s.amount.minor,
      });

      final places = await repo.topMerchants(nov, f, limit: 50);
      final dp = (await compare(
        c,
        ChartId.topMerchants,
        CompareBasis.previous,
      ))!;
      expect(dp.now, {
        for (final p in (places as ChartReady<List<MerchantSpend>>).data)
          p.merchantNorm: p.amount.minor,
      });

      final cards =
          (await repo.cardsSplit(nov, f) as ChartReady<List<CardSpend>>).data;
      final dk = (await compare(c, ChartId.cardsSplit, CompareBasis.previous))!;
      expect(dk.now, {for (final s in cards) s.accountId: s.spend.minor});
      expect(dk.names['a2'], 'Synthetic a2');
      expect(dk.then.keys, ['a1']);
    });
  });

  group('Top places limit', () {
    Future<void> seedPlaces() async {
      for (var i = 0; i < 8; i++) {
        await add(2026, 10, 27, 10000 - i * 100, norm: 'p$i');
        await add(2026, 9, 27, 5000, norm: 'p$i');
      }
    }

    test('Free never shows more than 5 named places', () async {
      await seedPlaces();
      final c = await openWith(ChartPeriodSelection.thisCycle);
      final d = (await compare(
        c,
        ChartId.topMerchants,
        CompareBasis.previous,
      ))!;
      final g = d.grouped(maxGroups: 6);
      expect(g.groups.where((x) => x.id != null).length, 5);
      expect(g.groups.last.id, isNull);
      expect(g.totalNow, d.now.values.fold<int>(0, (a, b) => a + b));
    });

    test('Gold sees up to 10, the plot width still caps it', () async {
      await seedPlaces();
      final c = await openWith(ChartPeriodSelection.thisCycle, gold: true);
      final d = (await compare(
        c,
        ChartId.topMerchants,
        CompareBasis.previous,
      ))!;
      expect(
        d.grouped(maxGroups: 6).groups.where((x) => x.id != null).length,
        6,
      );
      expect(
        d.grouped(maxGroups: 20).groups.where((x) => x.id != null).length,
        8,
      );
    });
  });

  group('EC-90 currency list', () {
    Future<void> seedUsd() async {
      await add(2026, 10, 27, 5000);
      await add(2026, 10, 2, 7000, currency: 'USD', category: 'dining');
      await add(2026, 9, 28, 7000, currency: 'USD', category: 'dining');
      await add(2026, 9, 20, 100);
    }

    test(
      'gate on: USD spent only before is offered, then-only groups',
      () async {
        await seedUsd();
        final c = await openWith(ChartPeriodSelection.thisCycle);
        // October 2 is after the cut (25 Sep..11 Oct): inside; so is 28 Sep.
        final list = await c.read(chartsCurrenciesProvider.future);
        expect([for (final x in list) x.code], ['EGP', 'USD']);
        final d = (await compare(
          c,
          ChartId.categoryDonut,
          CompareBasis.previous,
          code: 'USD',
        ))!;
        expect(d.now, isEmpty);
        expect(d.then, {'dining': 14000});
        final g = d.grouped(maxGroups: 6).groups;
        expect(g.single, const CompareGroup('dining', 0, 14000));
      },
    );

    test('gate off: the list is unchanged', () async {
      await seedUsd();
      final c = await openWith(ChartPeriodSelection.thisCycle, plus: false);
      final list = await c.read(chartsCurrenciesProvider.future);
      expect([for (final x in list) x.code], ['EGP']);
    });
  });

  group('the remembered choice', () {
    test('default previous; a pick survives a restart', () async {
      final a = open();
      expect(
        await a.read(chartCompareSettingProvider.future),
        CompareBasis.previous,
      );
      await a
          .read(chartCompareSettingProvider.notifier)
          .select(CompareBasis.average);
      final b = open();
      expect(
        await b.read(chartCompareSettingProvider.future),
        CompareBasis.average,
      );
      expect(await SettingsDao(edb.db).read('charts.compare'), 'average');
    });

    test(
      'an unavailable pick shows the first available one, not overwritten',
      () async {
        await add(2026, 10, 27, 5000, category: 'bills');
        await add(2026, 9, 27, 4000, category: 'bills');
        final c = open();
        await c
            .read(chartCompareSettingProvider.notifier)
            .select(CompareBasis.lastYear);
        final key = (ChartId.categoryDonut, 'EGP');
        expect(
          await c.read(chartCompareEffectiveProvider(key).future),
          CompareBasis.previous,
        );
        expect(await SettingsDao(edb.db).read('charts.compare'), 'lastYear');
      },
    );

    test('charts.compare is in the settings backup round trip', () async {
      final dao = SettingsDao(edb.db);
      await SettingsRepository(dao)
          .set(chartCompareSetting, CompareBasis.lastYear);
      final restored = decodeSettings(encodeSettings(await dao.all()));
      final target = await EncryptedDb.open();
      addTearDown(target.close);
      final dao2 = SettingsDao(target.db);
      for (final e in restored.entries) {
        await dao2.write(e.key, e.value, at: 1);
      }
      final repo2 = SettingsRepository(dao2);
      expect(await repo2.get(chartCompareSetting), CompareBasis.lastYear);
      await dao2.write('charts.compare', 'bogus', at: 2);
      expect(await repo2.get(chartCompareSetting), CompareBasis.previous);
    });
  });
}
