// T-108: S-21 Chart detail & explanation (mockup 08). The chart at full
// width, then Captain Zaghlol's explainer (C-15): a typing indicator of at
// most 600 ms, then the fact and the tip from the T-106 engine. Free sees the
// basic tier plus one deep upsell; Gold sees the deep tier (T-119). A Free
// user on a Gold chart sees the locked preview and the paywall CTA. The
// mascot ignores pointers, so it never blocks anything.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/z_tokens.dart';
import '../../../core/ui/z_button.dart';
import '../../budget/presentation/budget_providers_ui.dart';
import '../../gold/application/gating.dart';
import '../../mascot/presentation/zaghlol_avatar.dart';
import '../application/chart_gate.dart';
import '../domain/chart_models.dart';
import '../domain/explanations.dart';
import 'chart_explain_l10n.dart';
import 'chart_explain_providers.dart';
import 'charts/chart_bodies.dart';
import '../data/chart_providers.dart' show chartsPlusEnabledProvider;
import 'charts/chart_ask_row.dart';
import 'charts/chart_card.dart';
import 'charts/chart_thin.dart';
import 'charts/compare/compare_section.dart';
import 'charts/chart_format.dart';
import 'charts/charts_providers.dart';
import 'charts/chart_period_text.dart';
import 'charts/gold_chart_card.dart';
import '../domain/chart_period_selection.dart';
import '../../../core/ui/amount_semantics.dart';

/// The typing indicator never runs longer than this (S-21).
const Duration chartTypingDuration = Duration(milliseconds: 500);

String chartDetailTitle(AppLocalizations l, ChartId id) => switch (id) {
  ChartId.cashFlow => l.insightsChartTitleCashFlow,
  ChartId.categoryDonut => l.insightsChartTitleCategories,
  ChartId.burnCurve => l.insightsChartTitleBurnRate,
  ChartId.fiftyThirtyTwenty => l.insightsChartTitleRule503020,
  ChartId.dayHourPattern => l.insightsChartTitleWeekPattern,
  ChartId.topMerchants => l.insightsChartTitleMerchants,
  ChartId.monthVsAverage => l.insightsChartTitleVsAverage,
  ChartId.installmentTimeline => l.insightsChartTitleInstallments,
  ChartId.subscriptionsAnnual => l.insightsChartTitleSubscriptions,
  ChartId.cardsSplit => l.insightsChartTitleCards,
  ChartId.netWorth => l.insightsChartTitleNetWorth,
  ChartId.personalInflation => l.insightsChartTitleInflation,
  ChartId.budgetProgress => l.insightsTabsBudget,
};

/// Opens S-21 for [chart] in currency [code]. [openExplainer] is the
/// "Explain" entry on the chart cards: the explainer starts already open.
Future<void> openChartDetail(
  BuildContext context, {
  required ChartId chart,
  required String code,
  bool openExplainer = false,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => ChartDetailScreen(
      chart: chart,
      code: code,
      openExplainer: openExplainer,
    ),
  ),
);

class ChartDetailScreen extends ConsumerWidget {
  const ChartDetailScreen({
    super.key,
    required this.chart,
    required this.code,
    this.openExplainer = false,
  });

  final ChartId chart;
  final String code;
  final bool openExplainer;

  /// T-416 / UX-D-26: with the charts-plus gate on, the explainer is hidden
  /// while the chart is not enough (it would only repeat "needs more data").
  bool _isThin(WidgetRef ref) {
    if (!ref.watch(chartsPlusEnabledProvider)) return false;
    final Object? r = switch (chart) {
      ChartId.cashFlow => ref.watch(cashFlowChartProvider(code)).value,
      ChartId.categoryDonut => ref.watch(donutChartProvider(code)).value,
      ChartId.topMerchants => ref.watch(merchantsChartProvider(code)).value,
      ChartId.burnCurve => ref.watch(burnChartProvider(code)).value,
      ChartId.fiftyThirtyTwenty =>
        ref.watch(rule503020ChartProvider(code)).value,
      ChartId.dayHourPattern => ref.watch(dayHourChartProvider(code)).value,
      ChartId.monthVsAverage => ref.watch(vsAverageChartProvider(code)).value,
      ChartId.installmentTimeline =>
        ref.watch(installmentsChartProvider(code)).value,
      ChartId.subscriptionsAnnual =>
        ref.watch(subscriptionsChartProvider(code)).value,
      ChartId.cardsSplit => ref.watch(cardsChartProvider(code)).value,
      ChartId.netWorth => ref.watch(netWorthChartProvider(code)).value,
      ChartId.personalInflation =>
        ref.watch(inflationChartProvider(code)).value,
      ChartId.budgetProgress => null,
    };
    return r is ChartNotEnoughData;
  }

