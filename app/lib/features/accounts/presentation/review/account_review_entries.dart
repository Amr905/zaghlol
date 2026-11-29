// T-311 (D-99): where the review is offered after the import. The Money tab
// banner and the Home tip stay until every item is reviewed; the scan results
// screen offers it once, right after the first inbox scan. All three read the
// same pending count and vanish at zero.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/l10n/locale_providers.dart';
import '../../../../core/theme/z_tokens.dart';
import '../../../../core/ui/z_banner.dart';
import '../../../../core/ui/z_button.dart';
import '../../../../core/ui/z_card.dart';
import '../../../mascot/presentation/zaghlol_avatar.dart';
import '../../data/account_review_providers.dart';
import 'account_review_screen.dart';

/// Money tab: "N accounts need a review" with a Review action.
class AccountReviewBanner extends ConsumerWidget {
  const AccountReviewBanner({super.key, this.onOpen});

  /// Defaults to opening the review screen.
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(pendingAccountReviewCountProvider);
    if (n == 0) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final digits = ref.watch(digitsModeProvider(lang));
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: ZSpacing.lg),
      child: ZBanner(
        key: const ValueKey('money-review-banner'),
        message: l.accountReviewBanner(n, digits.render('$n')),
        tone: ZBannerTone.warning,
        actionLabel: l.accountReviewBannerAction,
        onAction: onOpen ?? () => unawaited(openAccountReview(context)),
      ),
    );
  }
}

/// Home: one tip card while anything is pending.
class AccountReviewHomeTip extends ConsumerWidget {
  const AccountReviewHomeTip({super.key, this.onOpen});

  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(pendingAccountReviewCountProvider);
    if (n == 0) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: ZSpacing.md),
      child: ZCard(
        key: const ValueKey('home-review-tip'),
        color: c.warningBg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    l.accountReviewHomeTip,
                    style: Theme.of(context).textTheme.bodyLarge
                        ?.copyWith(color: c.text),
                  ),
                ),
                const SizedBox(width: ZSpacing.sm),
                const ExcludeSemantics(
                  child: IgnorePointer(
                    child: ZaghlolAvatar(
                      moment: ZaghlolMoment.detective,
                      size: 56,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: ZSpacing.md),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ZButton(
                key: const ValueKey('home-review-tip-open'),
                label: l.accountReviewBannerAction,
                onPressed:
                    onOpen ?? () => unawaited(openAccountReview(context)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
