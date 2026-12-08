// T-104: Home contextual cards (mockup 25), rendered in the mascot banner slot
// (C-14). Payday / budget / backup suggestion (T-097), the one-time app-lock
// offer (FR-ONB-04) and the finish-setup prompt (FR-ONB-11). Nothing here
// blocks interaction; the bird ignores pointers.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/z_tokens.dart';
import '../../../../core/ui/z_button.dart';
import '../../../../core/ui/z_card.dart';
import '../../../accounts/data/account_review_providers.dart';
import '../../../accounts/presentation/review/account_review_entries.dart';
import '../../../accounts/presentation/review/account_review_screen.dart'
    show openAccountReview;
import '../../../mascot/presentation/zaghlol_avatar.dart';
import '../../../salary/application/salary_providers.dart'
    show paydayAutoProvider;
import '../../../salary/presentation/payday_auto_banner.dart';
import '../../../onboarding/application/contextual.dart';
import '../../../security/domain/app_lock_controller.dart';
import '../../application/home_cards.dart';
import 'home_setup_cards.dart';
import '../../../onboarding/application/setup_steps.dart';
import '../../../../core/ui/z_haptics.dart';

/// ICU select key; no biometric type API yet, so the generic phone-lock copy.
const String _lockMethod = 'other';

class HomeContextualCards extends ConsumerWidget {
  const HomeContextualCards({
    super.key,
    required this.hasTransactions,
    this.openSetBudget,
    this.openBackup,
    this.openFinishSetup,
    this.pinnedOnly = false,
  });

  /// True while the mascot banner fills the slot: only the pinned items
  /// (account-review tip, auto-payday banner) show; the prompt cards wait.
  final bool pinnedOnly;
  final bool hasTransactions;
  final VoidCallback? openSetBudget;
  final VoidCallback? openBackup;
  final VoidCallback? openFinishSetup;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loaded = ref.watch(homeCardsProvider(hasTransactions)).value;
    final autoPayday =
        ref.watch(paydayAutoProvider).value?.bannerPending ?? false;
    // T-311 (D-99): the account review tip stays while anything is pending.
    final review = ref.watch(pendingAccountReviewCountProvider) > 0;
    if (loaded == null && !review) return const SizedBox.shrink();
    final cards = loaded ?? const HomeCards();
    if (cards.isEmpty && !autoPayday && !review) {
      return const SizedBox.shrink();
    }
    final s = cards.suggestion;
    // T-430 (UX-D-09): at most two prompt cards at once, in this order:
    // suggestion (payday, budget, backup, goal), finish-setup, app-lock
    // offer. The account-review tip (D-99) and the auto-payday banner are
    // pinned outside the cap; the goal question follows finish-setup.
    final goalQ = s != null && s.kind == SetupSuggestionKind.goal;
    final prompts = <Widget>[
      if (s != null && !goalQ)
        SuggestionCard(
          key: const ValueKey('home-card-suggestion'),
          suggestion: s,
          openSetBudget: openSetBudget,
          openBackup: openBackup,
        ),
      if (cards.stepsLeft > 0)
        FinishSetupCard(
          key: const ValueKey('home-card-finish-setup'),
          steps: cards.steps,
          open: cards.openSteps,
          onOpenStep: (step) {
            if (step == SetupStep.cards) {
              unawaited(openAccountReview(context));
            } else if (step == SetupStep.lock) {
              unawaited(_enableLock(context, ref));
            } else {
              openFinishSetup?.call();
            }
          },
        ),
      if (goalQ) const GoalQuestionCard(key: ValueKey('home-card-suggestion')),
      if (cards.offerAppLock)
        const AppLockOfferCard(key: ValueKey('home-card-app-lock')),
    ].take(2).toList();
    if (pinnedOnly) prompts.clear();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: ZSpacing.md),
        if (autoPayday) ...[
          const PaydayAutoBanner(),
          if (prompts.isNotEmpty || review) const SizedBox(height: ZSpacing.md),
        ],
        if (review) ...[
          const AccountReviewHomeTip(),
          if (prompts.isNotEmpty) const SizedBox(height: ZSpacing.md),
        ],
        for (var i = 0; i < prompts.length; i++) ...[
          if (i > 0) const SizedBox(height: ZSpacing.md),
          prompts[i],
        ],
      ],
    );
  }
}

