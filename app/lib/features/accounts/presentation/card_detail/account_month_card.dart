// T-310 (D-98): "this month" on an account's S-41: money in, money out and
// what is left, in the account's own currency (never converted). Amounts are
// ink, never red.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/z_tokens.dart';
import '../../../../core/ui/amount_semantics.dart';
import '../../../../core/ui/z_components.dart';
import '../../../transactions/presentation/list/txn_row.dart' show TxnFmt;
import 'account_month_provider.dart';

class AccountMonthCard extends ConsumerWidget {
  const AccountMonthCard({
    super.key,
    required this.accountId,
    required this.cur,
    required this.fmt,
  });

  final String accountId;
  final Currency cur;
  final TxnFmt fmt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final month = ref
        .watch(accountMonthProvider((accountId: accountId, currency: cur.code)))
        .value;
    if (month == null) return const SizedBox.shrink();
    Widget cell(String label, Money m, Key key) => Expanded(
      child: Semantics(
        container: true,
        label: a11yAmounts(l, '$label ${fmt.money(m)}'),
        excludeSemantics: true,
        child: Column(
          key: key,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: ZType.caption.copyWith(color: c.textMuted)),
            ZMoneyText(
              text: fmt.money(m),
              size: ZMoneySize.body,
              kind: ZMoneyKind.neutral,
            ),
          ],
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: ZSpacing.lg),
      child: ZCard(
        key: const Key('account-month-card'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                l.accountsMonthTitle,
                style: ZType.title.copyWith(color: c.text),
              ),
            ),
            const SizedBox(height: ZSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                cell(l.accountsMonthIn, month.moneyIn, const Key('month-in')),
                cell(
                  l.accountsMonthOut,
                  month.moneyOut,
                  const Key('month-out'),
                ),
                cell(l.accountsMonthLeft, month.left, const Key('month-left')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
