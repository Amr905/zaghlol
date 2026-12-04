// T-387: the goal chip and the "Put towards a goal" action on S-12 (FR-GOAL-02b).
// Shown for an expense or a transfer out. A transaction already in a goal
// shows a chip; tapping it opens S-48, the remove button un-assigns it.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/z_tokens.dart';
import '../../../core/ui/z_components.dart';
import '../../transactions/domain/transaction.dart' show TxnDirection;
import '../data/goals_providers.dart';
import 'goal_view.dart';
import 'goals_navigation.dart';
import 'goals_ui_providers.dart';

class TxnGoalSection extends ConsumerWidget {
  const TxnGoalSection({
    super.key,
    required this.transactionId,
    required this.currency,
    required this.direction,
    required this.categoryId,
  });

  final String transactionId;
  final Currency currency;

  /// Only a transfer out, or an expense in Savings, can be put towards a goal
  /// ([goalPuttable]); a transaction already in a goal always shows its chip.
  final TxnDirection direction;
  final String? categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(goalsEnabledProvider)) return const SizedBox.shrink();
    final link = ref.watch(txnGoalProvider(transactionId)).value;
    final eligible = goalPuttable(
      transferOut: direction == TxnDirection.transferOut,
      expense: direction == TxnDirection.expense,
      categoryId: categoryId,
    );
    if (link == null && !eligible) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final goal = link == null
        ? null
        : ref.watch(goalViewProvider(link.goalId)).value;
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: ZSpacing.lg),
      child: ZCard(
        key: const Key('txn-goal-section'),
        padding: EdgeInsetsDirectional.zero,
        child: goal == null
            ? _action(context, ref, l, c)
            : Semantics(
                container: true,
                label: l.transactionsDetailGoalChipA11y(goal.row.name),
                excludeSemantics: true,
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        key: const Key('txn-goal-chip'),
                        onTap: () => unawaitedOpenGoal(context, goal.id),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 64),
                          child: Padding(
                            padding: const EdgeInsetsDirectional.all(
                              ZSpacing.lg,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  goalIconData(goal.row.icon),
                                  color: c.primary,
                                ),
                                const SizedBox(width: ZSpacing.md),
                                Expanded(
                                  child: Text(
                                    goal.row.name,
                                    style: ZType.body.copyWith(color: c.text),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    TextButton(
                      key: const Key('txn-goal-remove'),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(
                          ZSpacing.minTarget,
                          ZSpacing.minTarget,
                        ),
                      ),
                      onPressed: () => _remove(context, ref, link!.entryId),
                      child: Text(l.transactionsDetailGoalRemove),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _action(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l,
    ZColors c,
  ) {
    return Semantics(
      container: true,
      button: true,
      child: InkWell(
        key: const Key('txn-goal-put'),
        onTap: () => _put(context, ref),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(ZSpacing.lg),
            child: Row(
              children: [
                Icon(Icons.savings_outlined, color: c.primary),
                const SizedBox(width: ZSpacing.md),
                Expanded(
                  child: Text(
                    l.transactionsDetailGoalPut,
                    style: ZType.body.copyWith(color: c.text),
                  ),
                ),
                Icon(Icons.chevron_right, size: 20, color: c.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _snack(BuildContext context, String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    String entryId,
  ) async {
    final l = AppLocalizations.of(context);
    try {
      final repo = await ref.read(goalsRepositoryProvider.future);
      await repo.deleteEntry(entryId);
    } on Object {
      if (context.mounted) _snack(context, l.transactionsDetailGoalFailed);
    }
  }

  Future<void> _put(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final List<GoalView> goals;
    try {
      // m-4: a failing read is a calm message, not an unhandled error.
      goals = (await ref.read(goalsOverviewProvider.future))
          .where((g) => !g.isGold && g.currency == currency && !g.isLinked)
          .toList();
    } on Object {
      if (context.mounted) _snack(context, l.transactionsDetailGoalFailed);
      return;
    }
    if (!context.mounted) return;
    final id = await showZSheet<String>(
      context: context,
      title: l.transactionsDetailGoalSheetTitle,
      builder: (ctx) => goals.isEmpty
          ? Padding(
              padding: const EdgeInsetsDirectional.only(bottom: ZSpacing.xl),
              child: Text(l.transactionsDetailGoalNone, style: ZType.body),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final g in goals)
                  ListTile(
                    minTileHeight: ZSpacing.minTarget,
                    leading: Icon(goalIconData(g.row.icon)),
                    title: Text(g.row.name),
                    onTap: () => Navigator.of(ctx).pop(g.id),
                  ),
              ],
            ),
    );
    if (id == null || !context.mounted) return;
    try {
      final repo = await ref.read(goalsRepositoryProvider.future);
      await repo.assignTransaction(id, transactionId);
    } on Object {
      // Typed refusals (other currency, already in a goal, not eligible) all
      // leave the data unchanged.
      if (context.mounted) _snack(context, l.transactionsDetailGoalFailed);
    }
  }
}
