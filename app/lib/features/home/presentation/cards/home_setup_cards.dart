// T-396 (FR-ONB-13/14, D-107): the finish-setup checklist card (C-41) and the
// one-time goal question. Nothing here blocks Home; the bird ignores pointers.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/z_tokens.dart';
import '../../../../core/ui/z_button.dart';
import '../../../../core/ui/z_card.dart';
import '../../../goals/presentation/goal_form_sheet.dart';
import '../../../mascot/presentation/zaghlol_avatar.dart';
import '../../../onboarding/application/contextual.dart';
import '../../../onboarding/application/setup_steps.dart';
import '../../application/home_cards.dart';
import '../home_format.dart';

String _stepLabel(AppLocalizations l, SetupStep s) => switch (s) {
  SetupStep.sms => l.homeSetupSms,
  SetupStep.notifications => l.homeSetupNotifications,
  SetupStep.shortcuts => l.homeSetupShortcuts,
  SetupStep.cards => l.homeSetupCards,
  SetupStep.lock => l.homeSetupLock,
};

String _stepAction(AppLocalizations l, SetupStep s) => switch (s) {
  SetupStep.cards => l.homeSetupReview,
  _ => l.homeSetupTurnOn,
};

/// C-41. [steps] is the platform's list, [open] the ones still to do.
class FinishSetupCard extends ConsumerWidget {
  const FinishSetupCard({
    super.key,
    required this.steps,
    required this.open,
    this.onOpenStep,
  });

  final List<SetupStep> steps;
  final List<SetupStep> open;

  /// Runs an open step (the Home view wires each one).
  final void Function(SetupStep step)? onOpenStep;

  Future<void> _dismiss(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final actions = ref.read(homeCardActionsProvider);
    await actions.dismissFinishSetup();
    messenger?.showSnackBar(
      SnackBar(
        content: Text(l.homeSetupDismissed),
        action: SnackBarAction(
          label: l.commonActionUndo,
          onPressed: () => unawaited(actions.undoDismissFinishSetup()),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final t = Theme.of(context).textTheme;
    final format = HomeFormat.of(context, ref);
    final total = steps.length;
    final done = total - open.length;
    final progress = l.homeSetupProgress(
      format.count(done),
      format.count(total),
    );
    return ZCard(
      key: const ValueKey('finish-setup-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const ExcludeSemantics(
                child: IgnorePointer(
                  child: ZaghlolAvatar(moment: ZaghlolMoment.proud, size: 44),
                ),
              ),
              const SizedBox(width: ZSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.homePromptFinishSetup,
                      style: t.titleMedium?.copyWith(color: c.text),
                    ),
                    Text(
                      progress,
                      key: const ValueKey('finish-setup-progress'),
                      style: t.bodyMedium?.copyWith(color: c.textMuted),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const ValueKey('finish-setup-dismiss'),
                tooltip: l.homeSetupDismissA11y,
                constraints: const BoxConstraints.tightFor(
                  width: ZSpacing.minTarget,
                  height: ZSpacing.minTarget,
                ),
                icon: Icon(Icons.close, color: c.textMuted),
                onPressed: () => unawaited(_dismiss(context, ref)),
              ),
            ],
          ),
          const SizedBox(height: ZSpacing.sm),
          Semantics(
            label: progress,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(ZRadius.pill),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : done / total,
                minHeight: 6,
                backgroundColor: c.surfaceSunk,
                color: c.primary,
              ),
            ),
          ),
          const SizedBox(height: ZSpacing.sm),
          for (final s in steps)
            _StepRow(
              key: ValueKey('finish-setup-step-${s.name}'),
              label: _stepLabel(l, s),
              action: _stepAction(l, s),
              done: !open.contains(s),
              onAction: () => onOpenStep?.call(s),
            ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    super.key,
    required this.label,
    required this.action,
    required this.done,
    required this.onAction,
  });

  final String label;
  final String action;
  final bool done;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final c = ZColors.of(context);
    final t = Theme.of(context).textTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: ZSpacing.minTarget),
      child: Semantics(
        container: true,
        child: Row(
          children: [
            ExcludeSemantics(
              child: Icon(
                done ? Icons.check_circle : Icons.radio_button_unchecked,
                color: done ? c.primary : c.textMuted,
              ),
            ),
            const SizedBox(width: ZSpacing.md),
            Expanded(
              child: Text(
                label,
                style: t.bodyLarge?.copyWith(
                  color: done ? c.textMuted : c.text,
                ),
              ),
            ),
            if (!done) ...[
              const SizedBox(width: ZSpacing.sm),
              ZButton(
                key: const ValueKey('finish-setup-action'),
                label: action,
                variant: ZButtonVariant.secondary,
                onPressed: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The ready choices; "other" opens S-49 with no name.
enum _GoalChoice {
  umrah('flight'),
  phone('phone'),
  wedding('wedding'),
  emergency('emergency'),
  other('savings');

  const _GoalChoice(this.icon);
  final String icon;

  String label(AppLocalizations l) => switch (this) {
    umrah => l.homeGoalQUmrah,
    phone => l.homeGoalQPhone,
    wedding => l.homeGoalQWedding,
    emergency => l.homeGoalQEmergency,
    other => l.homeGoalQOther,
  };

  String? name(AppLocalizations l) => this == other ? null : label(l);
}

/// The goal question: asked once. A choice or the dismiss marks it handled.
class GoalQuestionCard extends ConsumerWidget {
  const GoalQuestionCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final t = Theme.of(context).textTheme;
    final actions = ref.read(homeCardActionsProvider);
    return ZCard(
      key: const ValueKey('goal-question-card'),
      color: c.zaghlolBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const ExcludeSemantics(
                child: IgnorePointer(
                  child: ZaghlolAvatar(moment: ZaghlolMoment.saved, size: 56),
                ),
              ),
              const SizedBox(width: ZSpacing.md),
              Expanded(
                child: Text(
                  l.homeGoalQTitle,
                  style: t.titleMedium?.copyWith(color: c.zaghlolText),
                ),
              ),
              IconButton(
                key: const ValueKey('goal-question-dismiss'),
                tooltip: l.homeGoalQDismissA11y,
                constraints: const BoxConstraints.tightFor(
                  width: ZSpacing.minTarget,
                  height: ZSpacing.minTarget,
                ),
                icon: Icon(Icons.close, color: c.zaghlolText),
                onPressed: () =>
                    unawaited(actions.handle(SetupSuggestionKind.goal)),
              ),
            ],
          ),
          const SizedBox(height: ZSpacing.sm),
          Wrap(
            spacing: ZSpacing.sm,
            runSpacing: ZSpacing.sm,
            children: [
              for (final ch in _GoalChoice.values)
                ActionChip(
                  key: ValueKey(ch),
                  label: Text(ch.label(l)),
                  onPressed: () async {
                    await actions.handle(SetupSuggestionKind.goal);
                    if (!context.mounted) return;
                    unawaited(
                      showGoalFormSheet(
                        context,
                        prefillName: ch.name(l),
                        prefillIcon: ch.icon,
                      ),
                    );
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}
