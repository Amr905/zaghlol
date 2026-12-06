// T-409 (charts-plus §2.3, §3.2, §3.4, §6): places in a category, the
// in-category value rule, the no-place sum, currencies with activity, the
// gate and the FU-522 live goal rule. Encrypted database, synthetic data.

import 'package:drift/drift.dart' show Value, Variable;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart' hide Settings;
import 'package:zaghlol/core/db/excluded_accounts_sql.dart';
import 'package:zaghlol/features/insights/data/chart_providers.dart';
import 'package:zaghlol/features/insights/data/counted_spend_sql.dart';
import 'package:zaghlol/features/insights/data/chart_repository.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol/features/insights/domain/charts_plus_gate.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/financial_fixtures.dart';

int at(int d, [int h = 10, int month = 11]) =>
    DateTime.utc(2026, month, d, h).millisecondsSinceEpoch;

void main() {
  late EncryptedDb edb;
  late AppDatabase db;
  late ChartRepository repo;
  final egp = Currency.of('EGP');
  final p = ChartPeriod(CivilDate(2026, 11, 1), CivilDate(2026, 11, 30));
  final f = ChartFilter(currency: egp);

  setUp(() async {
    edb = await EncryptedDb.open(background: false);
    db = edb.db;
    await db.into(db.accounts).insert(account('a1'));
    await db
        .into(db.accounts)
        .insert(
          account('hid', last4: '9999').copyWith(isHidden: const Value(1)),
        );
    await db
        .into(db.accounts)
        .insert(account('cash', kind: 'cash', last4: null));
    for (final c in ['sys:cash', 'dining', 'sys:savings', 'other']) {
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
    repo = ChartRepository(db);
  });
  tearDown(() => edb.close());

  Future<void> add(
    String id, {
    required int amount,
    int day = 3,
    String account = 'a1',
    String direction = 'expense',
    String status = 'posted',
    String currency = 'EGP',
    bool internal = false,
    String? category,
    String? norm,
    String? raw,
    int month = 11,
  }) => db
      .into(db.transactions)
      .insert(
        txn(
          id,
          accountId: account,
          amountMinor: amount,
          currency: currency,
        ).copyWith(
          direction: Value(direction),
          status: Value(status),
          occurredAt: Value(at(day, 10, month)),
          isInternal: Value(internal ? 1 : 0),
          categoryId: Value(category),
          merchantNorm: Value(norm),
          merchantRaw: Value(raw ?? norm),
        ),
      );

  Future<int> slice(String? id) async {
    final d =
        (await repo.categoryDonut(p, f) as ChartReady<CategoryDonut>).data;
    return d.slices.firstWhere((s) => s.categoryId == id).amount.minor;
  }

  group('places in a category', () {
    Future<void> seedDining() async {
      await add('w', amount: 5000, day: 2, category: 'sys:cash');
      // Cash payment fully covered by the withdrawal: gross 3000, cover 3000.
      await add(
        'p1',
        amount: 3000,
        account: 'cash',
        category: 'dining',
        norm: 'cafe',
      );
      await add('d1', amount: 4000, category: 'dining', norm: 'cafe');
      await add('d2', amount: 1500, category: 'dining', norm: 'grill');
      await add('d3', amount: 700, category: 'dining'); // no place
      await add('o1', amount: 900, category: 'other', norm: 'mall');
    }

    test('places + no place == the Dining slice == scopedSpend (cash-covered payment)', () async {
      await seedDining();
      final places = await repo.merchantTotals(p, f, categoryId: 'dining');
      final none = await repo.noPlaceTotal(p, f, categoryId: 'dining');
      final sum = places.fold<int>(0, (a, r) => a + r.sum) + none.amount.minor;
      expect(await slice('dining'), 9200);
      expect(sum, 9200);
      // the payment's 3000 counts for cafe inside the category
      expect(places.map((r) => (r.key, r.sum, r.count)), [
        ('cafe', 7000, 2),
        ('grill', 1500, 1),
      ]);
      expect(none.amount.minor, 700);
      expect(none.count, 1);
      final scoped = await repo.scopedSpend(p, f, categoryId: 'dining');
      expect(scoped.amount.minor, 9200);
      // other = slice - top - no place (top 1 here)
      final top1 = places.first.sum;
      expect(9200 - top1 - none.amount.minor, 1500);
    });

    test('sys:cash keeps its scopedSpend value and has no places', () async {
      await seedDining();
      final s = await repo.scopedSpend(p, f, categoryId: 'sys:cash');
      expect(s.amount.minor, 5000);
      expect(await repo.merchantTotals(p, f, categoryId: 'sys:cash'), isEmpty);
      expect((await repo.noPlaceTotal(p, f, categoryId: 'sys:cash')).count, 0);
    });

    test('uncategorised scope and the unscoped list', () async {
      await add('u1', amount: 600, norm: 'kiosk');
      await add('u2', amount: 200);
      await add('c1', amount: 100, category: 'dining', norm: 'cafe');
      final u = await repo.merchantTotals(p, f, uncategorised: true);
      expect(u.map((r) => r.key), ['kiosk']);
      expect(
        (await repo.noPlaceTotal(p, f, uncategorised: true)).amount.minor,
        200,
      );
      final all = await repo.merchantTotals(p, f);
      expect(all.map((r) => r.key), ['kiosk', 'cafe']);
      // thin wrappers: same ranking
      final top = (await repo.topMerchants(
        p,
        f,
      ) as ChartReady<List<MerchantSpend>>).data;
      expect(top.map((m) => m.merchantNorm), ['kiosk', 'cafe']);
      expect((await repo.otherMerchants(p, f, shown: 1))?.amount.minor, 100);
    });

    test('not counted: hidden account, internal transfer, declined', () async {
      await add('ok', amount: 1000, category: 'dining', norm: 'cafe');
      await add(
        'hid',
        amount: 5000,
        account: 'hid',
        category: 'dining',
        norm: 'cafe',
      );
      await add(
        'int',
        amount: 5000,
        direction: 'transfer_out',
        internal: true,
        category: 'dining',
        norm: 'cafe',
      );
      await add(
        'dec',
        amount: 5000,
        status: 'declined',
        category: 'dining',
        norm: 'cafe',
      );
      await add(
        'gbp',
        amount: 5000,
        currency: 'GBP',
        category: 'dining',
        norm: 'cafe',
      );
      for (final id in ['hid', 'int', 'dec']) {
        await add(
          'np-$id',
          amount: 5000,
          day: 4,
          account: id == 'hid' ? 'hid' : 'a1',
          direction: id == 'int' ? 'transfer_out' : 'expense',
          internal: id == 'int',
          status: id == 'dec' ? 'declined' : 'posted',
          category: 'dining',
        );
      }
      final r = await repo.merchantTotals(p, f, categoryId: 'dining');
      expect(r.map((x) => (x.key, x.sum)), [('cafe', 1000)]);
      expect((await repo.noPlaceTotal(p, f, categoryId: 'dining')).count, 0);
      expect(
        (await repo.scopedSpend(p, f, categoryId: 'dining')).amount.minor,
        1000,
      );
    });
  });

  group('currenciesWithActivity', () {
    test(
      'a currency used only in the period; not one only on a hidden account',
      () async {
        await add('e', amount: 100);
        await add('g', amount: 100, currency: 'GBP', day: 5);
        await add('old', amount: 100, currency: 'USD', day: 5, month: 9);
        await add('h', amount: 100, currency: 'KWD', account: 'hid');
        await add(
          'i',
          amount: 100,
          currency: 'EUR',
          internal: true,
          direction: 'transfer_out',
        );
        expect((await repo.currenciesWithActivity(p)).map((c) => c.code), [
          'EGP',
          'GBP',
        ]);
      },
    );
  });

  group('query plans', () {
    test('each new query uses ix_txn_currency_time or ix_txn_category_time', () async {
      await add('e', amount: 100, category: 'dining', norm: 'cafe');
      // The statements are private; this is their scope clause built from
      // the same shared fragments (`_base` + the category scope).
      final where =
          't.deleted_at IS NULL AND ${accountCountsSql('t')} '
          'AND t.currency = ? AND $countedDayBoundsSql';
      final vars = [
        Variable.withString('EGP'),
        Variable.withInt(0),
        Variable.withInt(9999999999999),
        Variable.withInt(0),
        Variable.withInt(99999),
      ];
      for (final extra in [
        ' AND t.category_id = ?',
        ' AND t.category_id IS NULL',
        '',
      ]) {
        final rows = await db
            .customSelect(
              'EXPLAIN QUERY PLAN SELECT t.merchant_norm, sum(t.amount_minor) '
              'FROM transactions t WHERE $where$extra GROUP BY t.merchant_norm',
              variables: [
                ...vars,
                if (extra.endsWith('= ?')) Variable.withString('dining'),
              ],
            )
            .get();
        final plan = rows.map((r) => r.read<String>('detail')).join(' | ');
        expect(
          plan,
          anyOf(
            contains('ix_txn_currency_time'),
            contains('ix_txn_category_time'),
          ),
        );
        expect(plan, isNot(contains('SCAN t')));
        expect(plan, isNot(contains('SCAN transactions')));
      }
      final cur = await db
          .customSelect(
            'EXPLAIN QUERY PLAN SELECT DISTINCT t.currency FROM transactions t '
            'WHERE t.deleted_at IS NULL AND t.occurred_at >= ? AND t.occurred_at < ?',
            variables: [Variable.withInt(0), Variable.withInt(9999999999999)],
          )
          .get();
      final plan = cur.map((r) => r.read<String>('detail')).join(' | ');
      expect(plan, contains('ix_txn_currency_time'));
    });
  });

  group('memo', () {
    test('a category edit and TransactionsChanged drop the memo', () async {
      await add('e', amount: 1000, category: 'dining', norm: 'cafe');
      expect(
        (await repo.merchantTotals(p, f, categoryId: 'dining')).single.sum,
        1000,
      );
      await db.customStatement(
        "UPDATE transactions SET category_id = 'other' WHERE id = 'e'",
      );
      // stale until the app's invalidation signal (TransactionsChanged)
      expect(await repo.merchantTotals(p, f, categoryId: 'dining'), isNotEmpty);
      repo.invalidate();
      expect(await repo.merchantTotals(p, f, categoryId: 'dining'), isEmpty);
      expect(
        (await repo.merchantTotals(p, f, categoryId: 'other')).single.sum,
        1000,
      );

      // a category row edit goes through watchEdits
      final sub = repo.watchEdits();
      await repo.noPlaceTotal(p, f, categoryId: 'other');
      expect(repo.memoSize, greaterThan(0));
      await (db.update(db.categories)..where((c) => c.id.equals('other')))
          .write(const CategoriesCompanion(nameEn: Value('renamed')));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(repo.memoSize, 0);
      await sub.cancel();
    });
  });

  group('FU-522 everyday figure uses the live goal rule', () {
    Future<void> goal(String txnId, {String currency = 'EGP'}) async {
      await db
          .into(db.goals)
          .insert(
            GoalsCompanion.insert(
              id: 'g1',
              name: 'Trip',
              icon: 'flag',
              unit: 'money',
              currency: Value(currency),
              targetMinor: const Value(1000000),
              status: 'active',
              createdAt: t0,
              updatedAt: t0,
            ),
          );
      await db
          .into(db.goalEntries)
          .insert(
            GoalEntriesCompanion.insert(
              id: 'ge1',
              goalId: 'g1',
              kind: 'txn',
              amountMinor: 700,
              txnId: Value(txnId),
              entryDate: '2026-11-03',
              createdAt: t0,
            ),
          );
    }

    Future<int> everyday() async =>
        (await repo.dailyEverydaySpend(p, f)).fold<int>(0, (a, b) => a + b);

    test('an entry that still counts keeps its transaction out', () async {
      await add('s', amount: 700, category: 'sys:savings');
      await add('x', amount: 300);
      await goal('s');
      expect(await everyday(), 300);
    });

    test('a transaction moved out of Savings counts again', () async {
      await add('s', amount: 700, category: 'dining');
      await add('x', amount: 300);
      await goal('s');
      expect(await everyday(), 1000);
    });

    test('a removed entry counts again', () async {
      await add('s', amount: 700, category: 'sys:savings');
      await goal('s');
      expect(await everyday(), 0);
      await db.delete(db.goalEntries).go();
      expect(await everyday(), 700);
    });
  });

  group('ChartsPlusGate', () {
    test('is off; the provider can be overridden to on', () {
      expect(ChartsPlusGate.enabled, isFalse);
      final off = ProviderContainer();
      addTearDown(off.dispose);
      expect(off.read(chartsPlusEnabledProvider), isFalse);
      final on = ProviderContainer(
        overrides: [chartsPlusEnabledProvider.overrideWithValue(true)],
      );
      addTearDown(on.dispose);
      expect(on.read(chartsPlusEnabledProvider), isTrue);
    });
  });
}
