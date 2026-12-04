// T-387: the savings goals block on S-40: total saved per currency or unit,
// the two goals closest to their date as compact rows, See all. With no goals:
// one row that starts one. It shows nothing while loading, on an error, or
// when goals are switched off, so it never blocks the Money tab.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/z_tokens.dart';
import '../../../core/ui/z_components.dart';
import '../data/goals_providers.dart';
import 'goal_card.dart';
import 'goal_fmt.dart';
import 'goal_form_sheet.dart';
import 'goals_navigation.dart';
import 'goals_screen.dart' show goldKaratText;
import 'goals_ui_providers.dart';

class GoalsBlock extends ConsumerWidget {
  const GoalsBlock({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(goalsEnabledProvider)) return const SizedBox.shrink();
    final goals = ref.watch(goalsOverviewProvider).value;
    if (goals == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final f = GoalFmt.of(context, ref);
    if (goals.isEmpty) {
      return Padding(
        padding: const EdgeInsetsDirectional.only(bottom: ZSpacing.xl),
        child: ZCard(
          key: const Key('goals-block-empty'),
          padding: EdgeInsetsDirectional.zero,
          onTap: () => showGoalFormSheet(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: ZSpacing.minTarget),
            child: Padding(
              padding: const EdgeInsetsDirectional.all(ZSpacing.lg),
              child: Row(
                children: [
                  Icon(Icons.savings_rounded, color: c.primary),
                  const SizedBox(width: ZSpacing.md),
                  Expanded(
                    child: Text(
                      l.moneyGoalsBlockStart,
                      style: ZType.body.copyWith(color: c.text),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    final money = <Currency, int>{};
    final gold = <int, int>{};
    for (final g in goals) {
      if (g.isGold) {
        gold[g.row.karat ?? 21] = (gold[g.row.karat ?? 21] ?? 0) + g.saved;
      } else {
        money[g.currency!] = (money[g.currency!] ?? 0) + g.saved;
      }
    }
    final next = [...goals]
      ..sort((a, b) {
        final da = a.targetDate;
        final db = b.targetDate;
        if (da == null && db == null) return 0;
        if (da == null) return 1;
        if (db == null) return -1;
        return da.compareTo(db);
      });
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: ZSpacing.xl),
      child: ZCard(
        key: const Key('goals-block'),
        padding: EdgeInsetsDirectional.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                ZSpacing.lg,
                ZSpacing.lg,
                ZSpacing.lg,
                ZSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l.moneyGoalsTitle,
                      style: ZType.titleSmall.copyWith(color: c.text),
                    ),
                  ),
                  for (final e in money.entries)
                    ZMoneyText(
                      text: f.money(Money(e.key, e.value)),
                      size: ZMoneySize.title,
                    ),
                  for (final e in gold.entries)
                    AmountText(
                      goldKaratText(f, e),
                      style: ZType.body.copyWith(color: c.textMuted),
                    ),
                ],
              ),
            ),
            for (final g in next.take(2))
              GoalCard(
                goal: g,
                compact: true,
                onTap: () => unawaitedOpenGoal(context, g.id),
              ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                key: const Key('goals-see-all'),
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, ZSpacing.minTarget),
                ),
                onPressed: () => openGoals(context),
                child: Text(l.moneyGoalsSeeAll),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
