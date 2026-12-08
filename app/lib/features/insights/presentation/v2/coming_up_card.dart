// T-209 (CHARTS-V2): "Coming up": the next three subscriptions, bills and
// instalments with "in N days" and the amount. Free. Hidden when nothing is
// due (and while it loads or fails: a missing nice-to-have is not an error).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/date_format.dart';
import '../../../../core/l10n/digits_mode.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/l10n/locale_providers.dart';
import '../../../../core/theme/z_tokens.dart';
import '../../../../core/ui/amount_semantics.dart';
import '../../../budget/application/budget_providers.dart' show todayProvider;
import '../../../forecast/domain/gate.dart';
import '../../../forecast/presentation/forecast_screen.dart';
import '../../domain/overview_models.dart';
import '../charts/chart_format.dart';
import 'overview_providers.dart';
import 'v2_card.dart';
import 'v2_format.dart';

class ComingUpCard extends ConsumerWidget {
  const ComingUpCard({super.key, required this.code});
  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final today = ref.watch(todayProvider);
    final dues = ref.watch(upcomingDuesProvider(code)).value;
    if (dues == null) return const SizedBox.shrink();
    final next = nextDues(dues, today);
    if (next.isEmpty) return const SizedBox.shrink();
    return V2Card(
      title: l.insightsV2UpTitle,
      child: Column(
        children: [
          for (final d in next) _Row(due: d, days: d.date.difference(today)),
          // T-389: S-26 entry point; hidden when the forecast is switched off.
          if (ForecastGate.enabled) _ForecastLink(code: code),
        ],
      ),
    );
  }
}

class _Row extends ConsumerWidget {
  const _Row({required this.due, required this.days});
  final UpcomingDue due;
  final int days;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    // Overdue wording and rule as S-26 and Bills (T-427).
    final when = due.overdue
        ? l.insightsForecastOverdue(
            ZDateFormat.dayMonth(
              DateTime(due.date.year, due.date.month, due.date.day),
              lang,
              ref.watch(digitsModeProvider(lang)),
            ),
          )
        : l.insightsV2UpIn(days, v2Digits(ref, context, days));
    final amount = chartMoney(ref, context, due.amount);
    return Semantics(
      label: a11yAmounts(l, l.insightsV2UpA11y(due.name, when, amount)),
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: ZSpacing.minTarget),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: c.accent,
                shape: BoxShape.circle,
              ),
              child: const SizedBox(width: 8, height: 8),
            ),
            const SizedBox(width: ZSpacing.md - 2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    due.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: ZType.bodySmall.copyWith(color: c.text),
                  ),
                  Text(when, style: ZType.caption.copyWith(color: c.textMuted)),
                ],
              ),
            ),
            const SizedBox(width: ZSpacing.sm),
            Text(
              isolate(amount),
              style: ZType.bodySmall.copyWith(
                color: c.text,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// T-389: the link row at the foot of the card (UX §11.2).
class _ForecastLink extends StatelessWidget {
  const _ForecastLink({required this.code});
  final String code;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    return Semantics(
      button: true,
      label: '${l.insightsForecastTitle}: ${l.insightsForecastLinkRow}',
      excludeSemantics: true,
      child: InkWell(
        key: const ValueKey('forecast-link'),
        onTap: () => openForecast(context, code: code),
        borderRadius: BorderRadius.circular(ZRadius.sm),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: ZSpacing.minTarget),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l.insightsForecastTitle,
                  style: ZType.label.copyWith(
                    color: c.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(Icons.chevron_right, color: c.primary),
            ],
          ),
        ),
      ),
    );
  }
}
