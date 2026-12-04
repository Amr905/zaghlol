// T-395 (S-20 row, S-28 list): the last 12 recaps, newest first, and the
// "Monthly recaps" row under the Trends charts. The row exists only once a
// recap does, so Trends is unchanged for a user without one.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/z_tokens.dart';
import '../../../core/ui/z_button.dart';
import '../../../core/ui/z_card.dart';
import '../application/recap_view_providers.dart';
import 'recap_card_text.dart';
import 'recap_open.dart';

/// "Monthly recaps" under the Trends charts; nothing while there is none.
class RecapsRow extends ConsumerWidget {
  const RecapsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final periods = ref.watch(recapPeriodsProvider).value;
    if (periods == null || periods.isEmpty) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: ZSpacing.md),
      child: ZCard(
        padding: EdgeInsets.zero,
        child: ListTile(
          key: const ValueKey('recaps-row'),
          minTileHeight: ZSpacing.minTarget,
          leading: Icon(Icons.auto_stories_outlined, color: c.primary),
          title: Text(
            l.insightsRecapsRow,
            style: ZType.titleSmall.copyWith(color: c.text),
          ),
          trailing: Icon(
            Directionality.of(context) == TextDirection.rtl
                ? Icons.chevron_left
                : Icons.chevron_right,
            color: c.textMuted,
          ),
          onTap: () => openRecapList(context),
        ),
      ),
    );
  }
}

class RecapListScreen extends ConsumerWidget {
  const RecapListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final periods = ref.watch(recapPeriodsProvider);
    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(title: Text(l.insightsRecapsRow)),
      body: periods.when(
        skipLoadingOnReload: true,
        loading: () => Center(
          child: Semantics(
            label: l.shareStudioRendering,
            child: const CircularProgressIndicator(),
          ),
        ),
        error: (_, _) => Center(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(ZSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l.commonErrorLoadFailed, textAlign: TextAlign.center),
                const SizedBox(height: ZSpacing.lg),
                ZButton(
                  label: l.commonActionTryAgain,
                  onPressed: () => ref.invalidate(recapPeriodsProvider),
                ),
              ],
            ),
          ),
        ),
        data: (list) {
          if (list.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(ZSpacing.xl),
                child: Text(
                  l.insightsRecapsEmpty,
                  textAlign: TextAlign.center,
                  style: ZType.body.copyWith(color: c.textMuted),
                ),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsetsDirectional.all(ZSpacing.screen),
            children: [
              for (final p in list)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    bottom: ZSpacing.sm,
                  ),
                  child: ZCard(
                    padding: EdgeInsets.zero,
                    child: ListTile(
                      key: ValueKey('recap-${p.periodStart}'),
                      minTileHeight: ZSpacing.minTarget,
                      title: Text(
                        l.insightsRecapTitle(
                          recapMonthName(p.periodStart, lang),
                        ),
                        style: ZType.titleSmall.copyWith(color: c.text),
                      ),
                      subtitle: Text(
                        [for (final e in p.entries) e.currency.code]
                            .join(' · '),
                      ),
                      trailing: p.seen
                          ? null
                          : Chip(label: Text(l.insightsRecapsNew)),
                      onTap: () => openRecap(context, period: p.periodStart),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