  /// T-420: the compare block carries the chips while it shows (or loads).
  bool _chipsInCompare(WidgetRef ref) =>
      switch (compareGateOf(ref, chart, code)) {
        CompareGateState.loading || CompareGateState.active => true,
        _ => false,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final title = chartDetailTitle(l, chart);
    final locked = !decideChart(
      ref.watch(entitlementStateProvider),
      chart,
      openToFree: ref.watch(chartsOpenToFreeProvider),
    ).allowed;
    // A chart that needs a payday cycle says so and has nothing to explain
    // for another period (T-188).
    final unsupported =
        ref.watch(chartsResolvedPeriodProvider).value?.supports(chart) == false;
    final c = ZColors.of(context);
    return Scaffold(
      backgroundColor: c.bg,
      body: ListView(
        padding: EdgeInsetsDirectional.fromSTEB(
          ZSpacing.screen,
          MediaQuery.paddingOf(context).top + ZSpacing.sm,
          ZSpacing.screen,
          ZSpacing.xxl,
        ),
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: _BackButton(tooltip: l.commonActionBackA11y),
          ),
          const SizedBox(height: ZSpacing.sm),
          if (locked)
            _LockedDetail(title: title)
          else ...[
            _ChartSection(chart: chart, code: code, title: title),
            // T-420: with compare the chips sit under its line.
            if (!unsupported && !_chipsInCompare(ref))
              ChartAskRow(chart: chart, code: code),
            if (!unsupported && !_isThin(ref))
              _Explainer(chart: chart, code: code, startOpen: openExplainer),
          ],
        ],
      ),
    );
  }
}

/// The round white back button of the S-21 header (mockup 08).
class _BackButton extends StatelessWidget {
  const _BackButton({required this.tooltip});
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final c = ZColors.of(context);
    return Material(
      color: c.surface,
      shape: const CircleBorder(),
      elevation: 0,
      child: IconButton(
        tooltip: tooltip,
        constraints: const BoxConstraints(
          minWidth: ZSpacing.minTarget,
          minHeight: ZSpacing.minTarget,
        ),
        // chevron_left mirrors itself in RTL.
        icon: Icon(Icons.chevron_left, color: c.text),
        onPressed: () => Navigator.of(context).maybePop(),
      ),
    );
  }
}

String _contextLine(AppLocalizations l, String code, String period) =>
    l.insightsChartsContext(l.commonCardFilterAll, code, period);

class _LockedDetail extends ConsumerWidget {
  const _LockedDetail({required this.title});
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    return ChartCard(
      title: l.insightsChartDetailLockedTitle,
      trailing: ExcludeSemantics(
        child: Icon(Icons.lock_outline, size: 20, color: c.accentDark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.insightsChartDetailLockedBody,
            style: ZType.body.copyWith(color: c.textMuted),
          ),
          const SizedBox(height: ZSpacing.md),
          ZButton(
            label: l.commonGoldUnlock,
            variant: ZButtonVariant.gold,
            onPressed: () =>
                ref.read(paywallTriggerProvider)(GoldCapability.allCharts),
          ),
        ],
      ),
    );
  }
}

