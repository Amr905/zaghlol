// T-391 (D-104, UX §11.2): the Fees radar card on the Overview, after
// "Coming up". The period's fee total in the primary currency and the change
// against the previous period; a tap opens S-27. Hidden until a fee exists
// (and while it loads or fails: a missing nice-to-have is not an error). Not
// part of "All charts (12)".

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/z_tokens.dart';
import '../../../core/ui/amount_semantics.dart';
import '../../insights/presentation/charts/chart_format.dart';
import '../../insights/presentation/v2/v2_card.dart';
import '../../insights/presentation/v2/v2_format.dart';
import '../data/fees_providers.dart';
import 'fees_radar_screen.dart';

class FeesOverviewCard extends ConsumerWidget {
  const FeesOverviewCard({super.key, required this.code});
  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    if (ref.watch(anyFeeProvider(code)).value != true) {
      return const SizedBox.shrink();
    }
    final s = ref.watch(feesSummaryProvider(code)).value;
    if (s == null) return const SizedBox.shrink();
    final total = chartMoney(ref, context, s.total);
    final delta = s.deltaMinor;
    String? line;
    if (delta != null && delta != 0) {
      final amt = chartMoney(ref, context, Money(s.currency, delta.abs()));
      final prev = feesPrevName(context, ref);
      line = delta > 0
          ? l.insightsFeesDeltaMore(amt, prev)
          : l.insightsFeesDeltaLess(amt, prev);
    }
    return Semantics(
      button: true,
      label: a11yAmounts(l, l.insightsFeesCardA11y(total)),
      excludeSemantics: true,
      child: InkWell(
        key: const Key('fees-card'),
        borderRadius: BorderRadius.circular(ZRadius.card),
        onTap: () => openFeesRadar(context, currency: code),
        child: V2Card(
          title: l.insightsFeesTitle,
          child: s.isEmpty
              ? Text(
                  l.insightsFeesEmpty,
                  style: ZType.bodySmall.copyWith(color: c.textMuted),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isolate(total),
                      style: ZType.headline.copyWith(color: c.text),
                    ),
                    if (line != null)
                      Text(
                        isolate(line),
                        style: ZType.bodySmall.copyWith(color: c.textMuted),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}
