// T-417 (CHARTS-PLUS C-44, FR-CHT-21): the question chips under a chart on S-21.
// Shown only with the charts-plus gate on, only while the chart is ready, and
// only when at least one chip can answer for the chart's period. A tap opens
// Ask over the chart; the question is answered on the phone (never online).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart' show PaceState;

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/z_tokens.dart';
import '../../../../core/ui/z_haptics.dart';
import '../../../ask/data/ask_providers.dart';
import '../../../ask/domain/chart_ask_chips.dart';
import '../../../ask/presentation/ask_chat_controller.dart';
import '../../../ask/presentation/ask_route.dart';
import '../../data/chart_providers.dart' show chartsPlusEnabledProvider;
import '../../domain/chart_models.dart';
import 'compare/compare_section.dart' show CompareGateState, compareGateOf;
import 'chart_period_text.dart';
import 'charts_providers.dart';

/// Whether [chart]'s own provider holds a drawn chart (not loading, error or
/// not enough data).
bool _ready(WidgetRef ref, ChartId chart, String code) {
  final Object? r = switch (chart) {
    ChartId.cashFlow => ref.watch(cashFlowChartProvider(code)).value,
    ChartId.categoryDonut => ref.watch(donutChartProvider(code)).value,
    ChartId.topMerchants => switch (ref
        .watch(merchantsChartProvider(code))
        .value) {
      ChartReady(:final data) when data.isEmpty => null,
      final other => other,
    },
    ChartId.burnCurve => ref.watch(burnChartProvider(code)).value,
    _ => null,
  };
  return r is ChartReady;
}

class ChartAskRow extends ConsumerWidget {
  const ChartAskRow({super.key, required this.chart, required this.code});

  final ChartId chart;
  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(chartsPlusEnabledProvider)) return const SizedBox.shrink();
    if (!chartAskChips.containsKey(chart)) return const SizedBox.shrink();
    final resolved = ref.watch(chartsResolvedPeriodProvider).value;
    if (resolved == null || !resolved.supports(chart)) {
      return const SizedBox.shrink();
    }
    if (!_ready(ref, chart, code)) return const SizedBox.shrink();
    // T-420: the compare block already answers "compare" (FU-556).
    final comparing =
        compareGateOf(ref, chart, code) == CompareGateState.active;
    final chips = [
      for (final chip in availableChartAskChips(
        chart,
        resolved,
        forecastEnabled: ref.watch(askForecastEnabledProvider),
      ))
        if (!(comparing && chip == ChartAskChip.compare)) chip,
    ];
    if (chips.isEmpty) return const SizedBox.shrink();

    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final period = ChartPeriodText.of(context, ref).now(resolved);
    final thinking = ref.watch(askChatProvider.select((s) => s.thinking));
    // The label and the answer read the same figure (askPaceProvider).
    final faster = chips.contains(ChartAskChip.paceDrivers)
        ? ref.watch(askPaceProvider(code)).value?.state == PaceState.faster
        : false;

    String labelOf(ChartAskChip chip) => switch (chip) {
      ChartAskChip.paceDrivers =>
        faster ? l.chatChartChipPaceFaster : l.chatChartChipPaceHow,
      ChartAskChip.monthEndLeft => l.chatChartChipMonthEnd,
      ChartAskChip.topSpendDay => l.chatChartChipTopDay,
      ChartAskChip.topMerchants => l.chatChipTopMerchants,
      ChartAskChip.compare => l.chatChartChipCompare(period),
      ChartAskChip.biggestExpense => l.chatChipBiggest,
      ChartAskChip.savings => l.chatChartChipSavings(period),
    };

    return Padding(
      padding: const EdgeInsetsDirectional.only(top: ZSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ExcludeSemantics(
                child: Icon(
                  Icons.chat_bubble_outline,
                  size: 18,
                  color: c.textMuted,
                ),
              ),
              const SizedBox(width: ZSpacing.sm),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l.chatChartChipsLabel,
                    style: ZType.label.copyWith(color: c.textMuted),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: ZSpacing.sm),
          Wrap(
            spacing: ZSpacing.sm,
            runSpacing: ZSpacing.sm,
            children: [
              for (final chip in chips)
                Semantics(
                  hint: l.chatChartChipHint,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: ZSpacing.minTarget,
                    ),
                    child: ActionChip(
                      key: ValueKey('chart-ask-${chip.name}'),
                      // The whole question shows: it wraps inside the chip, never "bef…".
                      label: Text(
                        labelOf(chip),
                        softWrap: true,
                        maxLines: 4,
                        overflow: TextOverflow.visible,
                      ),
                      labelStyle: ZType.label.copyWith(color: c.text),
                      backgroundColor:
                          Theme.of(context).brightness == Brightness.dark
                          ? c.surfaceAlt
                          : c.surface,
                      side: BorderSide(color: c.outline),
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 14,
                        vertical: ZSpacing.sm,
                      ),
                      onPressed: thinking
                          ? null
                          : () {
                              unawaited(ZHaptics.ui(ZUiHaptic.selection));
                              final r = resolved;
                              unawaited(
                                openAskFromChart(
                                  context,
                                  bindChartAskChip(chip, r, code),
                                  labelOf(chip),
                                ),
                              );
                            },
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
