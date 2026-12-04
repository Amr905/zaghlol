// T-387: S-47 Savings goals (الحصّالة). Every goal, how much is saved and
// whether it is on track. Totals are per currency or unit, never summed.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/z_tokens.dart';
import '../../../core/ui/z_components.dart';
import '../../../core/ui/z_empty_state.dart';
import '../../../core/ui/z_hide_amounts_button.dart';
import '../../mascot/presentation/zaghlol_avatar.dart';
import '../data/goals_providers.dart';
import 'goal_card.dart';
import 'goal_fmt.dart';
import 'goal_form_sheet.dart';
import 'goal_view.dart';
import 'goals_navigation.dart';
import 'goals_ui_providers.dart';

class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({super.key});

  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  bool _showArchived = false;

  Future<void> _new() async {
    final id = await showGoalFormSheet(context);
    if (id != null && id != 'archived' && id != 'deleted' && mounted) {
      await openGoalDetail(context, id);
    }
  }

  Future<void> _longPress(GoalView g) async {
    final l = AppLocalizations.of(context);
    final action = await showZSheet<String>(
      context: context,
      title: g.row.name,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            minTileHeight: ZSpacing.minTarget,
            title: Text(l.moneyGoalFormArchive),
            onTap: () => Navigator.of(ctx).pop('archive'),
          ),
        ],
      ),
    );
    if (action != 'archive' || !mounted) return;
    try {
      final repo = await ref.read(goalsRepositoryProvider.future);
      await repo.archive(g.id);
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.moneyGoalDetailFailed)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final goals = ref.watch(goalsOverviewProvider);
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: ListView(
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
                      l.moneyGoalsTitle,
                      style: ZType.titleSmall.copyWith(color: c.text),
                    ),
                  ),
                ),
                IconButton(
                  key: const Key('goals-add'),
                  tooltip: l.moneyGoalsNew,
                  onPressed: _new,
                  icon: const Icon(Icons.add_rounded),
                ),
                PopupMenuButton<bool>(
                  key: const Key('goals-menu'),
                  tooltip: l.commonActionMoreA11y,
                  onSelected: (v) => setState(() => _showArchived = v),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: !_showArchived,
                      child: Text(l.moneyGoalsArchived),
                    ),
                  ],
                ),
                const ZHideAmountsButton(),
              ],
            ),
            const SizedBox(height: ZSpacing.lg),
            ...goals.when(
              loading: () => [const _Skeleton()],
              error: (_, _) => [
                ZBanner(
                  message: l.commonErrorLoadFailed,
                  tone: ZBannerTone.warning,
                  actionLabel: l.commonActionTryAgain,
                  onAction: () => ref.invalidate(goalsOverviewProvider),
                ),
              ],
              data: (list) => list.isEmpty && !_showArchived
                  ? [
                      ZEmptyState(
                        title: l.moneyGoalsEmptyTitle,
                        body: l.moneyGoalsEmptyBody,
                        actionLabel: l.moneyGoalsNew,
                        onAction: _new,
                      ),
                    ]
                  : _populated(list),
            ),
            if (_showArchived) ..._archived(),
          ],
        ),
      ),
    );
  }

  List<Widget> _archived() {
    final archived = ref.watch(archivedGoalsProvider);
    final l = AppLocalizations.of(context);
    return [
      const SizedBox(height: ZSpacing.lg),
      Semantics(
        header: true,
        child: Text(l.moneyGoalsArchived, style: ZType.titleSmall),
      ),
      const SizedBox(height: ZSpacing.sm),
      ...archived.when(
        loading: () => [const SizedBox(height: ZSpacing.xl)],
        error: (_, _) => [
          ZBanner(message: l.commonErrorLoadFailed, tone: ZBannerTone.warning),
        ],
        data: (list) => [
          ZCard(
            padding: EdgeInsetsDirectional.zero,
            child: Column(
              children: [
                for (final g in list)
                  GoalCard(
                    goal: g,
                    onTap: () => unawaitedOpenGoal(context, g.id),
                  ),
              ],
            ),
          ),
        ],
      ),
    ];
  }

  List<Widget> _populated(List<GoalView> list) {
    final f = GoalFmt.of(context, ref);
    final c = ZColors.of(context);
    final l = f.l;
    final hasReserve = list.any(
      (g) => !g.isGold && g.row.reserve == 1 && g.row.plannedMinor > 0,
    );
    return [
      if (list.isNotEmpty) _Totals(goals: list),
      if (list.isNotEmpty) ..._mascot(list, f),
      if (list.isNotEmpty) ...[
        const SizedBox(height: ZSpacing.lg),
        ZCard(
          padding: EdgeInsetsDirectional.zero,
          child: Column(
            children: [
              for (var i = 0; i < list.length; i++) ...[
                if (i > 0) Divider(height: 1, thickness: 1, color: c.outline),
                GoalCard(
                  goal: list[i],
                  onTap: () => unawaitedOpenGoal(context, list[i].id),
                  onLongPress: () => _longPress(list[i]),
                ),
                if (list[i].standing == GoalStanding.reached)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: ZSpacing.lg,
                      end: ZSpacing.lg,
                      bottom: ZSpacing.sm,
                    ),
                    child: Row(
                      children: [
                        TextButton(
                          onPressed: () => _archiveGoal(list[i]),
                          child: Text(l.moneyGoalFormArchive),
                        ),
                        TextButton(
                          onPressed: () =>
                              unawaitedOpenGoal(context, list[i].id),
                          child: Text(l.moneyGoalsKeepSaving),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
      if (hasReserve) ...[
        const SizedBox(height: ZSpacing.lg),
        Text(
          l.moneyGoalsFooter,
          style: ZType.bodySmall.copyWith(color: c.textMuted),
        ),
      ],
    ];
  }

  Future<void> _archiveGoal(GoalView g) async {
    final repo = await ref.read(goalsRepositoryProvider.future);
    try {
      await repo.archive(g.id);
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).moneyGoalDetailFailed),
        ),
      );
    }
  }

  /// Captain Zaghlol: a goal that is behind first, else the closest date.
  List<Widget> _mascot(List<GoalView> list, GoalFmt f) {
    GoalView? behind;
    GoalView? closest;
    for (final g in list) {
      if (g.standing == GoalStanding.behind && g.catchUp != null) {
        behind ??= g;
      }
      if (g.standing == GoalStanding.onTrack && g.monthsLeft != null) {
        if (closest == null || g.monthsLeft! < closest.monthsLeft!) closest = g;
      }
    }
    final String? message;
    final ZaghlolMoment moment;
    if (behind != null) {
      message = f.l.mascotGoalBehind(
        behind.row.name,
        f.amountOf(behind, behind.catchUp!),
      );
      moment = ZaghlolMoment.tourGuide;
    } else if (closest != null) {
      message = f.l.mascotGoalOnTrack(
        closest.monthsLeft!,
        closest.row.name,
        f.count(closest.monthsLeft!),
      );
      moment = ZaghlolMoment.proud;
    } else {
      return const [];
    }
    return [
      const SizedBox(height: ZSpacing.lg),
      maskedSemantics(
        f.l,
        message,
        ZMascotBubble(message: message, moment: moment),
      ),
    ];
  }
}

/// Saved so far, one line per currency and per gold karat; chips for the
/// total planned each payday.
class _Totals extends ConsumerWidget {
  const _Totals({required this.goals});

  final List<GoalView> goals;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final f = GoalFmt.of(context, ref);
    final c = ZColors.of(context);
    final money = <Currency, int>{};
    final planned = <Currency, int>{};
    final gold = <int, int>{};
    for (final g in goals) {
      if (g.isGold) {
        gold[g.row.karat ?? 21] = (gold[g.row.karat ?? 21] ?? 0) + g.saved;
      } else {
        money[g.currency!] = (money[g.currency!] ?? 0) + g.saved;
        if (g.row.reserve == 1 && g.row.plannedMinor > 0 && !g.isLinked) {
          planned[g.currency!] =
              (planned[g.currency!] ?? 0) + g.row.plannedMinor;
        }
      }
    }
    return ZCard(
      padding: const EdgeInsetsDirectional.all(ZSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            f.l.moneyGoalsTotal,
            style: ZType.bodySmall.copyWith(color: c.textMuted),
          ),
          for (final e in money.entries)
            ZMoneyText(
              text: f.money(Money(e.key, e.value)),
              size: ZMoneySize.display,
            ),
          if (money.isEmpty && gold.isNotEmpty)
            Text(
              f.l.moneyGoalsGoldNote,
              style: ZType.bodySmall.copyWith(color: c.textMuted),
            ),
          const SizedBox(height: ZSpacing.sm),
          Wrap(
            spacing: ZSpacing.sm,
            runSpacing: ZSpacing.sm,
            children: [
              for (final e in gold.entries)
                maskedSemantics(
                  f.l,
                  goldKaratText(f, e),
                  ZChip(label: goldKaratText(f, e)),
                ),
              for (final e in planned.entries)
                maskedSemantics(
                  f.l,
                  f.l.moneyGoalsPerPayday(f.money(Money(e.key, e.value))),
                  ZChip(
                    label: f.l.moneyGoalsPerPayday(
                      f.money(Money(e.key, e.value)),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    final c = ZColors.of(context);
    return Column(
      key: const Key('goals-loading'),
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: ZSpacing.md),
            child: Container(
              height: 96,
              decoration: BoxDecoration(
                color: c.surfaceAlt,
                borderRadius: BorderRadius.circular(ZRadius.card),
              ),
            ),
          ),
      ],
    );
  }
}

/// One gold line: badge, karat and grams (shared with the S-40 block).
String goldKaratText(GoalFmt f, MapEntry<int, int> e) =>
    '${f.l.commonGoldBadge} ${f.l.moneyGoalFormKarat(f.digits.render('${e.key}'))} · ${f.grams(e.value)}';