class SuggestionCard extends ConsumerWidget {
  const SuggestionCard({
    super.key,
    required this.suggestion,
    this.openSetBudget,
    this.openBackup,
  });

  final SetupSuggestion suggestion;
  final VoidCallback? openSetBudget;
  final VoidCallback? openBackup;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final actions = ref.read(homeCardActionsProvider);
    final kind = suggestion.kind;
    final String message;
    final String yes;
    final Future<void> Function() onYes;
    switch (kind) {
      case SetupSuggestionKind.budget:
        message = l.homePromptBudget;
        yes = l.homePromptBudgetYes;
        onYes = () async {
          await actions.handle(kind);
          openSetBudget?.call();
        };
      case SetupSuggestionKind.goal:
        return const SizedBox.shrink();
      case SetupSuggestionKind.backup:
        message = l.homePromptBackup;
        yes = l.homePromptBackupYes;
        onYes = () async {
          await actions.handle(kind);
          openBackup?.call();
        };
    }
    return ZCard(
      color: c.warningBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  message,
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: c.text),
                ),
              ),
              const SizedBox(width: ZSpacing.sm),
              const ExcludeSemantics(
                child: ZaghlolAvatar(moment: ZaghlolMoment.detective, size: 64),
              ),
            ],
          ),
          const SizedBox(height: ZSpacing.md),
          Wrap(
            spacing: ZSpacing.sm,
            runSpacing: ZSpacing.sm,
            children: [
              ZButton(
                key: const ValueKey('suggestion-yes'),
                label: yes,
                onPressed: onYes,
              ),
              ZButton(
                key: const ValueKey('suggestion-no'),
                label: l.commonActionNo,
                variant: ZButtonVariant.secondary,
                onPressed: () => actions.handle(kind),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AppLockOfferCard extends ConsumerStatefulWidget {
  const AppLockOfferCard({super.key});

  @override
  ConsumerState<AppLockOfferCard> createState() => _AppLockOfferCardState();
}

class _AppLockOfferCardState extends ConsumerState<AppLockOfferCard> {
  bool _busy = false;
  String? _error;

  Future<void> _toggle(bool on) async {
    if (!on || _busy) return;
    final l = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    final r = await ref
        .read(homeCardActionsProvider)
        .enableAppLock(l.appLockReason);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = switch (r) {
        EnableLockResult.notSecure => l.appLockUnavailable,
        EnableLockResult.failed => l.appLockFailed,
        _ => null,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final t = Theme.of(context).textTheme;
    final title = l.homePromptAppLockTitle(_lockMethod);
    return ZCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: c.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: SizedBox.square(
                  dimension: ZSpacing.minTarget,
                  child: Icon(Icons.lock_outline, color: c.onPrimaryContainer),
                ),
              ),
              const SizedBox(width: ZSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: t.titleMedium?.copyWith(color: c.text)),
                    Text(
                      l.homePromptAppLockSub,
                      style: t.bodyMedium?.copyWith(color: c.textMuted),
                    ),
                  ],
                ),
              ),
              Semantics(
                label: title,
                child: Switch(
                  key: const ValueKey('app-lock-switch'),
                  value: false,
                  onChanged: ZHaptics.onToggle(_busy ? null : _toggle),
                ),
              ),
            ],
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(top: ZSpacing.sm),
              child: Text(
                _error!,
                key: const ValueKey('app-lock-error'),
                style: t.bodyMedium?.copyWith(color: c.warningText),
              ),
            ),
        ],
      ),
    );
  }
}

Future<void> _enableLock(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  final r = await ref
      .read(homeCardActionsProvider)
      .enableAppLock(l.appLockReason);
  final msg = switch (r) {
    EnableLockResult.notSecure => l.appLockUnavailable,
    EnableLockResult.failed => l.appLockFailed,
    _ => null,
  };
  if (msg != null) messenger?.showSnackBar(SnackBar(content: Text(msg)));
}
