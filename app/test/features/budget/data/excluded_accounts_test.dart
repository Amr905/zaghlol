// T-373 (D-100 2): a hidden ("not mine") account's rows are kept but never
// counted in cycle totals, budgets, charts, the cash pool or the salary
// check, and count again when the account is brought back. Synthetic data.

import 'package:drift/drift.dart' show Value, Variable;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart' hide Settings;
import 'package:zaghlol/core/db/daos/accounts_dao.dart';
import 'package:zaghlol/features/budget/data/cycle_cache_invalidator.dart';
import 'package:zaghlol/features/budget/data/cycle_repository.dart';
import 'package:zaghlol/features/budget/data/excluded_accounts_watcher.dart';
import 'package:zaghlol/features/budget/domain/budget_progress.dart';
import 'package:zaghlol/features/ingestion/data/device_local_zone.dart';
import 'package:zaghlol/features/insights/data/chart_repository.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol/features/transactions/application/transfer_pairing.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/financial_fixtures.dart';

final egp = Currency.of('EGP');

int at(int y, int m, int d, [int h = 10]) =>
    DateTime.utc(y, m, d, h).millisecondsSinceEpoch;

void main() {
  late EncryptedDb edb;
  late AppDatabase db;
  late CycleRepository cycles;
  final schedule = PaydaySchedule.single(25);
  final cycle = schedule.cycleOn(CivilDate(2026, 11, 10));
  final period = ChartPeriod.cycle(cycle);
  final filter = ChartFilter(currency: egp);

  Future<void> add(
    String id,
    String account, {
    int amount = 1000,
    String direction = 'expense',
    String? category,
  }) => db
      .into(db.transactions)
      .insert(
        txn(
          id,
          accountId: account,
          direction: direction,
          amountMinor: amount,
          occurredAt: at(2026, 11, 3),
        ).copyWith(
          occurredTzOffsetMin: const Value(120),
          categoryId: Value(category),
        ),
      );

  Future<void> setHidden(String id, bool hidden) => db
      .customUpdate(
        'UPDATE accounts SET is_hidden = ?1 WHERE id = ?2',
        variables: [Variable.withInt(hidden ? 1 : 0), Variable.withString(id)],
        updates: {db.accounts},
      )
      .then((_) {});

  setUp(() async {
    edb = await EncryptedDb.open(background: false);
    db = edb.db;
    await db.into(db.accounts).insert(account('mine'));
    await db.into(db.accounts).insert(account('other', last4: '5678'));
    await db
        .into(db.categories)
        .insert(
          CategoriesCompanion.insert(
            id: 'cf',
            nameAr: 'cf',
            nameEn: 'cf',
            icon: 'x',
            color: '#000000',
            bucket: 'needs',
            sort: 0,
            isCustom: const Value(1),
          ),
        );
    cycles = CycleRepository(
      db,
      nowUtcMs: () => at(2026, 11, 10),
      zone: const FixedLocalZone(120),
    );
  });
  tearDown(() => edb.close());

  test(
    'totals and a budget exclude a hidden account and count it again',
    () async {
      await add('a', 'mine', amount: 1000, category: 'cf');
      await add('b', 'other', amount: 4000, category: 'cf');
      await add('c', 'other', amount: 9000, direction: 'income');
      final spec = BudgetSpec(
        id: 'bud',
        categoryId: 'cf',
        limit: Money(egp, 10000),
        thresholds: const [50, 100],
      );

      var t = await cycles.totals(cycle);
      expect(t[egp]!.spend.minor, 5000);
      expect(t[egp]!.income.minor, 9000);
      expect(evaluateBudget(spec, t).spent.minor, 5000);

      await setHidden('other', true);
      t = await cycles.computeLive(cycle);
      expect(t[egp]!.spend.minor, 1000);
      expect(t[egp]!.income.minor, 0);
      expect(evaluateBudget(spec, t).spent.minor, 1000);
      expect(evaluateBudget(spec, t).percent, 10);

      // Undo: nothing was deleted, everything counts again.
      await setHidden('other', false);
      t = await cycles.computeLive(cycle);
      expect(t[egp]!.spend.minor, 5000);
      expect(t[egp]!.income.minor, 9000);
      expect(evaluateBudget(spec, t).spent.minor, 5000);
    },
  );

  test(
    'a chart query excludes a hidden account and includes it again',
    () async {
      final charts = ChartRepository(db);
      await add('a', 'mine', amount: 1000, category: 'cf');
      await add('b', 'other', amount: 4000, category: 'cf');

      Future<int> total() async {
        charts.invalidate();
        final r = await charts.categoryDonut(period, filter);
        return r is ChartReady<CategoryDonut> ? r.data.total.minor : 0;
      }

      expect(await total(), 5000);
      await setHidden('other', true);
      expect(await total(), 1000);
      await setHidden('other', false);
      expect(await total(), 5000);
    },
  );

  test('a transfer to a hidden account counts as an expense', () async {
    await add('out', 'mine', amount: 2500, direction: 'transfer_out');
    await add('in', 'other', amount: 2500, direction: 'transfer_in');
    final pairing = TransferPairingUseCase(
      db,
      loadSchedule: () async => schedule,
    );
    await pairing.link('out', 'in');

    // Both accounts are mine: internal, nothing counts.
    var t = await cycles.computeLive(cycle);
    expect(t[egp]?.spend.minor ?? 0, 0);
    expect(t[egp]?.income.minor ?? 0, 0);

    await setHidden('other', true);
    t = await cycles.computeLive(cycle);
    expect(t[egp]!.spend.minor, 2500, reason: 'money left to someone else');
    expect(t[egp]!.income.minor, 0, reason: 'the hidden leg is not counted');

    final charts = ChartRepository(db);
    final r = await charts.categoryDonut(period, filter);
    expect((r as ChartReady<CategoryDonut>).data.total.minor, 2500);

    await setHidden('other', false);
    t = await cycles.computeLive(cycle);
    expect(t[egp]?.spend.minor ?? 0, 0);
  });

  test('a transfer from a hidden account counts as income', () async {
    await add('out', 'other', amount: 700, direction: 'transfer_out');
    await add('in', 'mine', amount: 700, direction: 'transfer_in');
    await TransferPairingUseCase(
      db,
      loadSchedule: () async => schedule,
    ).link('out', 'in');
    await setHidden('other', true);
    final t = await cycles.computeLive(cycle);
    expect(t[egp]!.income.minor, 700);
    expect(t[egp]?.spend.minor ?? 0, 0);
  });

  test(
    'the watcher drops the cache only when the hidden set changes',
    () async {
      await add('a', 'mine', amount: 1000);
      await add('b', 'other', amount: 4000);
      // A closed cycle is served from the cache once written.
      final closed = schedule.cycleOn(CivilDate(2026, 11, 10));
      final later = CycleRepository(
        db,
        nowUtcMs: () => at(2027, 2, 1),
        zone: const FixedLocalZone(120),
      );
      expect((await later.totals(closed))[egp]!.spend.minor, 5000);

      var bumps = 0;
      final w = ExcludedAccountsWatcher(
        db,
        CycleCacheInvalidator(db),
        onChanged: () => bumps++,
      );
      await w.start();
      await AccountsDao(db)
          .updateById('mine', const AccountsCompanion(label: Value('Renamed')));
      await w.check();
      expect(bumps, 0, reason: 'a rename is not an exclusion change');
      expect((await later.totals(closed))[egp]!.spend.minor, 5000);

      await setHidden('other', true);
      await w.check();
      expect(bumps, 1);
      expect((await later.totals(closed))[egp]!.spend.minor, 1000);

      await setHidden('other', false);
      await w.check();
      expect(bumps, 2);
      expect((await later.totals(closed))[egp]!.spend.minor, 5000);
      await w.dispose();
    },
  );
}
