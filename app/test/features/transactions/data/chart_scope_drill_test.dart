// T-412 (D-111, FR-CHT-19): a chart drill lists exactly the rows the chart
// counts (same count, same sum); the ordinary list is unchanged. Encrypted
// database, synthetic data.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart';
import 'package:zaghlol/core/db/daos/transactions_dao.dart';
import 'package:zaghlol/features/insights/data/chart_repository.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol/features/insights/presentation/charts/chart_drill.dart';
import 'package:zaghlol/features/transactions/data/drift_transaction_repository.dart';
import 'package:zaghlol/features/transactions/domain/transaction.dart';
import 'package:zaghlol/features/transactions/presentation/list/txn_list_providers.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/financial_fixtures.dart';

/// UTC instant of [h]:[m] on [month]/[d] 2026 (stored offset is +120 min).
int at(int d, int h, [int m = 0, int month = 11]) =>
    DateTime.utc(2026, month, d, h, m).millisecondsSinceEpoch;

class _Seeded extends TxnListFilterNotifier {
  _Seeded(this._f);
  final TxnListFilter _f;
  @override
  TxnListFilter build() => _f;
}

void main() {
  late EncryptedDb edb;
  late AppDatabase db;
  late DriftTransactionRepository repo;
  late ChartRepository charts;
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
    for (final c in ['sys:cash', 'dining']) {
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
    repo = DriftTransactionRepository(TransactionsDao(db));
    charts = ChartRepository(db);

    Future<void> add(
      String id,
      int amount, {
      int? when,
      String account = 'a1',
      String direction = 'expense',
      String status = 'posted',
      String currency = 'EGP',
      bool internal = false,
      String? category = 'dining',
      String? norm = 'cafe',
    }) => db
        .into(db.transactions)
        .insert(
          txn(
            id,
            accountId: account,
            amountMinor: amount,
            currency: currency,
            occurredAt: when ?? at(3, 10),
          ).copyWith(
            direction: Value(direction),
            status: Value(status),
            isInternal: Value(internal ? 1 : 0),
            categoryId: Value(category),
            merchantNorm: Value(norm),
            merchantRaw: Value(norm),
          ),
        );

    await add('w', 5000, category: 'sys:cash', norm: null, when: at(2, 9));
    await add('ok1', 4000);
    await add('ok2', 1500);
    await add('pend', 700, status: 'pending');
    await add('fee', 250, direction: 'fee');
    await add('xfer', 900, direction: 'transfer_out'); // external transfer
    // cash-covered payment (withdrawal above covers it)
    await add('cashpay', 3000, account: 'cash');
    // 23:30 local on the last day (UTC 21:30, offset +120)
    await add('late', 600, when: at(30, 21, 30));
    // 23:30 UTC on the 30th = 01:30 local on Dec 1: outside the period
    await add('next', 800, when: at(30, 23, 30));
    // not counted by the chart
    await add('hidden', 1111, account: 'hid');
    await add('internal', 2222, direction: 'transfer_out', internal: true);
    await add('declined', 3333, status: 'declined');
    await add('usd', 4444, currency: 'USD');
    await add('inc', 9999, direction: 'income');
    await add('oct', 1234, when: at(31, 10, 0, 10));
  });
  tearDown(() => edb.close());

  Future<List<TransactionRecord>> drill(
    TxnListFilter filter, {
    Set<String> cards = const {},
  }) => repo.query(
    filter: txnToRepoFilter(
      filter,
      cardIds: cards,
      // The UTC range the ordinary path would use (offset +120).
      range: txnPeriodRange(
        filter,
        schedule: PaydaySchedule([PaydayEra(null, 1)]),
        today: CivilDate(2026, 11, 15),
        offsetMin: 120,
      ),
    ),
    page: const PageRequest(limit: 500),
  );

  // The cash-covered payment is listed gross; the chart nets its cover.
  const cashCovered = 3000;

  int sum(List<TransactionRecord> rows) =>
      rows.fold(0, (a, r) => a + r.amount.minor);

  test('category drill == chart count and sum (net of cash cover)', () async {
    final rows = await drill(
      drillFilter(code: 'EGP', period: p, categoryIds: {'dining'}),
    );
    final scoped = await charts.scopedSpend(p, f, categoryId: 'dining');
    final slice =
        (await charts.categoryDonut(p, f) as ChartReady<CategoryDonut>)
            .data
            .slices
            .firstWhere((s) => s.categoryId == 'dining');
    expect(rows.map((r) => r.id).toSet(), {
      'ok1',
      'ok2',
      'pend',
      'fee',
      'xfer',
      'cashpay',
      'late',
    });
    expect(rows.length, scoped.count);
    expect(rows.length, slice.count);
    // No cover subtraction in this fixture's sum: the cash payment is fully
    // covered and counted gross inside its own category.
    expect(sum(rows), scoped.amount.minor);
    expect(sum(rows), slice.amount.minor);
  });

  test('merchant drill == chart count and sum', () async {
    final rows = await drill(
      drillFilter(code: 'EGP', period: p, merchantNorm: 'cafe'),
    );
    final scoped = await charts.scopedSpend(p, f, merchantNorm: 'cafe');
    expect(rows.length, scoped.count);
    // The chart nets the 3000 the withdrawn cash already counted.
    expect(sum(rows) - cashCovered, scoped.amount.minor);
    expect(rows.map((r) => r.id), isNot(contains('hidden')));
    expect(rows.map((r) => r.id), isNot(contains('usd')));
  });

  test(
    'period-bar drill (whole period) == chart total count and sum',
    () async {
      final rows = await drill(drillFilter(code: 'EGP', period: p));
      final scoped = await charts.scopedSpend(p, f);
      expect(rows.length, scoped.count);
      expect(sum(rows) - cashCovered, scoped.amount.minor);
      final ids = rows.map((r) => r.id).toSet();
      expect(ids, containsAll(['xfer', 'fee', 'pend', 'late']));
      for (final x in [
        'hidden',
        'internal',
        'declined',
        'usd',
        'inc',
        'next',
        'oct',
      ]) {
        expect(ids, isNot(contains(x)));
      }
    },
  );

  test(
    'the last local day alone: 23:30 local is in, 01:30 next day is out',
    () async {
      final day = ChartPeriod(CivilDate(2026, 11, 30), CivilDate(2026, 11, 30));
      final rows = await drill(drillFilter(code: 'EGP', period: day));
      final scoped = await charts.scopedSpend(day, f);
      expect(rows.map((r) => r.id), ['late']);
      expect(rows.length, scoped.count);
    },
  );

  test('clearing the chips keeps the chart scope', () {
    final c = ProviderContainer(
      overrides: [
        txnListFilterProvider.overrideWith(
          () => _Seeded(drillFilter(code: 'EGP', period: p)),
        ),
      ],
    );
    addTearDown(c.dispose);
    final n = c.read(txnListFilterProvider.notifier);
    expect(c.read(txnListFilterProvider).chartScope, isTrue);
    n.clearAll();
    expect(c.read(txnListFilterProvider).chartScope, isTrue);
    expect(c.read(txnListFilterProvider).period, TxnPeriod.all);
    expect(
      c.read(txnListFilterProvider).copyWith(clearCurrency: true).chartScope,
      isTrue,
    );
  });

  test('the ordinary default filter never sets the chart scope', () {
    expect(const TxnListFilter().chartScope, isFalse);
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(txnListFilterProvider).chartScope, isFalse);
    c.read(txnListFilterProvider.notifier).clearAll();
    expect(c.read(txnListFilterProvider).chartScope, isFalse);
  });

  test('the ordinary list (no chartScope) is unchanged', () async {
    final custom = TxnListFilter(
      period: TxnPeriod.custom,
      customFrom: p.from,
      customTo: p.to,
      type: TxnTypeFilter.expense,
      currency: egp,
    );
    expect(custom.chartScope, isFalse);
    final rows = await drill(custom);
    // expense + fee of EGP in the UTC range: includes hidden, declined,
    // pending and the 23:30 UTC row, excludes the external transfer_out.
    expect(
      rows.map((r) => r.id).toSet(),
      {
        'w',
        'ok1',
        'ok2',
        'pend',
        'fee',
        'cashpay',
        'late',
        'next',
        'hidden',
        'declined',
      }..remove('next'),
    );
    expect(rows.map((r) => r.id), contains('hidden'));
    expect(rows.map((r) => r.id), contains('declined'));
    expect(rows.map((r) => r.id), isNot(contains('xfer')));
  });
}
