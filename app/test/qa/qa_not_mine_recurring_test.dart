// QA round 3 (2026-12-03): T-373 (D-100 2) says a "not mine" (hidden)
// account's data is excluded from "every total, budget, chart, insight ...
// and Ask answer". These checks cover the recurring-item charts (subscriptions
// x12, installment timeline), which the Ask answers PL-BILLS-DUE and
// PL-SUGGEST (S2) also read. Synthetic data only.
//
// BUG-026 (fixed in the QA batch of 3 Dec): subscriptions and installments on
// a hidden account still counted.

import 'package:drift/drift.dart' show Value, Variable;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart' hide Settings;
import 'package:zaghlol/core/db/daos/recurring_dao.dart';
import 'package:zaghlol/features/insights/data/chart_repository.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol/features/wealth/data/net_worth_repository.dart';
import 'package:zaghlol/features/wealth/data/prices_repository.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../core/db/financial_fixtures.dart';

final egp = Currency.of('EGP');

void main() {
  late EncryptedDb edb;
  late AppDatabase db;
  late ChartRepository charts;
  final filter = ChartFilter(currency: egp);

  Future<void> setHidden(String id, bool hidden) => db
      .customUpdate(
        'UPDATE accounts SET is_hidden = ?1 WHERE id = ?2',
        variables: [Variable.withInt(hidden ? 1 : 0), Variable.withString(id)],
        updates: {db.accounts},
      )
      .then((_) {});

  Future<void> item(String id, String kind, String accountId, int minor) =>
      RecurringDao(db).insertItem(
        RecurringItemsCompanion.insert(
          id: id,
          kind: kind,
          status: 'active',
          name: 'synthetic $id',
          accountId: Value(accountId),
          amountMinor: minor,
          currency: 'EGP',
          cadence: 'monthly',
          nextDueDate: const Value('2026-12-10'),
          totalCount: Value(kind == 'installment' ? 6 : null),
          createdAt: 1,
        ),
      );

  setUp(() async {
    edb = await EncryptedDb.open(background: false);
    db = edb.db;
    await db.into(db.accounts).insert(account('mine'));
    await db.into(db.accounts).insert(account('other', last4: '5678'));
    charts = ChartRepository(db);
    await item('s-mine', 'subscription', 'mine', 10000);
    await item('s-other', 'subscription', 'other', 50000);
    await item('i-mine', 'installment', 'mine', 20000);
    await item('i-other', 'installment', 'other', 70000);
  });
  tearDown(() => edb.close());

  test('subscriptions x12 leaves out a hidden account', () async {
    await setHidden('other', true);
    charts.invalidate();
    final r = await charts.subscriptionsAnnual(filter);
    expect(r, isA<ChartReady<SubscriptionsAnnual>>());
    final data = (r as ChartReady<SubscriptionsAnnual>).data;
    expect(data.items.map((i) => i.itemId), ['s-mine']);
    expect(data.annualTotal.minor, 12 * 10000);
  });

  test(
    'installment timeline (and PL-BILLS-DUE) leaves out a hidden account',
    () async {
      await setHidden('other', true);
      charts.invalidate();
      final r = await charts.installmentTimeline(
        CivilDate(2026, 12, 1),
        filter,
        months: 1,
      );
      expect(r, isA<ChartReady<List<InstallmentMonth>>>());
      final dues = (r as ChartReady<List<InstallmentMonth>>).data
          .expand((m) => m.dues)
          .map((d) => d.itemId);
      expect(dues, ['i-mine']);
    },
  );

  test('control: both count while the account is visible', () async {
    charts.invalidate();
    final r = await charts.subscriptionsAnnual(filter);
    final data = (r as ChartReady<SubscriptionsAnnual>).data;
    expect(data.annualTotal.minor, 12 * (10000 + 50000));
  });

  test('net worth leaves out installments of a hidden BNPL account', () async {
    await db
        .into(db.accounts)
        .insert(account('bnpl-other', kind: 'bnpl', last4: '9999'));
    await item('i-bnpl', 'installment', 'bnpl-other', 30000);
    final now = DateTime.utc(2026, 12, 3, 10);
    final repo = NetWorthRepository(
      db: db,
      prices: PricesRepository(db: db, clock: () => now),
      clock: () => now,
      newId: () => 'A',
    );
    Future<Set<String?>> installmentRefs() async {
      final b = await repo.breakdown(goldCurrency: egp, includeAssets: true);
      return {
        for (final l in b.lines)
          if (l.source == BalanceSource.installments) l.refId,
      };
    }

    expect(await installmentRefs(), contains('i-bnpl'), reason: 'control');
    await setHidden('bnpl-other', true);
    await setHidden('other', true);
    expect(await installmentRefs(), isNot(contains('i-bnpl')));
    expect(await installmentRefs(), isNot(contains('i-other')));
  });
}
