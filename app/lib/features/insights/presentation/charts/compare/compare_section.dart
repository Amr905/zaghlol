// T-420 (CHARTS-PLUS D-110, FR-CHT-09..12): "compare" on the S-21 chart
// detail of Categories, Top places and Cards & wallets. The control, the
// paired columns with the tooltip band and legend, and Captain Zaghlol's line
// with one button. Only while the charts-plus gate is on and at least one
// compare option is offered (`compareOptionsProvider` is read first).
//
// Money is integer minor units; the only doubles are bar heights inside the
// painter. Hide amounts (D-67) masks amounts in the tooltip, the line and
// every screen-reader label; percentages and names stay.

import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../../../core/l10n/generated/app_localizations.dart';
import '../../../../../core/theme/z_tokens.dart';
import '../../../../../core/ui/amount_semantics.dart';
import '../../../../../core/ui/z_button.dart';
import '../../../../../core/ui/z_card.dart';
import '../../../../../core/ui/z_segmented.dart';
import '../../../../../core/ui/zaghlol_note.dart';
import '../../../../accounts/presentation/card_detail/card_detail_providers.dart'
    show cardDetailAccountProvider;
import '../../../../accounts/presentation/card_detail/card_navigation.dart';
import '../../../../budget/application/budget_providers.dart'
    show todayProvider;
import '../../../../mascot/presentation/zaghlol_avatar.dart'
    show reduceMotionProvider;
import '../../../application/chart_compare_providers.dart';
import '../../../data/chart_providers.dart' show chartsPlusEnabledProvider;
import '../../../domain/chart_compare_periods.dart';
import '../../../domain/chart_models.dart';
import '../../../domain/chart_period_selection.dart';
import '../../category_page/category_page_screen.dart';
import '../../v2/pace_chart.dart' show paceLineColor;
import '../chart_card.dart' show ChartMessage;
import '../chart_drill.dart';
import '../chart_format.dart';
import '../chart_period_text.dart';
import '../charts_providers.dart';
import 'compare_cases.dart';
import 'compare_columns.dart';
import 'compare_names.dart';
import 'compare_tip.dart';

/// What S-21 does with compare for a chart.
enum CompareGateState { off, loading, error, active }

/// Whether compare applies to [chart] now: gate on, a compare chart, and the
/// options read. [CompareGateState.off] = S-21 exactly as without compare.
CompareGateState compareGateOf(WidgetRef ref, ChartId chart, String code) {
  if (!ref.watch(chartsPlusEnabledProvider)) return CompareGateState.off;
  if (!compareCharts.contains(chart)) return CompareGateState.off;
  final o = ref.watch(compareOptionsProvider((chart, code)));
  return o.when(
    loading: () => CompareGateState.loading,
    error: (_, _) => CompareGateState.error,
    data: (list) =>
        list.isEmpty ? CompareGateState.off : CompareGateState.active,
  );
}

final String _fsi = String.fromCharCode(0x2068);
final String _pdi = String.fromCharCode(0x2069);

/// The groups for a plot that fits [maxGroups] columns *including* "Other"
/// (UX-D-28: 6 on a 360 dp phone, 5 at 320 dp). `grouped` keeps [maxGroups]
/// named items and adds Other, so when it folds something one more name is
/// folded to leave room for Other.
CompareGrouping groupWithin(CompareData data, int maxGroups) {
  final g = data.grouped(maxGroups: maxGroups);
  if (g.groups.length <= maxGroups) return g;
  return data.grouped(maxGroups: maxGroups - 1);
}