/// The large chart. Only the charts with a query provider draw; any other
/// chart (Gold, not wired yet) says what it needs.
class _ChartSection extends ConsumerWidget {
  const _ChartSection({
    required this.chart,
    required this.code,
    required this.title,
  });
  final ChartId chart;
  final String code;
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    String money0(Money m) => chartMoney(ref, context, m);
    final plus = ref.watch(chartsPlusEnabledProvider);
    final resolved = ref.watch(chartsResolvedPeriodProvider).value;
    final periodLabel = resolved == null
        ? ''
        : ChartPeriodText.of(context, ref).range(resolved.period);
    final bucketKind = resolved?.bucketKind ?? ChartBucketKind.month;
    // T-420: Categories, Top places and Cards & wallets compare (gate on).
    final gate = compareGateOf(ref, chart, code);
    Widget compare({bool chips = true}) => CompareSection(
      chart: chart,
      code: code,
      afterLine: chips ? ChartAskRow(chart: chart, code: code) : null,
    );
    Widget empty(ChartNotEnoughData<Object?>? r) => ChartCard(
      bare: true,
      title: title,
      contextLine: _contextLine(l, code, periodLabel),
      // EC-90: nothing in this period but something in the compared one.
      child: gate == CompareGateState.active && (r == null || r.have == 0)
          ? compare()
          : plus && r != null
          ? ChartNotEnough(
              chart: chart,
              result: r,
              fallback: l.insightsChartsEmptyFilter,
            )
          : ChartMessage(
              text: r?.reason == NotEnoughReason.noData
                  ? l.insightsChartsEmptyFilter
                  : l.insightsChartsEmptyCycle,
            ),
    );
    Widget skeleton() => ChartSkeleton(title: title);
    Widget error(VoidCallback retry) =>
        ChartError(title: title, onRetry: retry);

    switch (chart) {
      case ChartId.cashFlow:
        return ref
            .watch(cashFlowChartProvider(code))
            .when(
              loading: skeleton,
              error: (_, _) =>
                  error(() => ref.invalidate(cashFlowChartProvider(code))),
              data: (r) => switch (r) {
                ChartReady(:final data) => ChartCard(
                  bare: true,
                  title: title,
                  contextLine: _contextLine(l, code, periodLabel),
                  summary: CashFlowBody.summary(
                    l,
                    money0,
                    cashFlowPeriodPoints(
                      ref.watch(cashFlowTotalProvider(code)),
                      data,
                    ),
                  ),
                  child: CashFlowBody(points: data, bucketKind: bucketKind),
                ),
                ChartNotEnoughData() => empty(r),
              },
            );
      case ChartId.categoryDonut:
        final arabic = Localizations.localeOf(context).languageCode == 'ar';
        final cats = ref.watch(categoryRowsProvider).value ?? const [];
        String nameOf(String? id) {
          if (id == null) return l.transactionsListFilterUncategorized;
          for (final c in cats) {
            if (c.id == id) return arabic ? c.nameAr : c.nameEn;
          }
          return l.insightsChartsOtherSlice;
        }

        return ref
            .watch(donutChartProvider(code))
            .when(
              loading: skeleton,
              error: (_, _) =>
                  error(() => ref.invalidate(donutChartProvider(code))),
              data: (r) => switch (r) {
                ChartReady(:final data) => ChartCard(
                  bare: true,
                  title: title,
                  contextLine: _contextLine(l, code, periodLabel),
                  summary: gate != CompareGateState.off
                      ? null
                      : DonutBody.summary(
                          l,
                          money0,
                          (bp) => chartPercentBp(ref, context, bp),
                          data,
                          nameOf,
                        ),
                  // T-420: compare replaces the large donut (PO answer 1).
                  child: Column(
                    // Gate off: exactly the layout of before.
                    crossAxisAlignment: gate == CompareGateState.off
                        ? CrossAxisAlignment.center
                        : CrossAxisAlignment.stretch,
                    children: [
                      if (gate == CompareGateState.off) ...[
                        DonutBody(donut: data, nameOf: nameOf, large: true),
                        const SizedBox(height: ZSpacing.lg),
                      ] else
                        compare(),
                      DonutRows(donut: data, nameOf: nameOf, categories: cats),
                    ],
                  ),
                ),
                ChartNotEnoughData() => empty(r),
              },
            );
      case ChartId.topMerchants:
        return ref
            .watch(merchantsChartProvider(code))
            .when(
              loading: skeleton,
              error: (_, _) =>
                  error(() => ref.invalidate(merchantsChartProvider(code))),
              data: (r) => switch (r) {
                ChartReady(:final data) when data.isNotEmpty => ChartCard(
                  bare: true,
                  title: title,
                  contextLine: _contextLine(l, code, periodLabel),
                  summary: gate != CompareGateState.off
                      ? null
                      : MerchantsBody.summary(l, money0, data),
                  child: gate == CompareGateState.off
                      ? MerchantsBody(rows: data)
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            compare(),
                            MerchantsBody(rows: data),
                          ],
                        ),
                ),
                ChartReady() => empty(null),
                ChartNotEnoughData() => empty(r),
              },
            );
      default:
        if (goldChartIds.contains(chart)) {
          final card = GoldChartCard(
            chart: chart,
            code: code,
            showExplain: false,
          );
          // T-420: the compare block sits above the cards body, unless the
          // chart is "not enough" with data in this period.
          final cards =
              chart == ChartId.cardsSplit && gate != CompareGateState.off
              ? ref.watch(cardsChartProvider(code)).value
              : null;
          final thin = switch (cards) {
            ChartNotEnoughData(:final have) => have > 0,
            _ => false,
          };
          if (chart == ChartId.cardsSplit &&
              gate != CompareGateState.off &&
              !thin) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [compare(chips: false), card],
            );
          }
          return card;
        }
        return ChartCard(
          bare: true,
          title: title,
          contextLine: _contextLine(l, code, periodLabel),
          child: ChartMessage(
            text: l.insightsChartDetailNeedsData(
              needsDataFor(chart, NotEnoughReason.noData),
            ),
          ),
        );
    }
  }
}

