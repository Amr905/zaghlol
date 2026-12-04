// T-391: the fees read model and the user's choices, on a real encrypted
// database. AC map: see docs/04-tasks/tasks/T-391.md.

import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/daos/accounts_dao.dart';
import 'package:zaghlol/core/db/daos/fee_notes_dao.dart';
import 'package:zaghlol/core/db/daos/transactions_dao.dart';
import 'package:zaghlol/features/fees/data/fees_repository.dart';
import 'package:zaghlol/features/fees/domain/fees_models.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../core/db/financial_fixtures.dart';

final Currency egp = Currency.of('EGP');
final Currency usd = Currency.of('USD');
final CivilDate from = CivilDate(2026, 10, 25);
final CivilDate to = CivilDate(2026, 11, 24);

void main() {
  late EncryptedDb edb;
  late TransactionsDao txns;
  late FeeNotesDao notes;
  late FeesRepository repo;

  setUp(() async {
    edb = await EncryptedDb.open(background: false);
    txns = TransactionsDao(edb.db);
    notes = FeeNotesDao(edb.db);
    repo = FeesRepository(edb.db, nowMs: () => t0 + 1000);
    await AccountsDao(edb.db).insert(account('acc1'));
    await txns.insert(txn('p1', amountMinor: 100500, merchant: 'ATM'));
    await notes.upsert(
      txnId: 'p1',
      fee: Money(egp, 500),
      feeType: FeeTypeCode.atm,
    );
    await txns.insert(txn('f1', direction: 'fee', amountMinor: 1500));
    await txns.setFeeType('f1', FeeTypeCode.transfer);
    await txns.insert(
      txn('f2', direction: 'fee', amountMinor: 4650, currency: 'USD'),
    );
  });

  tearDown(() => edb.close());

  Future<int> spend() async {
    final rows = await edb.db
        .customSelect(
          "SELECT sum(amount_minor) AS s FROM transactions WHERE currency = 'EGP'",
        )
        .get();
    return rows.single.read<int>('s');
  }

  test('rows and notes, per currency, never summed across', () async {
    final e = await repo.entries(egp, from, to);
    expect(e.map((x) => (x.type, x.amount.minor, x.included)).toSet(), {
      ('atm', 500, true),
      ('transfer', 1500, false),
    });
    final s = summarizeFees(egp, e);
    expect(s.total.minor, 2000);
    expect(s.count, 2);
    expect((await repo.entries(usd, from, to)).single.amount.minor, 4650);
    expect((await repo.currencies(from, to)).map((c) => c.code), [
      'EGP',
      'USD',
    ]);
  });

  test('outside the period nothing shows; anyFee still knows', () async {
    final later = CivilDate(2027, 1, 1);
    expect(await repo.entries(egp, later, later), isEmpty);
    expect(await repo.anyFee(egp), isTrue);
    expect(await repo.anyFee(Currency.of('KWD')), isFalse);
  });

  test('an included fee never changes a spend total or adds a row', () async {
    final before = await spend();
    await repo.removeNote('p1');
    expect(await spend(), before);
    await notes.upsert(
      txnId: 'p1',
      fee: Money(egp, 500),
      feeType: FeeTypeCode.atm,
    );
    expect(await spend(), before);
    expect(
      (await edb.db
              .customSelect('SELECT count(*) AS n FROM transactions')
              .get())
          .single
          .read<int>('n'),
      3,
    );
  });

  test(
    'mark as a fee: same amount, type set, verified; not for a fee',
    () async {
      final before = await spend();
      expect(await repo.markAsFee('p1', FeeTypeCode.card), isTrue);
      expect(await spend(), before);
      final row = (await txns.byId('p1'))!;
      expect(row.direction, 'fee');
      expect(row.feeType, 'card');
      expect(row.isUserVerified, 1);
      expect(await repo.markAsFee('p1', FeeTypeCode.fx), isFalse);
      final info = await repo.infoOf('p1');
      expect(info, isA<TxnIsFee>());
    },
  );

  test('not a fee: the row is an expense again with the same amount', () async {
    final before = await spend();
    expect(await repo.unmarkFee('f1'), isTrue);
    final row = (await txns.byId('f1'))!;
    expect(row.direction, 'expense');
    expect(row.feeType, isNull);
    expect(row.amountMinor, 1500);
    expect(await spend(), before);
    expect(await repo.infoOf('f1'), isNull);
    expect(await repo.unmarkFee('f1'), isFalse);
  });

  test('retype a fee row and a note; both are the user\'s choice', () async {
    expect(await repo.setType('f1', FeeTypeCode.wallet), isTrue);
    expect((await txns.byId('f1'))!.feeType, 'wallet');
    expect((await txns.byId('f1'))!.isUserVerified, 1);
    expect(await repo.setType('p1', FeeTypeCode.card), isTrue);
    expect((await notes.byTxn('p1'))!.feeType, 'card');
    expect((await txns.byId('p1'))!.isUserVerified, 1);
    expect(await repo.setType('nope', FeeTypeCode.card), isFalse);
  });

  test('remove a note: the transaction stays, marked as the user\'s', () async {
    expect(await repo.removeNote('p1'), isTrue);
    expect(await notes.byTxn('p1'), isNull);
    expect((await txns.byId('p1'))!.isUserVerified, 1);
    expect(await repo.infoOf('p1'), isNull);
    expect(await repo.removeNote('p1'), isFalse);
  });

  test('a deleted transaction drops its fee from the radar', () async {
    await txns.softDelete('f1', at: t0);
    await txns.softDelete('p1', at: t0);
    expect(await repo.entries(egp, from, to), isEmpty);
  });
}
