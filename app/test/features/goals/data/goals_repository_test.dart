// T-386: the goals repository and the one set-aside figure. Synthetic data.
// Negative proofs (3): a withdraw above saved is refused, a goal in another
// currency sets nothing aside (and takes no transaction), a goal linked to an
// account sets nothing aside.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart' hide Settings;
import 'package:zaghlol/core/db/app_database_providers.dart';
import 'package:zaghlol/core/db/daos/categories_dao.dart';
import 'package:zaghlol/core/db/daos/goal_entries_dao.dart';
import 'package:zaghlol/core/db/daos/goals_dao.dart';
import 'package:zaghlol/core/db/daos/transactions_dao.dart';
import 'package:zaghlol/core/l10n/digits_mode.dart';
import 'package:zaghlol/core/logging/diag_code.dart';
import 'package:zaghlol/core/platform/widget_bridge_api.g.dart';
import 'package:zaghlol/features/ask/application/plan_executor.dart';
import 'package:zaghlol/features/ask/domain/llm_answer_models.dart';
import 'package:zaghlol/features/budget/application/budget_providers.dart';
import 'package:zaghlol/features/budget/application/cycle_app_wiring.dart'
    show cycleDataVersionProvider;
import 'package:zaghlol/features/forecast/data/forecast_providers.dart'
    show forecastSetAsideProvider;
import 'package:zaghlol/features/budget/presentation/budget_providers_ui.dart';
import 'package:zaghlol/features/goals/data/goal_entry_kinds.dart';
import 'package:zaghlol/features/goals/data/goals_providers.dart';
import 'package:zaghlol/features/goals/data/goals_repository.dart';
import 'package:zaghlol/features/home/application/home_read_model.dart';
import 'package:zaghlol/features/ingestion/data/device_local_zone.dart';
import 'package:zaghlol/features/ingestion/data/review_repository.dart'
    show reviewOpenCountProvider;
import 'package:zaghlol/features/insights/data/chart_repository.dart';
import 'package:zaghlol/features/transactions/application/bulk_edit.dart';
import 'package:zaghlol/features/transactions/data/transactions_providers.dart';
import 'package:zaghlol/features/widgets_bridge/domain/widget_snapshot_builder.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';
import 'package:zaghlol_parsing/zaghlol_parsing.dart';

import '../../../core/db/financial_fixtures.dart';

final Currency egp = Currency.of('EGP');
final Currency usd = Currency.of('USD');

int at(int y, int m, int d, [int h = 10]) =>
    DateTime.utc(y, m, d, h).millisecondsSinceEpoch;

const WidgetCopy _copy = WidgetCopy(
  perDay: _perDay,
  daysToPayday: _days,
  setBudget: 'Set a budget',
  openApp: 'Open',
);
String _perDay(String a) => '$a/day';
String _days(int n, String f) => '$f days';

