// T-310 (D-98): accountMonthOf, the pure in / out / left of one account in
// its own currency. Synthetic data.

import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/features/accounts/domain/account_month.dart';
import 'package:zaghlol/features/transactions/domain/transaction.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

final usd = Currency.of('USD');
final egp = Currency.of('EGP');
final _t = DateTime.utc(2026, 11, 1);

TransactionRecord r(
  String id,
  TxnDirection dir,
  Money amount, {
  DateTime? at,
  int tz = 120,
  TxnStatus status = TxnStatus.posted,
  bool internal = false,
  String? pair,
  DateTime? deleted,
  String account = 'acc',
}) => TransactionRecord(
  id: id,
  accountId: account,
  source: TxnSource.manual,
  direction: dir,
  status: status,
  amount: amount,
  occurredAt: at ?? DateTime.utc(2026, 11, 10, 9),
  occurredTzOffsetMin: tz,
  categorySource: CategorySource.none,
  isUserVerified: true,
  isInternal: internal,
  createdAt: _t,
  updatedAt: _t,
  transferPairId: pair,
  deletedAt: deleted,
);

void main() {
  test('USD salary and USD card purchases: in, out and left in USD', () {
    final month = accountMonthOf([
      r('salary', TxnDirection.income, Money(usd, 100000)),
      r('card1', TxnDirection.expense, Money(usd, 2550), account: 'card'),
      r('card2', TxnDirection.expense, Money(usd, 1000), account: 'card'),
      r('fee', TxnDirection.fee, Money(usd, 150)),
    ], usd);
    expect(month.moneyIn, Money(usd, 100000));
    expect(month.moneyOut, Money(usd, 3700));
    expect(month.left, Money(usd, 96300));
    expect(month.currency, usd);
  });

  test('EGP figures are unchanged by USD rows (nothing converted)', () {
    final rows = [
      r('egp-in', TxnDirection.income, Money(egp, 5000000)),
      r('egp-out', TxnDirection.expense, Money(egp, 120000)),
      r('usd-in', TxnDirection.income, Money(usd, 100000)),
      r('usd-out', TxnDirection.expense, Money(usd, 2550)),
    ];
    final e = accountMonthOf(rows, egp);
    expect(e.moneyIn, Money(egp, 5000000));
    expect(e.moneyOut, Money(egp, 120000));
    expect(e.left, Money(egp, 4880000));
    expect(accountMonthOf([rows[0], rows[1]], egp).left, e.left);
    expect(accountMonthOf(rows, usd).left, Money(usd, 97450));
  });

  test('refund counts as money in; left can go negative', () {
    final month = accountMonthOf([
      r('a', TxnDirection.refund, Money(usd, 500)),
      r('b', TxnDirection.expense, Money(usd, 2000)),
    ], usd);
    expect(month.moneyIn.minor, 500);
    expect(month.left.minor, -1500);
  });

  test('an exchange pair, internal rows, pending, declined and deleted '
      'rows stay out', () {
    final month = accountMonthOf([
      r('ex', TxnDirection.transferOut, Money(usd, 60000), pair: 'p1'),
      r('own', TxnDirection.expense, Money(usd, 7000), internal: true),
      r('paired', TxnDirection.expense, Money(usd, 8000), pair: 'p2'),
      r(
        'pend',
        TxnDirection.expense,
        Money(usd, 100),
        status: TxnStatus.pending,
      ),
      r(
        'dec',
        TxnDirection.expense,
        Money(usd, 200),
        status: TxnStatus.declined,
      ),
      r('del', TxnDirection.expense, Money(usd, 300), deleted: _t),
      r('plain-transfer', TxnDirection.transferIn, Money(usd, 900)),
      r('ok', TxnDirection.expense, Money(usd, 400)),
    ], usd);
    expect(month.moneyIn.minor, 0);
    expect(month.moneyOut.minor, 400);
  });

  test('an empty month is zero and isEmpty', () {
    final month = accountMonthOf(const [], usd);
    expect(month.isEmpty, isTrue);
    expect(month.left, Money(usd, 0));
  });

  group('cycle boundaries use the row\'s own local day', () {
    final cycle = Cycle(
      start: CivilDate(2026, 11, 24),
      end: CivilDate(2026, 12, 23),
    );

    test('first and last day count; the day before and after do not', () {
      // Local +02:00: 2026-11-23 23:30 local = 21:30Z.
      final rows = [
        r(
          'before',
          TxnDirection.expense,
          Money(usd, 1),
          at: DateTime.utc(2026, 11, 23, 21, 30),
        ),
        r(
          'first',
          TxnDirection.expense,
          Money(usd, 10),
          at: DateTime.utc(2026, 11, 23, 22, 0),
        ), // 00:00 local on the 24th
        r(
          'last',
          TxnDirection.expense,
          Money(usd, 100),
          at: DateTime.utc(2026, 12, 23, 21, 59),
        ), // 23:59 local on the 23rd
        r(
          'after',
          TxnDirection.expense,
          Money(usd, 1000),
          at: DateTime.utc(2026, 12, 23, 22, 0),
        ), // 00:00 on the 24th
      ];
      expect(accountMonthOf(rows, usd, cycle: cycle).moneyOut.minor, 110);
      expect(accountMonthOf(rows, usd).moneyOut.minor, 1111);
    });

    test('payday on the 31st: a 28-day month still partitions cleanly', () {
      final feb = Cycle(
        start: CivilDate(2027, 1, 31),
        end: CivilDate(2027, 2, 27),
      );
      final rows = [
        r(
          'in',
          TxnDirection.income,
          Money(usd, 5),
          at: DateTime.utc(2027, 1, 31, 10),
        ),
        r(
          'out',
          TxnDirection.income,
          Money(usd, 7),
          at: DateTime.utc(2027, 2, 28, 10),
        ),
      ];
      expect(accountMonthOf(rows, usd, cycle: feb).moneyIn.minor, 5);
    });
  });
}
