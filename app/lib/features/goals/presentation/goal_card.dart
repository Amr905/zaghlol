// T-387: C-37 goal card (compact row for S-40, card for S-47, ring for S-48)
// and the status chip. Never red: behind is apricot, date passed is neutral.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/z_tokens.dart';
import '../../../core/ui/amount_semantics.dart';
import 'goal_fmt.dart';
import 'goal_view.dart';

/// The one support line under a goal's bar, or null when there is none.
String? goalSupportLine(GoalFmt f, GoalView g) {
  if (!g.counted) return f.l.moneyGoalNotCounted;
  if (g.isGold) return f.l.moneyGoalsGoldNote;
  final months = g.monthsLeft;
  final needed = g.needed;
  if (g.standing == GoalStanding.behind && g.catchUp != null) {
    return f.l.moneyGoalsItemCatchUp(f.moneyOf(g, g.catchUp!));
  }
  if (months != null && needed != null && g.standing == GoalStanding.onTrack) {
    return f.l.moneyGoalsItemLeft(
      months,
      f.moneyOf(g, needed),
      f.count(months),
    );
  }
  return null;
}

String? goalStandingLabel(GoalFmt f, GoalStanding s) => switch (s) {
  GoalStanding.none => null,
  GoalStanding.onTrack => f.l.moneyGoalsStatusOnTrack,
  GoalStanding.behind => f.l.moneyGoalsStatusBehind,
  GoalStanding.reached => f.l.moneyGoalsStatusReached,
  GoalStanding.datePassed => f.l.moneyGoalsStatusDatePassed,
};

class GoalStatusChip extends StatelessWidget {
  const GoalStatusChip({
    super.key,
    required this.standing,
    required this.label,
  });

  final GoalStanding standing;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = ZColors.of(context);
    final (bg, fg) = switch (standing) {
      GoalStanding.behind => (c.warningBg, c.warningText),
      GoalStanding.datePassed => (c.surfaceAlt, c.textMuted),
      _ => (c.primaryContainer, c.onPrimaryContainer),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(ZRadius.pill),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: ZSpacing.md,
          vertical: ZSpacing.xs,
        ),
        child: Text(label, style: ZType.caption.copyWith(color: fg)),
      ),
    );
  }
}

/// The progress bar: fills from the start edge, so it mirrors in RTL.
class GoalBar extends StatelessWidget {
  const GoalBar({super.key, required this.fraction, required this.behind});

  final double fraction;
  final bool behind;

  @override
  Widget build(BuildContext context) {
    final c = ZColors.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(ZRadius.pill),
      child: SizedBox(
        height: 8,
        child: ColoredBox(
          color: c.surfaceAlt,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FractionallySizedBox(
              widthFactor: fraction.clamp(0.0, 1.0),
              heightFactor: 1,
              child: ColoredBox(color: behind ? c.accent : c.primary),
            ),
          ),
        ),
      ),
    );
  }
}

class GoalIconTile extends StatelessWidget {
  const GoalIconTile({super.key, required this.icon, this.size = 44});

  final String icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = ZColors.of(context);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: c.primaryContainer,
          borderRadius: BorderRadius.circular(ZRadius.md),
        ),
        child: Icon(
          goalIconData(icon),
          color: c.onPrimaryContainer,
          size: size / 2,
        ),
      ),
    );
  }
}

class GoalCard extends ConsumerWidget {
  const GoalCard({
    super.key,
    required this.goal,
    this.onTap,
    this.onLongPress,
    this.compact = false,
  });

  final GoalView goal;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final f = GoalFmt.of(context, ref);
    final c = ZColors.of(context);
    final g = goal;
    final hasTarget = g.target != null;
    final of = hasTarget
        ? f.l.moneyGoalsItemOf(f.amountOf(g, g.saved), f.amountOf(g, g.target!))
        : f.amountOf(g, g.saved);
    final status = goalStandingLabel(f, g.standing);
    final support = compact ? null : goalSupportLine(f, g);
    final a11y = f.l.moneyGoalsItemA11y(
      g.row.name,
      f.amountOf(g, g.saved),
      hasTarget ? f.amountOf(g, g.target!) : f.amountOf(g, g.saved),
      f.percent(g.percent),
    );
    return Semantics(
      container: true,
      button: onTap != null,
      label: a11yAmounts(f.l, '$a11y${status == null ? '' : ', $status'}'),
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: ZSpacing.minTarget),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(ZSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    GoalIconTile(icon: g.row.icon),
                    const SizedBox(width: ZSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  g.row.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: ZType.titleSmall.copyWith(
                                    color: c.text,
                                  ),
                                ),
                              ),
                              if (g.isGold) ...[
                                const SizedBox(width: ZSpacing.sm),
                                _GoldBadge(label: f.l.commonGoldBadge),
                              ],
                            ],
                          ),
                          Text(
                            of,
                            style: ZType.bodySmall.copyWith(color: c.textMuted),
                          ),
                        ],
                      ),
                    ),
                    if (hasTarget)
                      Text(
                        f.percent(g.percent),
                        style: ZType.titleSmall.copyWith(color: c.text),
                      ),
                  ],
                ),
                if (hasTarget) ...[
                  const SizedBox(height: ZSpacing.md),
                  GoalBar(
                    fraction: g.fraction,
                    behind: g.standing == GoalStanding.behind,
                  ),
                ],
                if (!compact && (status != null || support != null)) ...[
                  const SizedBox(height: ZSpacing.md),
                  Wrap(
                    spacing: ZSpacing.md,
                    runSpacing: ZSpacing.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (status != null)
                        GoalStatusChip(standing: g.standing, label: status),
                      if (support != null)
                        Text(
                          support,
                          style: ZType.bodySmall.copyWith(color: c.textMuted),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GoldBadge extends StatelessWidget {
  const _GoldBadge({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = ZColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.warningBg,
        borderRadius: BorderRadius.circular(ZRadius.pill),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: ZSpacing.sm,
          vertical: 2,
        ),
        child: Text(label, style: ZType.caption.copyWith(color: c.warningText)),
      ),
    );
  }
}

/// S-48's large variant: a ring with the percentage in the middle.
class GoalRing extends StatelessWidget {
  const GoalRing({super.key, required this.goal, required this.percentText});

  final GoalView goal;
  final String percentText;

  @override
  Widget build(BuildContext context) {
    final c = ZColors.of(context);
    return ExcludeSemantics(
      child: SizedBox(
        width: 148,
        height: 148,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox.expand(
              child: CircularProgressIndicator(
                value: goal.fraction,
                strokeWidth: 12,
                strokeCap: StrokeCap.round,
                backgroundColor: c.surfaceAlt,
                color: goal.standing == GoalStanding.behind
                    ? c.accent
                    : c.primary,
              ),
            ),
            Text(percentText, style: ZType.headline.copyWith(color: c.text)),
          ],
        ),
      ),
    );
  }
}