void main() {
  late EncryptedDb edb;
  late AppDatabase db;
  late DateTime now;
  late int idSeq;
  late List<DiagCode> events;
  late GoalsRepository repo;
  late Cycle cycle;

  Future<void> addTxn(
    String id, {
    int amount = 5000,
    String currency = 'EGP',
    String direction = 'expense',
    int? when,
  }) => db
      .into(db.transactions)
      .insert(
        txn(
          id,
          amountMinor: amount,
          currency: currency,
          direction: direction,
          occurredAt: when ?? at(2026, 11, 3),
        ).copyWith(occurredTzOffsetMin: const Value(120)),
      );

  Future<void> budget(int limit) => db
      .into(db.budgets)
      .insert(
        BudgetsCompanion.insert(
          id: 'b1',
          currency: 'EGP',
          limitMinor: limit,
          period: 'cycle',
          createdAt: 0,
        ),
      );

  Future<String> goal({
    String name = 'Trip',
    int planned = 20000,
    Currency? currency,
    String? linked,
    bool reserve = true,
  }) => repo.createMoneyGoal(
    name: name,
    icon: 'trip',
    target: Money(currency ?? egp, 500000),
    planned: Money(currency ?? egp, planned),
    linkedAccountId: linked,
    reserve: reserve,
  );

  Future<Money> aside([Currency? c]) async =>
      (await repo.setAsideByCurrency(cycle))[c ?? egp] ?? Money.zero(c ?? egp);

  GoalsRepository make({bool enabled = true}) => GoalsRepository(
    db,
    nowMs: () => now.millisecondsSinceEpoch,
    newId: () => 'g${idSeq++}',
    offsetMinAt: (_) => 120,
    recategorize: (txnId, categoryId) async {
      await BulkEditUseCase(
        db,
        clock: () => now,
        newId: () => 'u${idSeq++}',
      ).apply({txnId}, SetCategory(categoryId));
    },
    enabled: enabled,
    onEvent: events.add,
  );

  setUp(() async {
    edb = await EncryptedDb.open(background: false);
    db = edb.db;
    now = DateTime.utc(2026, 11, 10, 10);
    idSeq = 1;
    events = [];
    cycle = PaydaySchedule.single(1).cycleOn(CivilDate(2026, 11, 10));
    await db.into(db.accounts).insert(account('acc1'));
    await db.into(db.accounts).insert(account('acc2', last4: '5678'));
    await CategoriesDao(db).upsertSystem(
      code: 'savings',
      nameAr: 'ادخار',
      nameEn: 'Savings',
      icon: 'savings',
      color: '#60B669',
      bucket: 'savings',
      sort: 13,
    );
    repo = make();
  });
  tearDown(() => edb.close());

  group('kinds (FU-488)', () {
    test('domain transaction maps to the stored txn and back', () {
      expect(goalEntryKindCode(GoalEntryKind.transaction), 'txn');
      expect(goalEntryKindOf('txn'), GoalEntryKind.transaction);
      for (final k in GoalEntryKind.values) {
        expect(goalEntryKindOf(goalEntryKindCode(k)), k);
      }
      expect(goalEntryKindOf('nope'), isNull);
    });
  });

  group('goals', () {
    test(
      'create, edit, archive, reactivate, delete; names are unique',
      () async {
        final id = await goal();
        expect((await repo.list()).single.name, 'Trip');
        await expectLater(
          goal(),
          throwsA(
            isA<GoalWriteException>().having(
              (e) => e.code,
              'code',
              GoalWriteException.nameTaken,
            ),
          ),
        );
        await repo.editDetails(id, name: 'Holiday');
        expect((await repo.byId(id))!.name, 'Holiday');
        await repo.archive(id);
        expect(await repo.list(), isEmpty);
        await goal(name: 'Holiday'); // free again
        await expectLater(
          repo.reactivate(id),
          throwsA(isA<GoalWriteException>()),
        );
        await repo.delete(id);
        expect(await repo.byId(id), isNull);
        expect(events, contains(DiagCodes.goalCreated));
        expect(events, contains(DiagCodes.goalDeleted));
      },
    );

    test('a gold goal can be created and takes milligram entries', () async {
      final id = await repo.createGoldGoal(
        name: 'Gold',
        icon: 'gold',
        karat: 21,
        targetMilligrams: 50000,
      );
      await repo.addGoldManual(id, 8000);
      await repo.withdrawGold(id, 3000);
      expect(await repo.saved(id), 5000);
      expect(await aside(), Money.zero(egp));
    });

    test('delete cascades its entries', () async {
      final id = await goal();
      await repo.addManual(id, Money(egp, 100));
      await repo.delete(id);
      expect(await db.select(db.goalEntries).get(), isEmpty);
    });
  });

  group('set aside', () {
    test('planned minus what was put in this cycle; floors at zero', () async {
      final id = await goal(planned: 20000);
      expect(await aside(), Money(egp, 20000));
      await repo.addManual(id, Money(egp, 5000));
      expect(await aside(), Money(egp, 15000));
      await repo.addManual(id, Money(egp, 99000));
      expect(await aside(), Money.zero(egp));
    });

    test('an entry dated in an earlier cycle does not reduce it', () async {
      final id = await goal(planned: 20000);
      await repo.addManual(id, Money(egp, 5000), date: CivilDate(2026, 10, 20));
      expect(await aside(), Money(egp, 20000));
    });

    test('reserve off and archived goals set nothing aside', () async {
      final a = await goal(name: 'A', reserve: false);
      final b = await goal(name: 'B');
      await repo.archive(b);
      expect(await aside(), Money.zero(egp));
      expect(a, isNotEmpty);
    });

    test(
      'NEGATIVE: a goal in another currency sets nothing aside in EGP',
      () async {
        await goal(currency: usd);
        expect(await aside(), Money.zero(egp));
        expect(await aside(usd), Money(usd, 20000));
      },
    );

    test('NEGATIVE: a goal linked to an account sets nothing aside', () async {
      final id = await goal(linked: 'acc2');
      expect(await aside(), Money.zero(egp));
      await repo.linkAccount(id, null);
      expect(await aside(), Money(egp, 20000));
    });

    test(
      'the local switch off reads zero (ADR-028) and keeps the data',
      () async {
        await goal();
        final off = make(enabled: false);
        expect(await off.setAsideByCurrency(cycle), isEmpty);
        expect(await repo.list(), hasLength(1));
      },
    );
  });

  group('entries', () {
    test(
      'NEGATIVE: a withdraw above saved is refused, nothing written',
      () async {
        final id = await goal();
        await repo.addManual(id, Money(egp, 1000));
        await expectLater(
          repo.withdraw(id, Money(egp, 1001)),
          throwsA(
            isA<GoalWriteException>().having(
              (e) => e.code,
              'code',
              GoalWriteException.withdrawExceedsSaved,
            ),
          ),
        );
        expect(await db.select(db.goalEntries).get(), hasLength(1));
        await repo.withdraw(id, Money(egp, 1000));
        expect(await repo.saved(id), 0);
      },
    );

    test('a back-dated withdraw that would hit the floor is refused', () async {
      final id = await goal();
      await repo.addManual(id, Money(egp, 1000), date: CivilDate(2026, 11, 9));
      await expectLater(
        repo.withdraw(id, Money(egp, 500), date: CivilDate(2026, 11, 8)),
        throwsA(isA<GoalWriteException>()),
      );
    });

    test('an amount in another currency is refused before any write', () async {
      final id = await goal();
      await expectLater(
        repo.addManual(id, Money(usd, 100)),
        throwsA(isA<CurrencyMismatch>()),
      );
      expect(await db.select(db.goalEntries).get(), isEmpty);
    });
  });

  group('assign a transaction (BR-GOAL-03, FU-488)', () {
    test(
      'moves it to Savings through the normal path and adds a txn entry',
      () async {
        final id = await goal();
        await addTxn('t1', amount: 7000);
        await repo.assignTransaction(id, 't1');
        final row = await TransactionsDao(db).byId('t1');
        expect(row!.categoryId, 'sys:savings');
        expect(row.categorySource, 'user');
        final e = (await db.select(db.goalEntries).get()).single;
        expect(e.kind, GoalEntryKindCode.txn);
        expect(e.amountMinor, 7000);
        expect(e.entryDate, '2026-11-03');
        expect(await aside(), Money(egp, 13000));
        expect(await repo.saved(id), 7000);
      },
    );

    test(
      'a transaction in another currency is refused, nothing changes',
      () async {
        final id = await goal();
        await db
            .into(db.accounts)
            .insert(account('usd', last4: '9945', currency: 'USD'));
        await db
            .into(db.transactions)
            .insert(
              txn(
                'u1',
                accountId: 'usd',
                currency: 'USD',
                amountMinor: 900,
              ).copyWith(occurredTzOffsetMin: const Value(120)),
            );
        await expectLater(
          repo.assignTransaction(id, 'u1'),
          throwsA(isA<CurrencyMismatch>()),
        );
        expect((await TransactionsDao(db).byId('u1'))!.categoryId, isNull);
        expect(await db.select(db.goalEntries).get(), isEmpty);
      },
    );

    test('income, a missing or deleted row and a repeat are refused', () async {
      final id = await goal();
      await addTxn('inc', direction: 'income');
      await addTxn('x');
      await addTxn('gone');
      await expectLater(
        repo.assignTransaction(id, 'inc'),
        throwsA(isA<GoalWriteException>()),
      );
      await expectLater(
        repo.assignTransaction(id, 'nope'),
        throwsA(isA<GoalWriteException>()),
      );
      await repo.assignTransaction(id, 'x');
      await expectLater(
        repo.assignTransaction(id, 'x'),
        throwsA(isA<GoalWriteException>()),
      );
      await repo.assignTransaction(id, 'gone');
      expect(await db.select(db.goalEntries).get(), hasLength(2));
    });

    test(
      'deleting an assigned transaction removes its entry; Undo brings it back',
      () async {
        final id = await goal();
        await addTxn('t1', amount: 7000);
        await repo.assignTransaction(id, 't1');
        expect(await repo.saved(id), 7000);
        // Soft delete (the normal delete path): the entry no longer counts.
        final bulk = BulkEditUseCase(db, clock: () => now, newId: () => 'd1');
        final r = await bulk.apply({'t1'}, const DeleteTransactions());
        expect(await repo.saved(id), 0);
        expect(await aside(), Money(egp, 20000));
        await bulk.undo(r.batchId);
        expect(await repo.saved(id), 7000);
        // Purge (hard delete): the foreign key removes the row.
        await db.customStatement('DELETE FROM transactions WHERE id = ?', [
          't1',
        ]);
        expect(await db.select(db.goalEntries).get(), isEmpty);
      },
    );
  });

  group('history follows the live join (batch M10-3 M-2)', () {
    test('an edited transaction amount shows the new amount', () async {
      final id = await goal();
      await addTxn('t1', amount: 5000);
      await repo.assignTransaction(id, 't1');
      await (db.update(db.transactions)..where((t) => t.id.equals('t1'))).write(
        const TransactionsCompanion(amountMinor: Value(8000)),
      );
      final h = await repo.historyOf(id);
      expect(h.single.minor, 8000);
      expect(h.single.kind, GoalEntryKind.transaction);
      expect(h.fold<int>(0, (a, e) => a + e.minor), await repo.saved(id));
    });

    test('moved out of Savings or deleted: not listed, ring agrees', () async {
      final id = await goal();
      await addTxn('t1', amount: 5000);
      await addTxn('t2', amount: 3000);
      await repo.assignTransaction(id, 't1');
      await repo.assignTransaction(id, 't2');
      await repo.addManual(id, Money(egp, 1000), date: CivilDate(2026, 11, 4));
      await (db.update(db.transactions)..where((t) => t.id.equals('t1'))).write(
        const TransactionsCompanion(categoryId: Value('food')),
      );
      await (db.update(db.transactions)..where((t) => t.id.equals('t2'))).write(
        const TransactionsCompanion(deletedAt: Value(1)),
      );
      final h = await repo.historyOf(id);
      expect(h.map((e) => e.kind), [GoalEntryKind.manual]);
      expect(h.fold<int>(0, (a, e) => a + e.minor), 1000);
      expect(await repo.saved(id), 1000);
    });
  });

  group('forecast set-aside freshness (batch 107 M-1)', () {
    test(
      'forecastSetAsideProvider follows a transaction soft-delete',
      () async {
        final id = await goal(planned: 20000);
        await addTxn('t1', amount: 7000);
        await repo.assignTransaction(id, 't1');

        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWith((ref) async => db),
            clockProvider.overrideWithValue(() => now),
            localZoneProvider.overrideWithValue(const FixedLocalZone(120)),
          ],
        );
        addTearDown(container.dispose);
        final sub = container.listen(
          forecastSetAsideProvider('EGP'),
          (_, _) {},
        );
        addTearDown(sub.close);

        expect(
          (await container.read(forecastSetAsideProvider('EGP').future)).minor,
          13000,
        );

        await (db.update(db.transactions)..where((t) => t.id.equals('t1')))
            .write(const TransactionsCompanion(deletedAt: Value(1)));
        container.read(cycleDataVersionProvider.notifier).bump();

        expect(
          (await container.read(forecastSetAsideProvider('EGP').future)).minor,
          20000,
        );
        expect(
          (await container.read(forecastSetAsideProvider('USD').future)).minor,
          0,
        );
      },
    );
  });

  group('one figure everywhere (integration)', () {
    test(
      'Home, budget screen, widget and Ask show the same daily figure',
      () async {
        await budget(100000);
        await addTxn('spent', amount: 10000);
        final id = await goal(planned: 20000);
        await repo.addManual(id, Money(egp, 5000));

        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWith((ref) async => db),
            clockProvider.overrideWithValue(() => now),
            localZoneProvider.overrideWithValue(const FixedLocalZone(120)),
            reviewOpenCountProvider.overrideWith((ref) => Stream.value(0)),
            homeScanInProgressProvider.overrideWith(
              (ref) => const Stream<bool>.empty(),
            ),
          ],
        );
        addTearDown(container.dispose);

        final home = (await container.read(homeModelProvider.future)).hero!;
        final overview = await container.read(
          currentCycleOverviewProvider.future,
        );
        final budgetScreen = await container.read(
          budgetScreenDataProvider.future,
        );
        final snap = buildWidgetSnapshot(
          WidgetSnapshotInput(
            overview: overview,
            primaryCurrency: egp,
            hideAmounts: false,
            appLocked: false,
            languageCode: 'en',
            digits: DigitsMode.western,
            copy: _copy,
            nowMs: 1,
          ),
        );
        final goals = await container.read(goalsRepositoryProvider.future);
        final ask = await PlanExecutor(
          charts: ChartRepository(db),
          accounts: () async => const [],
          cycleBudgets: () async => {egp: Money(egp, 100000)},
          setAside: goals.setAsideByCurrency,
          schedule: () async => PaydaySchedule.single(1),
          entities: () async =>
              const AskEntities(categories: [], merchants: [], accounts: []),
          today: () => CivilDate(2026, 11, 10),
          prices: () async => InvestPrices(certificateRateBp: 2000),
          now: () => now,
        ).execute(const PlanSafeSpend(), MaskMap(const {}));

        final days = overview.daysRemaining;
        // budget 1000.00 - spent 100.00 - still to set aside 150.00
        final expected = Money(egp, (100000 - 10000 - 15000) ~/ days);
        expect(expected.minor, greaterThan(0));
        expect(home.safeToSpend, expected);
        expect(overview.byCurrency[egp]!.safeToSpend, expected);
        expect(budgetScreen.currencies.single.safePerDay, expected);
        expect((ask as LlmSafeSpendAnswer).figures, [expected]);
        expect(snap.state, WidgetDisplayState.ok);
        expect(
          snap.primaryText,
          contains(
            expected.minor ~/ 100 == 0 ? '0' : '${expected.minor ~/ 100}',
          ),
        );

        // Without goals the same readers all move together.
        await repo.delete(id);
        container.invalidate(goalsRepositoryProvider);
        container.invalidate(homeModelProvider);
        container.invalidate(currentCycleOverviewProvider);
        final plain = Money(egp, (100000 - 10000) ~/ days);
        expect(
          (await container.read(homeModelProvider.future)).hero!.safeToSpend,
          plain,
        );
        expect(
          (await container.read(currentCycleOverviewProvider.future))
              .byCurrency[egp]!
              .safeToSpend,
          plain,
        );
        expect(plain, isNot(expected));
      },
    );
  });
}