String _sentenceStart(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// Bidi-isolates a place or card name so it never reorders the sentence.
String _isolate(String s) => '$_fsi$s$_pdi';

class CompareSection extends ConsumerStatefulWidget {
  const CompareSection({
    super.key,
    required this.chart,
    required this.code,
    this.afterLine,
  });

  final ChartId chart;
  final String code;

  /// The question chips (T-417): they sit under the line.
  final Widget? afterLine;

  @override
  ConsumerState<CompareSection> createState() => _CompareSectionState();
}

class _CompareSectionState extends ConsumerState<CompareSection> {
  // The selection: untouched = the changed-most item; touched keeps the id
  // (or none when closed).
  bool _touched = false;
  bool _closed = false;
  String? _sel;
  final Object _tapGroup = Object();

  // The last loaded data: shown while another option loads, so switching
  // cross-fades instead of flashing the skeleton.
  CompareData? _last;

  (ChartId, String) get _key => (widget.chart, widget.code);

  void _close() {
    if (_touched && _closed) return;
    setState(() {
      _touched = true;
      _closed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final options = ref.watch(compareOptionsProvider(_key));
    return options.when(
      loading: () => _Skeleton(withControl: true),
      error: (_, _) => _ErrorBlock(
        onRetry: () {
          ref.invalidate(compareOptionsProvider(_key));
          ref.invalidate(chartCompareProvider);
        },
      ),
      data: (list) {
        if (list.isEmpty) return const SizedBox.shrink();
        final basis = ref.watch(chartCompareEffectiveProvider(_key));
        return basis.when(
          skipLoadingOnReload: true,
          loading: () => _Skeleton(withControl: true),
          error: (_, _) => _withChips(
            _ErrorBlock(
              onRetry: () => ref.invalidate(chartCompareEffectiveProvider),
            ),
          ),
          data: (b) => b == null
              ? _withChips(const SizedBox.shrink())
              : _body(context, l, list, b),
        );
      },
    );
  }

  /// The question chips under a compare block that has no line (error / no
  /// data); never while loading (UX 1.7).
  Widget _withChips(Widget w) => widget.afterLine == null
      ? w
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            w,
            widget.afterLine!,
            const SizedBox(height: ZSpacing.xl),
          ],
        );

  Widget _body(
    BuildContext context,
    AppLocalizations l,
    List<CompareBasis> options,
    CompareBasis basis,
  ) {
    final c = ZColors.of(context);
    final resolved = ref.watch(chartsResolvedPeriodProvider).value;
    final dataAsync = ref.watch(
      chartCompareProvider((widget.chart, widget.code, basis)),
    );
    final text = ChartPeriodText.of(context, ref);
    final control = options.length > 1 && resolved != null
        ? _control(l, options, basis, resolved, text)
        : null;
    final Widget content = dataAsync.when(
      loading: () => _last == null || resolved == null
          ? _Skeleton(withControl: false)
          : _loaded(context, l, _last!, resolved, text, c),
      error: (_, _) => _withChips(
        _ErrorBlock(onRetry: () => ref.invalidate(chartCompareProvider)),
      ),
      data: (data) {
        _last = data;
        return data == null || resolved == null
            ? _withChips(const SizedBox.shrink())
            : _loaded(context, l, data, resolved, text, c);
      },
    );
    final hideControl = dataAsync.hasError;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [if (control != null && !hideControl) control, content],
    );
  }

  Widget _control(
    AppLocalizations l,
    List<CompareBasis> options,
    CompareBasis basis,
    ResolvedChartPeriod resolved,
    ChartPeriodText text,
  ) {
    final c = ZColors.of(context);
    final avgCount = options.contains(CompareBasis.average)
        ? ref
                  .watch(
                    chartCompareProvider((
                      widget.chart,
                      widget.code,
                      CompareBasis.average,
                    )),
                  )
                  .value
                  ?.countedPeriods ??
              ChartThresholds.averageMaxCycles
        : 0;
    String label(CompareBasis b) => switch (b) {
      // The phrase is lower case ("last month"); a label starts a line.
      CompareBasis.previous => _sentenceStart(text.prevName(resolved)),
      CompareBasis.average => CompareNames.averageName(text, avgCount),
      CompareBasis.lastYear => l.insightsCompareSameLastYear(
        (CompareNames.isSingleMonth(resolved)
                ? CompareKindCase.month
                : CompareKindCase.other)
            .key,
      ),
    };
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: ZSpacing.lg),
      child: TapRegion(
        groupId: _tapGroup,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.insightsCompareWith,
              style: ZType.label.copyWith(color: c.textMuted),
            ),
            const SizedBox(height: ZSpacing.sm),
            ZSegmentedControl<CompareBasis>(
              segments: [
                for (final b in options) ZSegment(value: b, label: label(b)),
              ],
              selected: basis,
              onChanged: (b) =>
                  ref.read(chartCompareSettingProvider.notifier).select(b),
            ),
          ],
        ),
      ),
    );
  }

  int? _selectedIndex(List<CompareGroup> groups, CompareHeadline headline) {
    int indexOf(String? id) => groups.indexWhere((g) => g.id == id);
    if (_touched && _closed) return null;
    if (_touched) {
      final i = indexOf(_sel);
      if (i >= 0) return i;
    }
    if (headline.kind == HeadlineKind.changed) {
      final i = indexOf(headline.id);
      return i >= 0 ? i : null;
    }
    return null;
  }

  Widget _loaded(
    BuildContext context,
    AppLocalizations l,
    CompareData data,
    ResolvedChartPeriod resolved,
    ChartPeriodText text,
    ZColors c,
  ) {
    final currency = Currency.of(widget.code);
    String money(int minor) => chartMoney(ref, context, Money(currency, minor));
    final names = CompareNames.of(text, resolved, data);
    String itemName(String? id) {
      if (id == null) return l.insightsChartsOtherSlice;
      if (widget.chart == ChartId.categoryDonut) {
        return id.isEmpty
            ? l.transactionsListFilterUncategorized
            : chartCategoryName(ref, context, id);
      }
      return _isolate(data.names[id] ?? id);
    }

    String changeText(CompareGroup g) {
      final ch = compareChange(g.now, g.then);
      final pct = ch.bp == null
          ? ''
          : chartPercentBp(ref, context, ch.bp!.abs());
      return l.insightsCompareChange(changeCase(ch.trend).key, pct, names.now);
    }

    String a11yOf(CompareGroup g) => a11yAmounts(
      l,
      l.insightsCompareGroupA11y(
        itemName(g.id),
        names.now,
        money(g.now),
        names.then,
        money(g.then),
        changeText(g),
      ),
    );

    final today = ref.watch(todayProvider);
    final open = resolved.period.from <= today && today <= resolved.period.to;
    final reduce =
        ref.watch(reduceMotionProvider) ||
        MediaQuery.disableAnimationsOf(context);

    return LayoutBuilder(
      builder: (context, cons) {
        final plotWidth = cons.maxWidth - 2 * ZSpacing.lg;
        final grouping = groupWithin(data, compareMaxGroups(plotWidth));
        final groups = grouping.groups;
        final sel = _selectedIndex(groups, grouping.headline);
        final columns = [
          for (final g in groups)
            CompareColumn(
              id: g.id,
              label: itemName(g.id),
              a11y: a11yOf(g),
              now: g.now,
              then: g.then,
            ),
        ];
        final selGroup = sel == null ? null : groups[sel];
        final groupWidth = groups.isEmpty ? 0.0 : plotWidth / groups.length;
        final band = CompareTipBand(
          hint: l.insightsChartsBarHint,
          semanticsLabel: selGroup == null
              ? l.insightsChartsBarHint
              : a11yOf(selGroup),
          line1: selGroup == null
              ? null
              : l.insightsCompareTipNow(
                  itemName(selGroup.id),
                  money(selGroup.now),
                ),
          line2: selGroup == null
              ? null
              : l.insightsCompareTipThen(
                  names.then,
                  selGroup.then == 0
                      ? chartMoneyExact(ref, context, Money(currency, 0))
                      : money(selGroup.then),
                  changeText(selGroup),
                ),
          center: sel == null ? 0 : (sel + 0.5) * groupWidth,
        );

        final plot = TapRegion(
          groupId: _tapGroup,
          onTapOutside: (_) {
            if (sel != null) _close();
          },
          child: Semantics(
            container: true,
            label: l.insightsCompareChartA11y(names.now, names.then),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                band,
                const SizedBox(height: ZSpacing.sm),
                CompareColumns(
                  columns: columns,
                  selected: sel,
                  onTap: (i) => setState(() {
                    final already = sel == i;
                    _touched = true;
                    _closed = already;
                    _sel = groups[i].id;
                  }),
                ),
              ],
            ),
          ),
        );

        final legend = Padding(
          padding: const EdgeInsetsDirectional.only(top: ZSpacing.lg),
          child: Wrap(
            spacing: ZSpacing.lg,
            runSpacing: ZSpacing.xs,
            children: [
              _LegendEntry(
                swatch: DecoratedBox(
                  decoration: BoxDecoration(
                    color: paceLineColor(c),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: const SizedBox(width: 12, height: 12),
                ),
                label: names.now,
              ),
              _LegendEntry(
                swatch: DashedSwatch(color: c.textMuted),
                label: names.then,
              ),
            ],
          ),
        );

        final card = ZCard(
          padding: const EdgeInsetsDirectional.all(ZSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              plot,
              legend,
              if (open) ...[
                const SizedBox(height: ZSpacing.sm),
                Text(
                  l.insightsCompareOpenNote(names.now),
                  key: const Key('compare-open-note'),
                  style: ZType.caption.copyWith(color: c.textMuted),
                ),
              ],
            ],
          ),
        );

        final line = _line(
          context,
          l,
          data,
          grouping,
          names,
          resolved,
          itemName,
          money,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AnimatedSwitcher(
              duration: reduce ? Duration.zero : ZMotion.standard,
              child: KeyedSubtree(key: ValueKey(data.basis), child: card),
            ),
            if (line != null) ...[const SizedBox(height: ZSpacing.md), line],
            if (widget.afterLine != null) ...[
              const SizedBox(height: ZSpacing.lg),
              widget.afterLine!,
            ],
            const SizedBox(height: ZSpacing.xl),
          ],
        );
      },
    );
  }

  Widget? _line(
    BuildContext context,
    AppLocalizations l,
    CompareData data,
    CompareGrouping grouping,
    CompareNames names,
    ResolvedChartPeriod resolved,
    String Function(String?) itemName,
    String Function(int) money,
  ) {
    // FU-542 / T-425: with nothing on either side there is nothing true to
    // say; with one side empty a calm line says which.
    if (grouping.totalNow <= 0 && grouping.totalThen <= 0) return null;
    if (grouping.totalThen <= 0) {
      return ZaghlolNote(
        key: const Key('compare-line'),
        text: l.insightsCompareLineNothingThen(names.thenInSentence),
      );
    }
    if (grouping.totalNow <= 0) {
      return ZaghlolNote(
        key: const Key('compare-line'),
        text: l.insightsCompareLineNothingNow(names.now, names.thenInSentence),
      );
    }
    final h = grouping.headline;
    if (h.kind == HeadlineKind.flat) {
      return ZaghlolNote(
        key: const Key('compare-line'),
        text: l.insightsCompareLineFlat(names.now, names.thenInSentence),
      );
    }
    final id = h.id!;
    final item = itemName(id);
    final main = l.insightsCompareLineMain(
      mainCase(h.delta).key,
      item,
      money(h.delta.abs()),
      names.thenInSentence,
    );
    final rest = l.insightsCompareLineRest(
      restCase(h.rest).key,
      names.thenInSentence,
    );
    final String label;
    final VoidCallback onTap;
    switch (widget.chart) {
      case ChartId.categoryDonut:
        label = l.insightsCompareOpenCategory(item, names.now);
        onTap = () => openCategoryPageFromCharts(
          context,
          ref,
          categoryId: id.isEmpty ? null : id,
          code: widget.code,
        );
      case ChartId.topMerchants:
        label = l.insightsCompareOpenPlace(item);
        onTap = () => openChartDrill(
          context,
          code: widget.code,
          period: resolved.period,
          previous: resolved.previous,
          merchantNorm: id,
          merchantName: data.names[id] ?? id,
        );
      default:
        label = l.insightsCompareOpenCard(item);
        onTap = () async {
          final acct = await ref.read(cardDetailAccountProvider(id).future);
          if (acct != null && context.mounted) {
            await openCardDetail(context, acct.account);
          }
        };
    }
    return ZaghlolNote(
      key: const Key('compare-line'),
      text: '$main $rest',
      buttonLabel: label,
      onButton: onTap,
    );
  }
}

