// T-387: S-48 goal detail. Add to or take from one goal and see its history.
// Money moments are calm: errors say nothing changed, with no jokes.

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../budget/application/budget_providers.dart' show localZoneProvider;
import '../../../core/theme/z_tokens.dart';
import '../../../core/ui/amount_semantics.dart';
import '../../../core/ui/z_components.dart';
import '../../../core/ui/z_hide_amounts_button.dart';
import '../../gold/application/gating.dart';
import '../../mascot/presentation/zaghlol_avatar.dart';
import '../../transactions/data/transactions_providers.dart' show clockProvider;
import '../data/goals_providers.dart';
import 'goal_card.dart';
import 'goal_entry_sheet.dart';
import 'goal_fmt.dart';
import 'goal_form_sheet.dart';
import 'goal_view.dart';
import 'goals_navigation.dart';
import 'goals_ui_providers.dart';

class GoalDetailScreen extends ConsumerWidget {
  const GoalDetailScreen({super.key, required this.goalId});

  final String goalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final goal = ref.watch(goalViewProvider(goalId));
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: goal.when(
          loading: () => const _Loading(),
          error: (_, _) => ListView(
            padding: const EdgeInsetsDirectional.all(ZSpacing.screen),
            children: [
              ZBanner(
                message: l.commonErrorLoadFailed,
                tone: ZBannerTone.warning,
                actionLabel: l.commonActionTryAgain,
                onAction: () => ref.invalidate(goalViewProvider(goalId)),
              ),
            ],
          ),
          data: (g) => g == null
              ? ListView(
                  padding: const EdgeInsetsDirectional.all(ZSpacing.screen),
                  children: [
                    ZBanner(
                      message: l.commonErrorLoadFailed,
                      tone: ZBannerTone.warning,
                    ),
                  ],
                )
              : _Body(goal: g),
        ),
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    final c = ZColors.of(context);
    return Padding(
      key: const Key('goal-detail-loading'),
      padding: const EdgeInsetsDirectional.all(ZSpacing.screen),
      child: Column(
        children: [
          for (final h in const [148.0, 72.0, 48.0])
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: ZSpacing.lg),
              child: Container(
                height: h,
                decoration: BoxDecoration(
                  color: c.surfaceAlt,
                  borderRadius: BorderRadius.circular(ZRadius.card),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Body extends ConsumerStatefulWidget {
  const _Body({required this.goal});

  final GoalView goal;

  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState extends ConsumerState<_Body> {
  GoalView get g => widget.goal;

  CivilDate get _today {
    final ms = ref.read(clockProvider)().toUtc().millisecondsSinceEpoch;
    return CivilDate.fromLocalMs(
      ms,
      ref.read(localZoneProvider).offsetAtInstant(ms),
    );
  }

  void _toast(String text, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), action: action));
  }

  /// Runs a repository call; any refusal is shown calmly and nothing changes.
  Future<bool> _run(Future<void> Function() body) async {
    final l = AppLocalizations.of(context);
    try {
      await body();
      return true;
    } on Object {
      if (mounted) _toast(l.moneyGoalDetailFailed);
      return false;
    }
  }

  bool _blockedByGold() {
    if (!g.isGold || ref.read(entitlementStateProvider).isGold) return false;
    ref.read(paywallTriggerProvider)(GoldCapability.investmentAssets);
    return true;
  }

  Future<void> _open(GoalEntryAction action) async {
    if (_blockedByGold()) return;
    final l = AppLocalizations.of(context);
    final done = await showGoalEntrySheet(context, goal: g, action: action);
    if (done == true && mounted && action == GoalEntryAction.putAside) {
      _toast(l.moneyGoalDetailAdded(g.row.name));
    }
  }

  Future<void> _edit() async {
    final res = await showGoalFormSheet(context, goal: g);
    if ((res == 'archived' || res == 'deleted') && mounted) {
      Navigator.of(context).maybePop();
    }
  }

  Future<void> _toggleReserve(bool v) => _run(() async {
    final repo = await ref.read(goalsRepositoryProvider.future);
    await repo.editDetails(g.id, reserve: v);
  });

  Future<void> _restore() => _run(() async {
    final repo = await ref.read(goalsRepositoryProvider.future);
    await repo.reactivate(g.id);
  });

  Future<void> _removeEntry(GoalHistoryItem e) async {
    final l = AppLocalizations.of(context);
    final ok = await _run(() async {
      final repo = await ref.read(goalsRepositoryProvider.future);
      await repo.deleteEntry(e.id);
    });
    if (!ok || !mounted) return;
    _toast(
      l.moneyGoalDetailEntryRemoved,
      action: SnackBarAction(
        label: l.commonActionUndo,
        onPressed: () => _run(() async {
          final repo = await ref.read(goalsRepositoryProvider.future);
          if (g.isGold) {
            await repo.addGoldManual(g.id, e.minor, date: e.date);
          } else {
            await repo.addManual(
              g.id,
              Money(g.currency!, e.minor),
              date: e.date,
            );
          }
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final f = GoalFmt.of(context, ref);
    final c = ZColors.of(context);
    final history = ref.watch(goalHistoryProvider(g.id));
    final goldUnlocked = ref.watch(entitlementStateProvider).isGold;
    final hasTarget = g.target != null;
    final status = goalStandingLabel(f, g.standing);
    final date = g.targetDate;
    final planned = g.row.plannedMinor;
    return ListView(
      padding: const EdgeInsetsDirectional.all(ZSpacing.screen),
      children: [
        Row(
          children: [
            IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const BackButtonIcon(),
            ),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  g.row.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: ZType.titleSmall.copyWith(color: c.text),
                ),
              ),
            ),
            if (!g.isArchived)
              IconButton(
                key: const Key('goal-detail-edit'),
                tooltip: l.commonActionEdit,
                onPressed: _edit,
                icon: const Icon(Icons.edit_outlined),
              ),
            const ZHideAmountsButton(),
          ],
        ),
        const SizedBox(height: ZSpacing.lg),
        if (g.standing == GoalStanding.reached)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: ZSpacing.lg),
            child: ZMascotBubble(
              message: l.mascotGoalReached(g.row.name),
              moment: ZaghlolMoment.saved,
            ),
          ),
        Center(
          child: hasTarget
              ? GoalRing(goal: g, percentText: f.percent(g.percent))
              : GoalIconTile(icon: g.row.icon, size: 72),
        ),
        const SizedBox(height: ZSpacing.lg),
        Center(
          child: AmountText(
            hasTarget
                ? l.moneyGoalsItemOf(
                    f.amountOf(g, g.saved),
                    f.amountOf(g, g.target!),
                  )
                : f.amountOf(g, g.saved),
            textAlign: TextAlign.center,
            style: ZType.title.copyWith(color: c.text),
          ),
        ),
        if (hasTarget)
          Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: ZSpacing.sm,
              children: [
                AmountText(
                  l.moneyGoalDetailToGo(f.amountOf(g, g.toGo!)),
                  style: ZType.bodySmall.copyWith(color: c.textMuted),
                ),
                if (date != null)
                  Text(
                    l.moneyGoalDetailTargetDate(f.goalDate(date, _today)),
                    style: ZType.bodySmall.copyWith(color: c.textMuted),
                  ),
              ],
            ),
          ),
        if (status != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: ZSpacing.sm),
            child: Center(
              child: GoalStatusChip(standing: g.standing, label: status),
            ),
          ),
        if (g.isGold)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: ZSpacing.sm),
            child: Center(
              child: Text(
                l.moneyGoalsGoldNote,
                style: ZType.caption.copyWith(color: c.textMuted),
              ),
            ),
          ),
        if (g.needed != null) ...[
          const SizedBox(height: ZSpacing.lg),
          ZCard(
            key: const Key('goal-detail-needed'),
            child: Column(
              children: [
                _Line(l.moneyGoalDetailNeeded, f.amountOf(g, g.needed!)),
                if (planned > 0 || g.catchUp != null)
                  const SizedBox(height: ZSpacing.sm),
                if (planned > 0)
                  _Line(l.moneyGoalDetailPlanned, f.amountOf(g, planned)),
                if (g.catchUp != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(top: ZSpacing.sm),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: AmountText(
                        l.moneyGoalsItemCatchUp(f.amountOf(g, g.catchUp!)),
                        style: ZType.bodySmall.copyWith(color: c.warningText),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
        if (g.standing == GoalStanding.datePassed && !g.isArchived)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              key: const Key('goal-detail-move-date'),
              onPressed: _edit,
              child: Text(l.moneyGoalDetailMoveDate),
            ),
          ),
        const SizedBox(height: ZSpacing.lg),
        if (g.isArchived) ...[
          Text(
            l.moneyGoalDetailArchivedNote,
            style: ZType.body.copyWith(color: c.textMuted),
          ),
          const SizedBox(height: ZSpacing.md),
          ZButton(
            key: const Key('goal-detail-restore'),
            label: l.moneyGoalDetailRestore,
            onPressed: _restore,
          ),
        ] else if (g.isLinked)
          Text(
            l.moneyGoalDetailLinked(
              ref
                      .watch(goalAccountLabelProvider(g.row.linkedAccountId!))
                      .value ??
                  '',
            ),
            style: ZType.body.copyWith(color: c.textMuted),
          )
        else ...[
          if (!g.isGold)
            SwitchListTile(
              key: const Key('goal-detail-reserve'),
              contentPadding: EdgeInsetsDirectional.zero,
              title: Text(l.moneyGoalDetailReserve),
              value: g.row.reserve == 1,
              onChanged: _toggleReserve,
            ),
          Row(
            children: [
              Expanded(
                child: ZButton(
                  key: const Key('goal-detail-add'),
                  label: l.moneyGoalDetailAdd,
                  onPressed: () => _open(GoalEntryAction.putAside),
                ),
              ),
              const SizedBox(width: ZSpacing.md),
              Expanded(
                child: ZButton(
                  key: const Key('goal-detail-takeout'),
                  label: l.moneyGoalDetailTakeOut,
                  variant: ZButtonVariant.secondary,
                  onPressed: g.saved > 0
                      ? () => _open(GoalEntryAction.takeOut)
                      : null,
                ),
              ),
            ],
          ),
          if (g.standing == GoalStanding.reached)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                key: const Key('goal-detail-archive'),
                onPressed: () => _run(() async {
                  final repo = await ref.read(goalsRepositoryProvider.future);
                  await repo.archive(g.id);
                }),
                child: Text(l.moneyGoalFormArchive),
              ),
            ),
        ],
        const SizedBox(height: ZSpacing.xl),
        Semantics(
          header: true,
          child: Text(
            l.moneyGoalDetailHistoryTitle,
            style: ZType.titleSmall.copyWith(color: c.text),
          ),
        ),
        const SizedBox(height: ZSpacing.sm),
        history.when(
          loading: () => const SizedBox(height: ZSpacing.xl),
          error: (_, _) => ZBanner(
            message: l.commonErrorLoadFailed,
            tone: ZBannerTone.warning,
          ),
          data: (items) => items.isEmpty
              ? Text(
                  l.moneyGoalDetailHistoryEmpty,
                  key: const Key('goal-detail-history-empty'),
                  style: ZType.body.copyWith(color: c.textMuted),
                )
              : ZCard(
                  padding: EdgeInsetsDirectional.zero,
                  child: Column(
                    children: [
                      for (final e in items)
                        _HistoryRow(
                          item: e,
                          goal: g,
                          // m-6: a downgraded Free user reads a gold goal only.
                          onDelete:
                              g.isArchived ||
                                  e.kind != GoalEntryKind.manual ||
                                  (g.isGold && !goldUnlocked)
                              ? null
                              : () => _removeEntry(e),
                        ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = ZColors.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(label, style: ZType.body.copyWith(color: c.textMuted)),
        ),
        AmountText(value, style: ZType.titleSmall.copyWith(color: c.text)),
      ],
    );
  }
}

class _HistoryRow extends ConsumerWidget {
  const _HistoryRow({required this.item, required this.goal, this.onDelete});

  final GoalHistoryItem item;
  final GoalView goal;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final f = GoalFmt.of(context, ref);
    final c = ZColors.of(context);
    final label = switch (item.kind) {
      GoalEntryKind.manual => l.moneyGoalDetailEntryManual,
      GoalEntryKind.transaction => l.moneyGoalDetailEntryTxn,
      GoalEntryKind.withdraw => l.moneyGoalDetailEntryWithdraw,
    };
    final sign = item.kind == GoalEntryKind.withdraw ? '-' : '+';
    final amount = '$sign${f.amountOf(goal, item.minor)}';
    final open = ref.read(goalTransactionOpenerProvider);
    final txn = item.txnId;
    final tappable = txn != null && open != null;
    final row = Semantics(
      container: true,
      button: tappable,
      label: a11yAmounts(l, '$label, ${f.dayMonth(item.date)}, $amount'),
      excludeSemantics: true,
      customSemanticsActions: onDelete == null
          ? null
          : {CustomSemanticsAction(label: l.moneyGoalFormDelete): onDelete!},
      child: InkWell(
        onTap: tappable ? () => open(context, txn) : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: ZSpacing.lg,
              vertical: ZSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: ZType.body.copyWith(color: c.text),
                      ),
                      Text(
                        f.dayMonth(item.date),
                        style: ZType.bodySmall.copyWith(color: c.textMuted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: ZSpacing.sm),
                AmountText(
                  amount,
                  style: ZType.titleSmall.copyWith(color: c.text),
                ),
                if (tappable)
                  Icon(Icons.chevron_right, size: 20, color: c.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
    if (onDelete == null) return row;
    return Dismissible(
      key: ValueKey('entry-${item.id}'),
      direction: DismissDirection.horizontal,
      background: ColoredBox(color: c.surfaceAlt),
      confirmDismiss: (_) async {
        onDelete!();
        return false;
      },
      child: row,
    );
  }
}