/// C-15: the professor bubble. Closed it offers the button; open it types for
/// [chartTypingDuration] then shows the lines.
class _Explainer extends ConsumerStatefulWidget {
  const _Explainer({
    required this.chart,
    required this.code,
    required this.startOpen,
  });
  final ChartId chart;
  final String code;
  final bool startOpen;

  @override
  ConsumerState<_Explainer> createState() => _ExplainerState();
}

class _ExplainerState extends ConsumerState<_Explainer> {
  bool _open = false;
  bool _typing = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.startOpen) _begin();
  }

  void _begin() {
    _open = true;
    _typing = true;
    _timer = Timer(chartTypingDuration, () {
      if (mounted) setState(() => _typing = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final key = (chart: widget.chart, code: widget.code);
    final outcome = _open ? ref.watch(chartExplanationProvider(key)) : null;
    final busy = _typing || (outcome?.isLoading ?? false);

    // Explainer failed: hide the bubble, the chart stays (S-21 error).
    if (outcome != null && outcome.hasError) {
      return Padding(
        padding: const EdgeInsetsDirectional.only(top: ZSpacing.sm),
        child: Text(
          l.insightsChartDetailExplainFailed,
          style: ZType.caption.copyWith(color: c.textMuted),
        ),
      );
    }

    final Widget content;
    if (!_open) {
      content = Align(
        alignment: AlignmentDirectional.centerStart,
        child: ZButton(
          label: l.insightsChartsExplain,
          variant: ZButtonVariant.secondary,
          onPressed: () => setState(_begin),
        ),
      );
    } else if (busy) {
      content = Semantics(
        label: l.insightsChartDetailTypingA11y,
        container: true,
        liveRegion: true,
        child: const ExcludeSemantics(child: _TypingDots()),
      );
    } else {
      content = _Lines(chart: widget.chart, outcome: outcome!.requireValue);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        ZaghlolAvatar(moment: ZaghlolMoment.professor, talk: busy, size: 104),
        const SizedBox(width: ZSpacing.sm),
        Expanded(
          child: Container(
            key: const ValueKey('explainer-bubble'),
            padding: const EdgeInsetsDirectional.all(ZSpacing.lg),
            decoration: BoxDecoration(
              color: c.zaghlolBg,
              borderRadius: BorderRadius.circular(ZRadius.card),
            ),
            child: content,
          ),
        ),
      ],
    );
  }
}

class _Lines extends ConsumerWidget {
  const _Lines({required this.chart, required this.outcome});
  final ChartId chart;
  final ExplainOutcome outcome;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final cats = ref.watch(categoryRowsProvider).value ?? const [];
    final resolved = ref.watch(chartsResolvedPeriodProvider).value;
    final periodText = ChartPeriodText.of(context, ref);
    final fmt = ExplainFormat.of(
      context,
      ref,
      (id) {
        if (id == null) return l.transactionsListFilterUncategorized;
        for (final r in cats) {
          if (r.id == id) return arabic ? r.nameAr : r.nameEn;
        }
        return l.insightsChartsOtherSlice;
      },
      now: resolved == null ? '' : periodText.now(resolved),
      prev: resolved == null ? '' : periodText.prev(resolved),
    );
    final e = outcome.explanation;
    if (e.isEmpty) {
      return Text(
        l.insightsChartDetailNeedsData(
          needsDataFor(chart, outcome.reason ?? NotEnoughReason.noData),
        ),
        style: ZType.body.copyWith(color: c.text),
      );
    }

    Widget text(ExplanationLine line) => Text(
      renderExplanationLine(fmt, line),
      style: ZType.body.copyWith(color: c.text),
    );
    // The tip / deep-dive label is spoken, not drawn: the lightbulb and the
    // primary colour carry it on screen (mockup 08).
    Widget labelled(String label, IconData icon, ExplanationLine line) =>
        Semantics(
          container: true,
          label: a11yAmounts(l, '$label: ${renderExplanationLine(fmt, line)}'),
          excludeSemantics: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: c.accentDark),
              const SizedBox(width: ZSpacing.sm),
              Expanded(
                child: Text(
                  renderExplanationLine(fmt, line),
                  style: ZType.body.copyWith(
                    color: c.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );

    const gap = SizedBox(height: ZSpacing.md);
    final children = <Widget>[];
    for (final line in e.lines) {
      if (children.isNotEmpty) children.add(gap);
      children.add(switch (line.key.part) {
        ExplanationPart.tip => labelled(
          l.insightsChartDetailTipLabel,
          Icons.lightbulb_outline,
          line,
        ),
        ExplanationPart.deepFact ||
        ExplanationPart.deepTip ||
        ExplanationPart.projection ||
        ExplanationPart.drivers => labelled(
          l.insightsChartDetailDeepLabel,
          Icons.insights_outlined,
          line,
        ),
        ExplanationPart.fact => text(line),
      });
    }
    if (e.offersDeepUpsell) {
      children
        ..add(gap)
        ..add(
          Text(
            l.insightsChartDetailDeepUpsell,
            style: ZType.caption.copyWith(color: c.textMuted),
          ),
        )
        ..add(const SizedBox(height: ZSpacing.sm))
        ..add(
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ZButton(
              label: l.commonGoldUnlock,
              variant: ZButtonVariant.gold,
              onPressed: () =>
                  ref.read(paywallTriggerProvider)(GoldCapability.deepCoaching),
            ),
          ),
        );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }
}

/// Three pulsing dots. A static row under reduce motion.
class _TypingDots extends StatefulWidget {
  const _TypingDots();

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _ctl.stop();
    } else if (!_ctl.isAnimating) {
      _ctl.repeat();
    }
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = ZColors.of(context);
    return SizedBox(
      height: ZSpacing.xl,
      child: AnimatedBuilder(
        animation: _ctl,
        builder: (_, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: ZSpacing.xs),
                child: Opacity(
                  opacity: 0.35 + 0.65 * ((_ctl.value + i / 3) % 1.0),
                  child: Container(
                    width: ZSpacing.sm,
                    height: ZSpacing.sm,
                    decoration: BoxDecoration(
                      color: c.textMuted,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