class _LegendEntry extends StatelessWidget {
  const _LegendEntry({required this.swatch, required this.label});
  final Widget swatch;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = ZColors.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: swatch),
        const SizedBox(width: ZSpacing.sm),
        Flexible(
          child: Text(label, style: ZType.caption.copyWith(color: c.text)),
        ),
      ],
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton({required this.withControl});
  final bool withControl;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    return Semantics(
      container: true,
      label: l.insightsChartsLoadingA11y,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (withControl)
              Padding(
                padding: const EdgeInsetsDirectional.only(bottom: ZSpacing.lg),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.surfaceAlt,
                    borderRadius: BorderRadius.circular(ZRadius.pill),
                  ),
                  child: const SizedBox(height: ZSpacing.minTarget),
                ),
              ),
            ZCard(
              child: SizedBox(
                height: comparePlotHeight,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final h in const [0.9, 0.7, 0.5, 0.6, 0.4, 0.3])
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: ZSpacing.sm,
                          ),
                          child: FractionallySizedBox(
                            heightFactor: lerpDouble(0, 1, h),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: c.surfaceAlt,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: ZSpacing.xl),
          ],
        ),
      ),
    );
  }
}

class _ErrorBlock extends StatelessWidget {
  const _ErrorBlock({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: ZSpacing.xl),
      child: ZCard(
        child: ChartMessage(
          text: l.insightsChartsCardError,
          action: ZButton(
            key: const Key('compare-retry'),
            label: l.commonActionTryAgain,
            variant: ZButtonVariant.text,
            onPressed: onRetry,
          ),
        ),
      ),
    );
  }
}
