// T-310 (D-98): what one account took in and paid out in a cycle, in its own
// currency. Pure Dart; nothing here logs (amounts are financial data).

import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../transactions/domain/transaction.dart';

/// Money in, money out and what is left of the month for one account in one
/// currency. Nothing is converted: rows in another currency are ignored.
final class AccountMonth {
  const AccountMonth({required this.moneyIn, required this.moneyOut});

  final Money moneyIn;
  final Money moneyOut;

  Currency get currency => moneyIn.currency;

  /// In minus out; negative when the account paid out more than it took in.
  Money get left => Money(currency, moneyIn.minor - moneyOut.minor);

  bool get isEmpty => moneyIn.minor == 0 && moneyOut.minor == 0;
}

/// Sums [records] (the rows of the account and of the cards linked to it, for
/// the cycle) in [currency]: in = income and refunds, out = expenses and
/// fees. Only live, posted rows count. Internal and paired transfer legs (an
/// exchange, a move between own accounts) are not spending or income and
/// stay out, the same rule as the SQL aggregates. With [cycle], only rows of
/// that payday cycle (by the row's own local day, BR-TIME) count.
AccountMonth accountMonthOf(
  Iterable<TransactionRecord> records,
  Currency currency, {
  Cycle? cycle,
}) {
  var moneyIn = 0;
  var moneyOut = 0;
  for (final r in records) {
    if (r.amount.currency != currency) continue;
    if (r.deletedAt != null || r.status != TxnStatus.posted) continue;
    if (cycle != null &&
        !cycle.contains(
          CivilDate.fromLocalMs(
            r.occurredAt.millisecondsSinceEpoch,
            r.occurredTzOffsetMin,
          ),
        )) {
      continue;
    }
    if (r.isInternal || r.transferPairId != null) continue;
    switch (r.direction) {
      case TxnDirection.income:
      case TxnDirection.refund:
        moneyIn += r.amount.minor;
      case TxnDirection.expense:
      case TxnDirection.fee:
        moneyOut += r.amount.minor;
      case TxnDirection.transferIn:
      case TxnDirection.transferOut:
        break;
    }
  }
  return AccountMonth(
    moneyIn: Money(currency, moneyIn),
    moneyOut: Money(currency, moneyOut),
  );
}
