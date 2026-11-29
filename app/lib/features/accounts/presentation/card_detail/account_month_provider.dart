// T-310 (D-98): the "this month" read model of an account (S-41): money in,
// out and left in the account's own currency for the current payday cycle.
// The rows are the account's and its linked cards' (a card purchase counts on
// the account). Read-only; nothing is converted.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../budget/application/budget_providers.dart';
import '../../../transactions/data/transactions_providers.dart';
import '../../../transactions/domain/transaction.dart';
import '../../data/accounts_providers.dart';
import '../../domain/account_month.dart';

/// Key: account id and currency code.
typedef AccountMonthKey = ({String accountId, String currency});

const int _pageSize = 500;

final accountMonthProvider =
    FutureProvider.family<AccountMonth, AccountMonthKey>((ref, key) async {
      final schedule = await ref.watch(paydayScheduleProvider.future);
      final cycle = schedule.cycleOn(ref.watch(todayProvider));
      final accounts = await ref.watch(accountsRepositoryProvider.future);
      final txns = await ref.watch(transactionRepositoryProvider.future);
      final currency = Currency.of(key.currency);
      final ids = {
        key.accountId,
        for (final c in await accounts.cardsLinkedTo(key.accountId)) c.id,
      };
      // A day of slack each side: the cycle is in local days, the filter in UTC
      // (the pure function then keeps rows by their own local day).
      final from = DateTime.utc(
        cycle.start.year,
        cycle.start.month,
        cycle.start.day,
      ).subtract(const Duration(days: 1));
      final to = DateTime.utc(
        cycle.end.year,
        cycle.end.month,
        cycle.end.day,
      ).add(const Duration(days: 2));
      final filter = TransactionFilter(
        from: from,
        to: to,
        accountIds: ids,
        currencies: {currency},
        statuses: {TxnStatus.posted},
      );
      final all = <TransactionRecord>[];
      PageCursor? after;
      while (true) {
        final page = await txns.query(
          filter: filter,
          page: PageRequest(limit: _pageSize, after: after),
        );
        all.addAll(page);
        if (page.length < _pageSize) break;
        after = PageCursor.of(page.last);
      }
      return accountMonthOf(all, currency, cycle: cycle);
    }, name: 'accountMonthProvider');
