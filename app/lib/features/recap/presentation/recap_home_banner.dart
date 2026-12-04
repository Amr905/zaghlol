// T-395 (S-28 entry point): the one-time mascot banner on Home. It shows in
// the first three days of a new cycle while the recap of the cycle just ended
// has not been opened. Opening the recap or closing the banner marks it seen,
// so it never comes back (a dismissed recap stays in the Trends list). It
// hides itself while loading, on error and when there is no such recap, so
// Home is unchanged for a user without one.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/z_tokens.dart';
import '../../budget/application/budget_providers.dart' show todayProvider;
import '../../mascot/presentation/zaghlol_avatar.dart';
import '../application/recap_view_providers.dart';
import 'recap_card_text.dart';
import 'recap_open.dart';

/// Days of the new cycle in which the banner shows.
const int recapBannerDays = 3;

/// The period the banner is for on [today], or null.
RecapPeriod? recapBannerPeriod(List<RecapPeriod> periods, CivilDate today) {
  for (final p in periods) {
    // Opened or dismissed once (the primary currency's recap opens first).
    if (p.entries.first.seen) continue;
    final next = p.entries.first.payload.cycleEnd.plusDays(1);
    final age = today.difference(next);
    if (age >= 0 && age < recapBannerDays) return p;
  }
  return null;
}

class HomeRecapBanner extends ConsumerWidget {
  const HomeRecapBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final periods = ref.watch(recapPeriodsProvider).value;
    if (periods == null || periods.isEmpty) return const SizedBox.shrink();
    final period = recapBannerPeriod(periods, ref.watch(todayProvider));
    if (period == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final month = recapMonthName(period.periodStart, lang);
    final message = l.notificationsAlertRecapReady(month);
    final good = recapToneOf(period.entries.first) == RecapTone.good;
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: ZSpacing.md),
      child: Semantics(
        container: true,
        label: message,
        child: Container(
          key: const ValueKey('home-recap-banner'),
          padding: const EdgeInsetsDirectional.fromSTEB(
            ZSpacing.md,
            ZSpacing.sm,
            ZSpacing.xs,
            ZSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: c.zaghlolBg,
            borderRadius: BorderRadius.circular(ZRadius.card),
          ),
          child: Row(
            children: [
              ZaghlolAvatar(
                moment: good ? ZaghlolMoment.proud : ZaghlolMoment.tourGuide,
                size: 44,
              ),
              const SizedBox(width: ZSpacing.md),
              Expanded(
                child: Text(
                  message,
                  style: ZType.body.copyWith(color: c.zaghlolText),
                ),
              ),
              TextButton(
                key: const ValueKey('home-recap-open'),
                style: TextButton.styleFrom(
                  foregroundColor: c.zaghlolText,
                  minimumSize: const Size(
                    ZSpacing.minTarget,
                    ZSpacing.minTarget,
                  ),
                ),
                onPressed: () => openRecap(context, period: period.periodStart),
                child: Text(l.insightsRecapBannerAction),
              ),
              IconButton(
                key: const ValueKey('home-recap-dismiss'),
                tooltip: l.insightsRecapBannerDismissA11y,
                constraints: const BoxConstraints(
                  minWidth: ZSpacing.minTarget,
                  minHeight: ZSpacing.minTarget,
                ),
                icon: Icon(Icons.close, color: c.zaghlolText),
                onPressed: () async {
                  for (final e in period.entries) {
                    await markRecapSeen(ref, e);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
