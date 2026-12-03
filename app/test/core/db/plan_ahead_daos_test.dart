// T-381 (PLAN-AHEAD): the goals, goal entries, fee notes, streak days and
// recaps DAOs, `TransactionsDao.setFeeType`, and the CHECKs of the v9 tables
// and column, against an encrypted database. Negative proofs of the task:
// a fee type outside the list, a gold goal with a currency, a second entry
// for the same (goal, txn) — each refused by the database itself (raw SQL),
// not only by the DAO. All data synthetic.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/daos/accounts_dao.dart';
import 'package:zaghlol/core/db/daos/fee_notes_dao.dart';
import 'package:zaghlol/core/db/daos/goal_entries_dao.dart';
import 'package:zaghlol/core/db/daos/goals_dao.dart';
import 'package:zaghlol/core/db/daos/recaps_dao.dart';
import 'package:zaghlol/core/db/daos/streak_days_dao.dart';
import 'package:zaghlol/core/db/daos/transactions_dao.dart';
import 'package:zaghlol/core/db/db_errors.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import 'financial_fixtures.dart';

final Currency egp = Currency.of('EGP');
final Currency usd = Currency.of('USD');
final Currency kwd = Currency.of('KWD');

void main() {
  late EncryptedDb edb;
  late GoalsDao goals;
  late GoalEntriesDao entries;
  late FeeNotesDao fees;
  late StreakDaysDao streak;
  late RecapsDao recaps;
  late TransactionsDao txns;

  setUp(() async {
    edb = await EncryptedDb.open(background: false);
    goals = GoalsDao(edb.db);
    entries = GoalEntriesDao(edb.db);
    fees = FeeNotesDao(edb.db);
    streak = StreakDaysDao(edb.db);
    recaps = RecapsDao(edb.db);
    txns = TransactionsDao(edb.db);
    await AccountsDao(edb.db).insert(account('acc1'));
    await txns.insert(txn('t1'));
    await txns.insert(txn('t2', amountMinor: 2500));
    await txns.insert(txn('f1', direction: 'fee', amountMinor: 1500));
  });

  tearDown(() => edb.close());

  Future<void> moneyGoal(String id, {String name = 'Trip'}) =>
      goals.insertMoneyGoal(
        id: id,
        name: name,
        icon: 'plane',
        target: Money(egp, 2000000),
        planned: Money(egp, 100000),
        at: t0,
      );

  group('negative proofs (database CHECK / UNIQUE)', () {
    test('a fee_type outside the list is refused on transactions and '
        'fee_notes', () async {
      for (final bad in ['bank', 'FX', 'fx ', '']) {
        expect(
          await failureOf(
            edb.db,
            "UPDATE transactions SET fee_type = ? WHERE id = 'f1'",
            [bad],
          ),
          DbWriteException.constraintCheck,
          reason: bad,
        );
        expect(
          await failureOf(
            edb.db,
            'INSERT INTO fee_notes (txn_id, fee_minor, currency, fee_type) '
            "VALUES ('t1', 100, 'EGP', ?)",
            [bad],
          ),
          DbWriteException.constraintCheck,
          reason: bad,
        );
      }
      for (final ok in FeeTypeCode.values) {
        expect(
          await failureOf(
            edb.db,
            "UPDATE transactions SET fee_type = ? WHERE id = 'f1'",
            [ok],
          ),
          isNull,
          reason: ok,
        );
      }
    });

    test('a gold goal with a currency (or without a karat) and a money goal '
        'without a currency (or with a karat) are refused', () async {
      const cols =
          'INSERT INTO goals (id, name, icon, unit, currency, karat, status, '
          'created_at, updated_at) VALUES ';
      for (final values in [
        "('x1', 'G', 'gold', 'gold', 'EGP', 21, 'active', $t0, $t0)",
        "('x2', 'G', 'gold', 'gold', NULL, NULL, 'active', $t0, $t0)",
        "('x3', 'M', 'cash', 'money', NULL, NULL, 'active', $t0, $t0)",
        "('x4', 'M', 'cash', 'money', 'EGP', 21, 'active', $t0, $t0)",
        "('x5', 'G', 'gold', 'gold', NULL, 22, 'active', $t0, $t0)",
      ]) {
        expect(
          await failureOf(edb.db, '$cols$values'),
          DbWriteException.constraintCheck,
          reason: values,
        );
      }
      expect(
        await failureOf(
          edb.db,
          "$cols('ok', 'G', 'gold', 'gold', NULL, 24, 'active', $t0, $t0)",
        ),
        isNull,
      );
    });

    test('a second entry for the same (goal, txn) is refused; the same txn '
        'in another goal is allowed', () async {
      await moneyGoal('g1');
      await moneyGoal('g2', name: 'Car');
      const sql =
          'INSERT INTO goal_entries (id, goal_id, kind, amount_minor, txn_id, '
          "entry_date, created_at) VALUES (?, ?, 'txn', 100, 't1', "
          "'2026-11-01', $t0)";
      expect(await failureOf(edb.db, sql, ['e1', 'g1']), isNull);
      expect(
        await failureOf(edb.db, sql, ['e2', 'g1']),
        DbWriteException.constraintUnique,
      );
      expect(await failureOf(edb.db, sql, ['e3', 'g2']), isNull);
    });
  });

  group('GoalsDao', () {
    test('a money goal round-trips, lists by sort order, and names are '
        'checked among active goals only', () async {
      await moneyGoal('g1');
      await moneyGoal('g2', name: 'Car');
      final g = (await goals.byId('g1'))!;
      expect(g.unit, GoalUnit.money);
      expect(g.currency, 'EGP');
      expect(g.karat, isNull);
      expect(g.targetMinor, 2000000);
      expect(g.plannedMinor, 100000);
      expect(g.reserve, 1);
      expect(g.status, GoalStatus.active);
      await goals.reorder(['g2', 'g1'], at: t0 + 1);
      expect([for (final r in await goals.list()) r.id], ['g2', 'g1']);
      expect(await goals.activeNameTaken('Trip'), isTrue);
      expect(await goals.activeNameTaken('Trip', exceptId: 'g1'), isFalse);
      await goals.archive('g1', at: t0 + 2);
      expect(await goals.activeNameTaken('Trip'), isFalse);
      expect([for (final r in await goals.list()) r.id], ['g2']);
    });

    test('money in another currency is refused before any SQL', () async {
      await expectLater(
        goals.insertMoneyGoal(
          id: 'g1',
          name: 'Trip',
          icon: 'plane',
          target: Money(usd, 100),
          planned: Money(egp, 100),
          at: t0,
        ),
        throwsA(isA<CurrencyMismatch>()),
      );
      expect(await goals.list(), isEmpty);
      await moneyGoal('g1');
      await expectLater(
        goals.setMoneyAmounts('g1', planned: Money(usd, 1), at: t0),
        throwsA(isA<CurrencyMismatch>()),
      );
      expect((await goals.byId('g1'))!.plannedMinor, 100000);
    });

    test('a gold goal holds milligrams and a karat, never reserves money, '
        'and refuses money amounts', () async {
      await goals.insertGoldGoal(
        id: 'gg',
        name: 'Gold',
        icon: 'gold',
        karat: 21,
        targetMilligrams: 10000,
        plannedMilligrams: 500,
        at: t0,
      );
      final g = (await goals.byId('gg'))!;
      expect(
        (g.currency, g.karat, g.targetMinor, g.reserve),
        (null, 21, 10000, 0),
      );
      await expectLater(
        goals.setMoneyAmounts('gg', planned: Money(egp, 1), at: t0),
        throwsA(
          isA<GoalWriteException>().having(
            (e) => e.code,
            'code',
            GoalWriteException.unitMismatch,
          ),
        ),
      );
      expect(
        await goals.setGoldAmounts('gg', plannedMilligrams: 750, at: t0),
        1,
      );
      expect((await goals.byId('gg'))!.plannedMinor, 750);
    });

    test('reached is marked once and needs reached_at; reactivate clears '
        'it', () async {
      await moneyGoal('g1');
      expect(await goals.markReached('g1', at: t0 + 5), 1);
      expect(await goals.markReached('g1', at: t0 + 6), 0);
      expect((await goals.byId('g1'))!.reachedAt, t0 + 5);
      expect(
        await failureOf(
          edb.db,
          "UPDATE goals SET reached_at = NULL WHERE id = 'g1'",
        ),
        DbWriteException.constraintCheck,
      );
      await goals.reactivate('g1', at: t0 + 7);
      final g = (await goals.byId('g1'))!;
      expect((g.status, g.reachedAt), (GoalStatus.active, null));
    });

    test('column CHECKs: name length and controls, icon slug, amounts, '
        'date, karat, sort order', () async {
      await moneyGoal('g1');
      for (final bad in [
        "name = ''",
        "name = '${'x' * 31}'",
        "name = 'a' || char(10) || 'b'",
        "name = 'a' || char(0) || 'b'",
        "icon = 'Plane'",
        "icon = 'pl ane'",
        'target_minor = 0',
        'target_minor = 1.5',
        'target_minor = $maxMinor + 1',
        'planned_minor = -1',
        "target_date = '2026-02-30'",
        "currency = 'egp'",
        'reserve = 2',
        'sort_order = -1',
        "status = 'done'",
      ]) {
        expect(
          await failureOf(edb.db, "UPDATE goals SET $bad WHERE id = 'g1'"),
          DbWriteException.constraintCheck,
          reason: bad,
        );
      }
      expect(
        await failureOf(
          edb.db,
          "UPDATE goals SET name = '${'ح' * 30}', target_minor = $maxMinor "
          "WHERE id = 'g1'",
        ),
        isNull,
      );
    });

    test('deleting the linked account clears the link; deleting a goal '
        'removes its entries', () async {
      await AccountsDao(edb.db).insert(account('acc2', last4: '9999'));
      await goals.insertMoneyGoal(
        id: 'g1',
        name: 'Trip',
        icon: 'plane',
        planned: Money(egp, 0),
        linkedAccountId: 'acc2',
        at: t0,
      );
      await edb.db.customStatement("DELETE FROM accounts WHERE id = 'acc2'");
      expect((await goals.byId('g1'))!.linkedAccountId, isNull);
      await entries.addMoney(
        id: 'e1',
        goalId: 'g1',
        kind: GoalEntryKindCode.manual,
        amount: Money(egp, 500),
        entryDate: '2026-11-01',
        at: t0,
      );
      expect(await goals.delete('g1'), 1);
      expect(await entries.of('g1'), isEmpty);
    });
  });

  group('GoalEntriesDao', () {
    setUp(() => moneyGoal('g1'));

    test('totals by kind, inside a date range, net may go below 0 here '
        '(the domain floors it)', () async {
      Future<void> add(
        String id,
        String kind,
        int minor,
        String day, {
        String? txnId,
      }) => entries.addMoney(
        id: id,
        goalId: 'g1',
        kind: kind,
        amount: Money(egp, minor),
        txnId: txnId,
        entryDate: day,
        at: t0,
      );
      await add('e1', GoalEntryKindCode.manual, 1000, '2026-10-31');
      await add('e2', GoalEntryKindCode.txn, 2500, '2026-11-01', txnId: 't2');
      await add('e3', GoalEntryKindCode.withdraw, 4000, '2026-11-30');
      expect(await entries.totals('g1'), (
        manual: 1000,
        txn: 2500,
        withdraw: 4000,
        net: -500,
      ));
      expect(await entries.totals('g1', from: '2026-11-01', to: '2026-11-30'), (
        manual: 0,
        txn: 2500,
        withdraw: 4000,
        net: -1500,
      ));
      expect(await entries.totals('nope'), (
        manual: 0,
        txn: 0,
        withdraw: 0,
        net: 0,
      ));
      expect(
        [for (final e in await entries.of('g1')) e.id],
        ['e1', 'e2', 'e3'],
      );
      expect([for (final e in await entries.forTxn('t2')) e.id], ['e2']);
    });

    test('a txn entry goes with its transaction (EC-75)', () async {
      await entries.addMoney(
        id: 'e1',
        goalId: 'g1',
        kind: GoalEntryKindCode.txn,
        amount: Money(egp, 2500),
        txnId: 't2',
        entryDate: '2026-11-01',
        at: t0,
      );
      await edb.db.customStatement("DELETE FROM transactions WHERE id = 't2'");
      expect(await entries.of('g1'), isEmpty);
    });

    test('the amount must match the goal: other currency, gold amount, '
        'missing goal are refused before any SQL', () async {
      await expectLater(
        entries.addMoney(
          id: 'e1',
          goalId: 'g1',
          kind: GoalEntryKindCode.manual,
          amount: Money(kwd, 1),
          entryDate: '2026-11-01',
          at: t0,
        ),
        throwsA(isA<CurrencyMismatch>()),
      );
      await expectLater(
        entries.addGold(
          id: 'e1',
          goalId: 'g1',
          kind: GoalEntryKindCode.manual,
          milligrams: 100,
          entryDate: '2026-11-01',
          at: t0,
        ),
        throwsA(
          isA<GoalWriteException>().having(
            (e) => e.code,
            'code',
            GoalWriteException.unitMismatch,
          ),
        ),
      );
      await expectLater(
        entries.addMoney(
          id: 'e1',
          goalId: 'nope',
          kind: GoalEntryKindCode.manual,
          amount: Money(egp, 1),
          entryDate: '2026-11-01',
          at: t0,
        ),
        throwsA(
          isA<GoalWriteException>().having(
            (e) => e.code,
            'code',
            GoalWriteException.notFound,
          ),
        ),
      );
      expect(await entries.of('g1'), isEmpty);
    });

    test('row CHECKs: positive amount, kind/txn pairing, real date', () async {
      const head =
          'INSERT INTO goal_entries (id, goal_id, kind, amount_minor, txn_id, '
          'entry_date, created_at) VALUES ';
      for (final values in [
        "('a', 'g1', 'manual', 0, NULL, '2026-11-01', $t0)",
        "('b', 'g1', 'manual', -5, NULL, '2026-11-01', $t0)",
        "('c', 'g1', 'manual', 1.5, NULL, '2026-11-01', $t0)",
        "('d', 'g1', 'txn', 5, NULL, '2026-11-01', $t0)",
        "('e', 'g1', 'manual', 5, 't1', '2026-11-01', $t0)",
        "('f', 'g1', 'manual', 5, NULL, '2026-13-01', $t0)",
        "('g', 'g1', 'deposit', 5, NULL, '2026-11-01', $t0)",
      ]) {
        expect(
          await failureOf(edb.db, '$head$values'),
          DbWriteException.constraintCheck,
          reason: values,
        );
      }
    });
  });

  group('fees', () {
    test('setFeeType types only fee rows', () async {
      expect(await txns.setFeeType('f1', FeeTypeCode.atm), 1);
      expect(await txns.setFeeType('t1', FeeTypeCode.atm), 0);
      expect((await txns.byId('f1'))!.feeType, FeeTypeCode.atm);
      expect((await txns.byId('t1'))!.feeType, isNull);
    });

    test(
      'a fee note is one per transaction, counted only for live posted '
      'transactions of its currency, and goes with the transaction',
      () async {
        await fees.upsert(
          txnId: 't1',
          fee: Money(egp, 150),
          feeType: FeeTypeCode.card,
        );
        await fees.upsert(
          txnId: 't1',
          fee: Money(egp, 175),
          feeType: FeeTypeCode.transfer,
        );
        await fees.upsert(
          txnId: 't2',
          fee: Money(egp, 50),
          feeType: FeeTypeCode.card,
        );
        final n = (await fees.byTxn('t1'))!;
        expect((n.feeMinor, n.currency, n.feeType), (175, 'EGP', 'transfer'));
        expect(
          await fees.totalsByType(currency: egp, fromMs: t0, toMs: t0 + 1),
          {'transfer': 175, 'card': 50},
        );
        expect(
          await fees.totalsByType(currency: usd, fromMs: t0, toMs: t0 + 1),
          isEmpty,
        );
        await txns.softDelete('t2', at: t0 + 1);
        expect(
          await fees.totalsByType(currency: egp, fromMs: t0, toMs: t0 + 1),
          {'transfer': 175},
        );
        await edb.db.customStatement(
          "DELETE FROM transactions WHERE id = 't1'",
        );
        expect(await fees.byTxn('t1'), isNull);
        expect(
          await failureOf(
            edb.db,
            'INSERT INTO fee_notes (txn_id, fee_minor, currency, fee_type) '
            "VALUES ('t2', 0, 'EGP', 'card')",
          ),
          DbWriteException.constraintCheck,
        );
      },
    );
  });

  group('StreakDaysDao', () {
    test('upsert replaces the day, range and last closed day are per '
        'currency, mixed currencies are refused', () async {
      await streak.upsert(
        day: '2026-11-01',
        limit: Money(egp, 50000),
        spend: Money(egp, 60000),
        kept: false,
        closedAt: t0,
      );
      await streak.upsert(
        day: '2026-11-01',
        limit: Money(egp, 50000),
        spend: Money(egp, -1000),
        kept: true,
        closedAt: t0 + 1,
      );
      await streak.upsert(
        day: '2026-11-02',
        limit: Money(kwd, 1000),
        spend: Money(kwd, 0),
        kept: true,
        closedAt: t0,
      );
      final egpDays = await streak.range(
        egp,
        from: '2026-10-01',
        to: '2026-11-30',
      );
      expect(
        [for (final d in egpDays) (d.day, d.spendMinor, d.kept)],
        [('2026-11-01', -1000, 1)],
      );
      expect(await streak.lastClosedDay(kwd), '2026-11-02');
      expect(await streak.lastClosedDay(usd), isNull);
      await expectLater(
        streak.upsert(
          day: '2026-11-03',
          limit: Money(egp, 1),
          spend: Money(usd, 1),
          kept: true,
          closedAt: t0,
        ),
        throwsA(isA<CurrencyMismatch>()),
      );
      expect(await streak.deleteFrom(egp, '2026-11-01'), 1);
      expect(await streak.lastClosedDay(kwd), '2026-11-02');
      expect(
        await failureOf(
          edb.db,
          'INSERT INTO streak_days (day, currency, limit_minor, spend_minor, '
          "kept, closed_at) VALUES ('2026-11-05', 'EGP', -1, 0, 1, $t0)",
        ),
        DbWriteException.constraintCheck,
      );
    });
  });

  group('RecapsDao', () {
    test('written once per period and currency, seen once, payload is a '
        'JSON object within 16 KiB', () async {
      expect(
        await recaps.insertOnce(
          periodStart: '2026-10-01',
          currency: egp,
          payload: {'income': 100, 'topMerchantId': 7},
          at: t0,
        ),
        isTrue,
      );
      expect(
        await recaps.insertOnce(
          periodStart: '2026-10-01',
          currency: egp,
          payload: {'income': 999},
          at: t0 + 1,
        ),
        isFalse,
      );
      final r = (await recaps.find('2026-10-01', egp))!;
      expect(recapPayloadOf(r), {'income': 100, 'topMerchantId': 7});
      expect((await recaps.watchUnseen().first).length, 1);
      expect(await recaps.markSeen('2026-10-01', egp, at: t0 + 2), 1);
      expect(await recaps.markSeen('2026-10-01', egp, at: t0 + 3), 0);
      expect((await recaps.find('2026-10-01', egp))!.seenAt, t0 + 2);
      expect(await recaps.watchUnseen().first, isEmpty);
      final big = '\'{"a":"${'x' * 16400}"}\'';
      for (final bad in ["'[1]'", "'not json'", big]) {
        expect(
          await failureOf(
            edb.db,
            'INSERT INTO recaps (period_start, currency, payload, created_at) '
            "VALUES ('2026-09-01', 'EGP', $bad, $t0)",
          ),
          DbWriteException.constraintCheck,
          reason: bad.length.toString(),
        );
      }
    });
  });

  test('nothing in the new tables is reachable without a row in the '
      'parent tables (foreign keys on)', () async {
    expect(
      await failureOf(
        edb.db,
        'INSERT INTO fee_notes (txn_id, fee_minor, currency, fee_type) '
        "VALUES ('missing', 1, 'EGP', 'other')",
      ),
      DbWriteException.constraintForeignKey,
    );
    expect(
      await goals.updateDetails(
        'missing',
        linkedAccountId: const Value('acc1'),
        at: t0,
      ),
      0,
    );
  });
}
