// T-391 (D-104, S-12): the fee line of a transaction that has a fee: its
// amount and type, whether it is inside the amount or charged separately,
// and the user's two choices (change the type, "Not a fee"). Nothing shows
// for a transaction with no fee, so its detail looks as before. "Mark as a
// fee" lives in the screen's more menu.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/z_tokens.dart';
import '../../../core/ui/amount_semantics.dart';
import '../../../core/ui/z_card.dart';
import '../../insights/presentation/charts/chart_format.dart';
import '../../insights/presentation/v2/v2_format.dart';
import '../data/fees_providers.dart';
import '../domain/fees_models.dart';
import 'fee_actions.dart';
import 'fee_labels.dart';

class TxnFeeSection extends ConsumerWidget {
  const TxnFeeSection({
    super.key,
    required this.transactionId,
    required this.amount,
  });

  final String transactionId;

  /// The transaction's own amount (the fee amount when it is a fee row).
  final Money amount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(txnFeeInfoProvider(transactionId)).value;
    if (info == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final (type, fee, included) = switch (info) {
      TxnIsFee(:final type) => (type, amount, false),
      TxnHasFeeNote(:final type, :final fee) => (type, fee, true),
    };
    final line = l.transactionsDetailFeeLine(
      isolate(chartMoney(ref, context, fee)),
      feeTypeLabel(l, type),
    );
    final note = included
        ? l.transactionsDetailFeeIncluded
        : l.transactionsDetailFeeSeparate;
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: ZSpacing.lg),
      child: ZCard(
        key: const Key('txn-fee-section'),
        padding: EdgeInsetsDirectional.zero,
        child: Column(
          children: [
            Semantics(
              container: true,
              label: a11yAmounts(l, '$line. $note'),
              excludeSemantics: true,
              child: Padding(
                padding: const EdgeInsetsDirectional.all(ZSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: Text(
                        line,
                        style: ZType.body.copyWith(color: c.text),
                      ),
                    ),
                    Text(
                      note,
                      style: ZType.caption.copyWith(color: c.textMuted),
                    ),
                  ],
                ),
              ),
            ),
            ZListRow(
              key: const Key('fee-change-type'),
              title: l.transactionsDetailFeeChangeType,
              showDivider: true,
              onTap: () => changeFeeTypeFlow(context, ref, transactionId, type),
            ),
            ZListRow(
              key: const Key('fee-unmark'),
              title: l.transactionsDetailFeeUnmark,
              showDivider: true,
              onTap: () => unmarkFeeFlow(
                context,
                ref,
                transactionId,
                isRow: info is TxnIsFee,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
