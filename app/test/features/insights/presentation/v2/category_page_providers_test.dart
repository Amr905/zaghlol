// T-414 (charts-plus §3, FR-CHT-15..19, EC-89, EC-92..95): the S-29 read
// model on an encrypted database with synthetic data. Dining in November:
// 2,070.00 in 24 rows (16 at Talabat, 6 at Cilantro, one cash-covered
// payment, one row without a place), budget 2,500.00.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart' hide Settings;
import 'package:zaghlol/core/db/app_database_providers.dart';
import 'package:zaghlol/features/ingestion/data/device_local_zone.dart';
import 'package:zaghlol/features/budget/application/budget_providers.dart';
import 'package:zaghlol/features/insights/domain/chart_period_selection.dart';
import 'package:zaghlol/features/insights/presentation/v2/category_page_providers.dart';
import 'package:zaghlol/features/transactions/data/transactions_providers.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../../core/db/financial_fixtures.dart';

int at(int m, int d, [int h = 10]) =>
    DateTime.utc(2026, m, d, h).millisecondsSinceEpoch;

void main() {
  late EncryptedDb edb;
  late AppDatabase db;
  late ProviderContainer container;

  Future<void> add(
    String id, {
    required int amount,
    required int when,
    String account = 'a1',
    String? category,
    String? norm,
    String currency = 'EGP',
  }) => db
      .into(db.transactions)
      .insert(
        txn(
          id,
          accountId: account,
          amountMinor: amount,
          currency: currency,
          occurredAt: when,
        ).copyWith(
          categoryId: Value(category),
          merchantNorm: Value(norm),
          merchantRaw: Value(norm),
        ),
      );

  Future<void> budget(
    String id,
    String category,
    int limit, {
    String currency = 'EGP',
  }) => db
      .into(db.budgets)
      .insert(
        BudgetsCompanion.insert(
          id: id,
          currency: currency,
          limitMinor: limit,
          period: 'cycle',
          createdAt: 0,
          categoryId: Value(category),
        ),
      );

  ProviderContainer mk() {
    final c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWith((ref) async => db),
        clockProvider.overrideWithValue(() => DateTime.utc(2026, 11, 10, 10)),
        localZoneProvider.overrideWithValue(const FixedLocalZone(120)),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  const sel = ChartPeriodSelection.thisCycle;
  const dining = CategoryPageKey('EGP', 'dining', sel);

  // autoDispose: hold a listener so a slow provider is not dropped mid-load.
  Future<T> read<T>(FutureProvider<T> p) {
    final sub = container.listen(p, (_, _) {});
    return container.read(p.future).whenComplete(sub.close);
  }

  setUp(() async {
    edb = await EncryptedDb.open(background: false);
    db = edb.db;
    await db.into(db.accounts).insert(account('a1'));
    await db
        .into(db.accounts)
        .insert(account('cash', kind: 'cash', last4: null));
    await db
        .into(db.accounts)
        .insert(
          account('hid', last4: '9999').copyWith(isHidden: const Value(1)),
        );
    for (final (id, bucket) in [
      ('sys:cash', 'wants'),
      ('dining', 'wants'),
      ('rent', 'obligations'),
    ]) {
      await db
          .into(db.categories)
          .insert(
            CategoriesCompanion.insert(
              id: id,
              nameAr: 'ar-$id',
              nameEn: 'en-$id',
              icon: 'x',
              color: '#000000',
              bucket: bucket,
              sort: 0,
            ),
          );
    }
    await db
        .into(db.categories)
        .insert(
          CategoriesCompanion.insert(
            id: 'old',
            nameAr: 'قديمة',
            nameEn: 'Old one',
            icon: 'x',
            color: '#000000',
            bucket: 'wants',
            sort: 1,
            isArchived: const Value(1),
          ),
        );
    await add('jun', amount: 100000, when: at(6, 10), category: 'dining');
    await add('w', amount: 100000, when: at(11, 1), category: 'sys:cash');
    for (var i = 0; i < 16; i++) {
      await add(
        't$i',
        amount: 4750,
        when: at(11, 2 + i % 8),
        category: 'dining',
        norm: 'talabat',
      );
    }
    for (var i = 0; i < 6; i++) {
      await add(
        'c$i',
        amount: i == 5 ? 7000 : 6000,
        when: at(11, 2 + i),
        category: 'dining',
        norm: 'cilantro',
      );
    }
    // Paid from the cash pool (fully covered by the withdrawal above).
    await add(
      'pay',
      amount: 30000,
      when: at(11, 3),
      account: 'cash',
      category: 'dining',
      norm: 'cafe',
    );
    await add('np', amount: 64000, when: at(11, 4), category: 'dining');
    // A "not mine" account row is in no figure.
    await add(
      'hid',
      amount: 99900,
      when: at(11, 5),
      account: 'hid',
      category: 'dining',
      norm: 'talabat',
    );
    await add('rent', amount: 500000, when: at(11, 1), category: 'rent');
    await budget('b-dining', 'dining', 250000);
    container = mk();
  });
  tearDown(() => edb.close());

  group('figures', () {
    test('Dining in November: spent, left, average, share, count', () async {
      final f = await read(categoryPageFiguresProvider(dining));
      expect(f.exists, isTrue);
      expect(f.amount.minor, 207000);
      expect(f.count, 24);
      expect(f.average!.minor, 8625);
      expect(f.leftOfBudget!.minor, 43000);
      // 2,070.00 of 7,770.00 (rent 5,000.00 and 700.00 of uncovered cash)
      expect(f.shareBp, inInclusiveRange(2660, 2670));
      expect(await read(categoryPageCountProvider(dining)), 24);
    });

    test(
      'a month period or a budget in another currency has no left figure',
      () async {
        final month = await read(
          categoryPageFiguresProvider(
            const CategoryPageKey(
              'EGP',
              'dining',
              ChartPeriodSelection(ChartPreset.thisMonth),
            ),
          ),
        );
        expect(month.leftOfBudget, isNull);
        expect(month.count, 24);

        await budget('b-rent-usd', 'rent', 100000, currency: 'USD');
        final rent = await read(
          categoryPageFiguresProvider(
            const CategoryPageKey('EGP', 'rent', sel),
          ),
        );
        expect(rent.amount.minor, 500000);
        expect(rent.leftOfBudget, isNull);
        final periods = await read(
          categoryPagePeriodsProvider(
            const CategoryPageKey('EGP', 'rent', sel),
          ),
        );
        expect(periods.budgetLine, isNull);
      },
    );

    test('uncategorised: figures, no budget, tip is its own line', () async {
      await add('u1', amount: 2500, when: at(11, 6));
      const key = CategoryPageKey('EGP', null, sel);
      final f = await read(categoryPageFiguresProvider(key));
      expect(f.amount.minor, 2500);
      expect(f.count, 1);
      expect(f.leftOfBudget, isNull);
      expect(
        (await read(categoryPageTipProvider(key)))!.kind,
        CategoryTipKind.uncategorised,
      );
      expect((await read(categoryPagePeriodsProvider(key))).budgetLine, isNull);
    });

    test('other currencies: the same category in USD', () async {
      await add(
        'usd',
        amount: 5000,
        when: at(11, 6),
        category: 'dining',
        currency: 'USD',
      );
      final f = await read(categoryPageFiguresProvider(dining));
      expect(f.otherCurrencies.map((m) => (m.currency.code, m.minor)), [
        ('USD', 5000),
      ]);
    });

    test(
      'a slice that is gone: empty data, name still found (EC-89)',
      () async {
        await db.delete(db.transactions).go();
        final f = await read(categoryPageFiguresProvider(dining));
        expect(f.exists, isFalse);
        expect(f.amount.minor, 0);
        expect(f.average, isNull);
        expect(f.leftOfBudget, isNull);
        expect(await read(categoryPageTipProvider(dining)), isNull);
        expect((await read(categoryNameProvider('dining')))!.en, 'en-dining');
      },
    );
  });

  test('archived category resolves to its own name', () async {
    final n = await read(categoryNameProvider('old'));
    expect((n!.ar, n.en), ('قديمة', 'Old one'));
    expect(await read(categoryNameProvider('nope')), isNull);
  });

  group('six periods', () {
    test('Jun..Nov with the budget line at 2,500.00', () async {
      final p = await read(categoryPagePeriodsProvider(dining));
      expect(p.bars.map((b) => b.period.from.month), [6, 7, 8, 9, 10, 11]);
      expect(p.bars.map((b) => b.minor), [100000, 0, 0, 0, 0, 207000]);
      expect(p.bars.last.inProgress, isTrue);
      expect(p.bars.every((b) => b.hasData), isTrue);
      expect(p.budgetLine!.minor, 250000);
    });

    // FU-549: the six bars of "last 6 cycles" are cycles too, so the page
    // draws today's budget across them like it does for one cycle.
    test('the "last 6 cycles" preset draws the budget line', () async {
      final p = await read(
        categoryPagePeriodsProvider(
          const CategoryPageKey(
            'EGP',
            'dining',
            ChartPeriodSelection(ChartPreset.last6Cycles),
          ),
        ),
      );
      expect(p.budgetLine!.minor, 250000);
      expect(p.bars, hasLength(6));
    });

    test(
      'slots before the first data day are no data; no line in month mode',
      () async {
        await (db.delete(
          db.transactions,
        )..where((t) => t.id.equals('jun'))).go();
        container = mk();
        final p = await read(categoryPagePeriodsProvider(dining));
        expect(p.bars.map((b) => b.hasData), [
          false,
          false,
          false,
          false,
          false,
          true,
        ]);
        // A rolling period draws month buckets: no budget line (BR-CHT-08).
        final rolling = await read(
          categoryPagePeriodsProvider(
            const CategoryPageKey(
              'EGP',
              'dining',
              ChartPeriodSelection(ChartPreset.last3Months),
            ),
          ),
        );
        expect(rolling.budgetLine, isNull);
      },
    );
  });

  group('places', () {
    test(
      'rows + no place + other add up to the slice, cash-covered included',
      () async {
        final pl = await read(categoryPagePlacesProvider(dining));
        expect(pl.top.map((r) => (r.key, r.amount.minor, r.count)), [
          ('talabat', 76000, 16),
          ('cilantro', 37000, 6),
          ('cafe', 30000, 1),
        ]);
        expect(pl.noPlace!.minor, 64000);
        expect(pl.noPlaceCount, 1);
        expect(pl.other, isNull);
        final sum =
            pl.top.fold<int>(0, (a, r) => a + r.amount.minor) +
            pl.noPlace!.minor +
            (pl.other?.minor ?? 0);
        expect(sum, 207000);
        expect(pl.cashNote, isFalse);
      },
    );

    test('top five only; the rest is Other', () async {
      for (var i = 0; i < 4; i++) {
        await add(
          'x$i',
          amount: 1000 + i,
          when: at(11, 7),
          category: 'dining',
          norm: 'x$i',
        );
      }
      final pl = await read(categoryPagePlacesProvider(dining));
      expect(pl.top, hasLength(5));
      final total =
          pl.top.fold<int>(0, (a, r) => a + r.amount.minor) +
          pl.noPlace!.minor +
          pl.other!.minor;
      expect(total, 207000 + 4006);
      expect(pl.other!.minor, greaterThan(0));
    });

    test('sys:savings has no rows and no "other" row (T-431)', () async {
      await db
          .into(db.categories)
          .insert(
            CategoriesCompanion.insert(
              id: 'sys:savings',
              nameAr: 'ادخار',
              nameEn: 'Savings',
              icon: 'x',
              color: '#000000',
              bucket: 'savings',
              sort: 0,
            ),
          );
      await add(
        'sv',
        amount: 50000,
        when: at(11, 5),
        category: 'sys:savings',
        norm: 'Transfer to savings',
      );
      final pl = await read(
        categoryPagePlacesProvider(
          const CategoryPageKey('EGP', 'sys:savings', sel),
        ),
      );
      expect(pl.top, isEmpty);
      expect(pl.other, isNull);
      expect(pl.noPlace, isNull);
      expect(pl.cashNote, isFalse);
    });

    test('sys:cash has the cash note and no rows', () async {
      final pl = await read(
        categoryPagePlacesProvider(
          const CategoryPageKey('EGP', 'sys:cash', sel),
        ),
      );
      expect(pl.cashNote, isTrue);
      expect(pl.top, isEmpty);
    });
  });

  group('tip', () {
    test('Talabat 36.71 % is bigPlace with a saving of 380.00', () async {
      final t = (await read(categoryPageTipProvider(dining)))!;
      expect(t.kind, CategoryTipKind.bigPlace);
      expect(t.shareBp, 3671);
      expect(t.saving, 38000);
      expect(t.placeKey, 'talabat');
    });

    test('the same data in an essential category has no saving', () async {
      await db.delete(db.transactions).go();
      await add('w', amount: 100000, when: at(11, 1), category: 'sys:cash');
      for (var i = 0; i < 16; i++) {
        await add(
          'r$i',
          amount: 4750,
          when: at(11, 2 + i % 8),
          category: 'rent',
          norm: 'landlord',
        );
      }
      await add(
        'r-x',
        amount: 131000,
        when: at(11, 3),
        category: 'rent',
        norm: 'other',
      );
      final t = (await read(
        categoryPageTipProvider(const CategoryPageKey('EGP', 'rent', sel)),
      ))!;
      expect(t.kind, CategoryTipKind.bigPlace);
      expect(t.saving, isNull);
    });
  });
}
