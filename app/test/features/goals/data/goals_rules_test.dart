// T-404: goals data rules. Synthetic data.
// Negative proofs (3): a second goal cannot take an assigned transaction;
// editing the transaction amount changes saved and the set-aside; a failed
// entry insert leaves the transaction's category unchanged.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart' hide Settings;
import 'package:zaghlol/core/db/daos/accounts_dao.dart';
import 'package:zaghlol/core/db/daos/categories_dao.dart';
import 'package:zaghlol/core/db/daos/goals_dao.dart';
import 'package:zaghlol/core/db/daos/transactions_dao.dart';
import 'package:zaghlol/features/goals/data/goals_repository.dart';
import 'package:zaghlol/features/transactions/application/bulk_edit.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/financial_fixtures.dart';

final Currency egp = Currency.of('EGP');

int at(int y, int m, int d, [int h = 10]) =>
    DateTime.utc(y, m, d, h).millisecondsSinceEpoch;

Matcher goalError(String code) =>
    throwsA(isA<GoalWriteException>().having((e) => e.code, 'code', code));

void main() {
  late EncryptedDb edb;
  late AppDatabase db;
  late DateTime now;
  late int idSeq;
  late String Function() newId;
  late GoalsRepository repo;
  late Cycle cycle;

  Future<void> addTxn(String id, {int amount = 5000, int? when}) => db
      .into(db.transactions)
      .insert(
        txn(
          id,
          amountMinor: amount,
          occurredAt: when ?? at(2026, 11, 3),
        ).copyWith(occurredTzOffsetMin: const Value(120)),
      );

  Future<String> goal({
    String name = 'Trip',
    int planned = 20000,
    String? linked,
    Currency? currency,
  }) => repo.createMoneyGoal(
    name: name,
    icon: 'trip',
    target: Money(currency ?? egp, 500000),
    planned: Money(currency ?? egp, planned),
    linkedAccountId: linked,
  );

  Future<Money> aside() async =>
      (await repo.setAsideByCurrency(cycle))[egp] ?? Money.zero(egp);

  setUp(() async {
    edb = await EncryptedDb.open(background: false);
    db = edb.db;
    now = DateTime.utc(2026, 11, 10, 10);
    idSeq = 1;
    newId = () => 'g${idSeq++}';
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
    repo = GoalsRepository(
      db,
      nowMs: () => now.millisecondsSinceEpoch,
      newId: () => newId(),
      offsetMinAt: (_) => 120,
      recategorize: (txnId, categoryId) async {
        await BulkEditUseCase(
          db,
          clock: () => now,
          newId: () => 'u${idSeq++}',
        ).apply({txnId}, SetCategory(categoryId));
      },
    );
  });
  tearDown(() => edb.close());

  group('one goal per transaction (m-4)', () {
    test('a second goal cannot take an assigned transaction', () async {
      final a = await goal();
      final b = await goal(name: 'Car');
      await addTxn('t1');
      await repo.assignTransaction(a, 't1');
      await expectLater(
        repo.assignTransaction(b, 't1'),
        goalError(GoalWriteException.txnAlreadyAssigned),
      );
      expect(await repo.saved(b), 0);
      expect(await repo.saved(a), 5000);
    });

    test('the same goal twice is still not eligible', () async {
      final a = await goal();
      await addTxn('t1');
      await repo.assignTransaction(a, 't1');
      await expectLater(
        repo.assignTransaction(a, 't1'),
        goalError(GoalWriteException.txnNotEligible),
      );
    });
  });

  group('entries follow their transaction (m-3, m-1)', () {
    test('editing the amount changes saved and the set-aside', () async {
      final id = await goal();
      await addTxn('t1');
      await repo.assignTransaction(id, 't1');
      expect(await aside(), Money(egp, 15000));
      await (db.update(db.transactions)..where((t) => t.id.equals('t1'))).write(
        const TransactionsCompanion(amountMinor: Value(8000)),
      );
      expect(await repo.saved(id), 8000);
      expect(await aside(), Money(egp, 12000));
    });

    test('editing the date moves it out of the cycle', () async {
      final id = await goal();
      await addTxn('t1');
      await repo.assignTransaction(id, 't1');
      expect(await aside(), Money(egp, 15000));
      await (db.update(db.transactions)..where((t) => t.id.equals('t1'))).write(
        TransactionsCompanion(occurredAt: Value(at(2026, 10, 20))),
      );
      expect(await repo.saved(id), 5000); // still saved, not in this cycle
      expect(await aside(), Money(egp, 20000));
    });

    test('moved out of Savings it stops counting, back it counts', () async {
      final id = await goal();
      await addTxn('t1');
      await repo.assignTransaction(id, 't1');
      Future<void> move(String c) =>
          (db.update(db.transactions)..where((t) => t.id.equals('t1'))).write(
            TransactionsCompanion(categoryId: Value(c)),
          );
      await CategoriesDao(db).upsertSystem(
        code: 'other',
        nameAr: 'أخرى',
        nameEn: 'Other',
        icon: 'other',
        color: '#888888',
        bucket: 'wants',
        sort: 14,
      );
      await move('sys:other');
      expect(await repo.saved(id), 0);
      expect(await aside(), Money(egp, 20000));
      await move('sys:savings');
      expect(await repo.saved(id), 5000);
    });
  });

  group('atomic assign (m-5)', () {
    test('a failed entry insert leaves the category unchanged', () async {
      final a = await goal();
      await addTxn('t1');
      await addTxn('t2');
      await repo.assignTransaction(a, 't1');
      final before = (await TransactionsDao(db).byId('t2'))!.categoryId;
      // Reuse the first entry's id: the insert fails with a key conflict.
      final existing = (await db.select(db.goalEntries).get()).single.id;
      newId = () => existing;
      await expectLater(repo.assignTransaction(a, 't2'), throwsA(anything));
      expect((await TransactionsDao(db).byId('t2'))!.categoryId, before);
      expect(await db.select(db.goalEntries).get(), hasLength(1));
    });
  });

  group('linked account (m-2, FR-GOAL-03, D-98, D-101)', () {
    test('another currency is refused', () async {
      await db
          .into(db.accounts)
          .insert(account('usd', last4: '9945', currency: 'USD'));
      final id = await goal();
      await expectLater(
        repo.linkAccount(id, 'usd'),
        throwsA(isA<CurrencyMismatch>()),
      );
      await expectLater(
        goal(name: 'Car', linked: 'usd'),
        throwsA(isA<CurrencyMismatch>()),
      );
      expect((await repo.byId(id))!.linkedAccountId, isNull);
    });

    test('a hidden account is refused', () async {
      await (db.update(db.accounts)..where((a) => a.id.equals('acc2'))).write(
        const AccountsCompanion(isHidden: Value(1)),
      );
      final id = await goal();
      await expectLater(
        repo.linkAccount(id, 'acc2'),
        goalError(GoalWriteException.linkAccountHidden),
      );
    });

    test('an unknown account is refused', () async {
      final id = await goal();
      await expectLater(
        repo.linkAccount(id, 'nope'),
        goalError(GoalWriteException.linkAccountNotFound),
      );
    });

    test('an account linked to another goal is refused', () async {
      final a = await goal();
      final b = await goal(name: 'Car');
      await repo.linkAccount(a, 'acc1');
      await expectLater(
        repo.linkAccount(b, 'acc1'),
        goalError(GoalWriteException.linkAccountTaken),
      );
      await repo.linkAccount(a, 'acc1'); // the same goal again is fine
      await repo.archive(a);
      await repo.linkAccount(b, 'acc1'); // an archived goal lets go
    });

    test('saved is the balance; hidden shows not counted', () async {
      final id = await goal(linked: 'acc1');
      await AccountsDao(db).upsertBalance(
        accountId: 'acc1',
        currency: egp,
        asOf: now.millisecondsSinceEpoch,
        balance: Money(egp, 123400),
      );
      expect(await repo.savedState(id), (minor: 123400, counted: true));
      expect(await repo.saved(id), 123400);
      expect(await aside(), Money.zero(egp)); // linked sets nothing aside
      await (db.update(db.accounts)..where((a) => a.id.equals('acc1'))).write(
        const AccountsCompanion(isHidden: Value(1)),
      );
      expect(await repo.savedState(id), (minor: 0, counted: false));
    });

    test('a linked account without a balance saves 0, unlinking restores '
        'entries', () async {
      final id = await goal(linked: 'acc1');
      expect(await repo.savedState(id), (minor: 0, counted: true));
      await repo.linkAccount(id, null);
      await repo.addManual(id, Money(egp, 700));
      expect(await repo.saved(id), 700);
    });
  });
}
