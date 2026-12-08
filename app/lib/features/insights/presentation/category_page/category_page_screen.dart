// T-418 (CHARTS-PLUS, FR-CHT-14..20): S-29, the category page. One page per
// category of a currency and chart period: three tiles, six periods with
// today's budget line, where it goes, one tip and the button to every
// transaction. Each section reads its own provider (T-414) so each loads and
// fails alone. Presentation only; money stays integer minor units.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../../core/l10n/date_format.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/l10n/locale_providers.dart';
import '../../../../core/theme/z_tokens.dart';
import '../../../../core/ui/amount_semantics.dart';
import '../../../../core/ui/z_button.dart';
import '../../../../core/ui/z_hide_amounts_button.dart';
import '../../../../core/ui/zaghlol_note.dart';
import '../../../budget/presentation/budget_providers_ui.dart'
    show categoryRowsProvider;
import '../../../budget/presentation/edit_budgets_screen.dart';
import '../../domain/chart_period_selection.dart';
import '../charts/chart_card.dart';
import '../charts/chart_drill.dart';
import '../charts/chart_format.dart';
import '../charts/chart_period_text.dart';
import '../charts/charts_providers.dart' show chartPeriodSelectionProvider;
import '../v2/category_page_providers.dart';
import '../v2/pace_chart.dart' show paceLineColor;
import '../v2/v2_card.dart';
import '../v2/v2_format.dart';
import 'category_page_bars.dart';

/// Opens S-29 for [categoryId] (null = uncategorised; "Other" never calls
/// this) in currency [code] and the chart period [selection] the user tapped
/// in. Pushed on the caller's navigator; back returns to the source.
Future<void> openCategoryPage(
  BuildContext context, {
  required String? categoryId,
  required String code,
  required ChartPeriodSelection selection,
}) => Navigator.of(context).push<void>(_route(categoryId, code, selection));

/// The entry points of the Charts screens: the period is whatever Charts
/// shows now.
Future<void> openCategoryPageFromCharts(
  BuildContext context,
  WidgetRef ref, {
  required String? categoryId,
  required String code,
}) => openCategoryPage(
  context,
  categoryId: categoryId,
  code: code,
  selection:
      ref.read(chartPeriodSelectionProvider).value ??
      ChartPeriodSelection.thisCycle,
);

MaterialPageRoute<void> _route(
  String? categoryId,
  String code,
  ChartPeriodSelection selection,
) => MaterialPageRoute<void>(
  builder: (_) =>
      CategoryPageScreen(pageKey: CategoryPageKey(code, categoryId, selection)),
);

class CategoryPageScreen extends ConsumerWidget {
  const CategoryPageScreen({super.key, required this.pageKey});
  final CategoryPageKey pageKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ZColors.of(context);
    final l = AppLocalizations.of(context);
    final name = _categoryName(context, ref, pageKey.categoryId);
    final gap = const SizedBox(height: ZSpacing.md);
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
          Row(
            children: [
              _BackButton(tooltip: l.commonActionBackA11y),
              const Spacer(),
              const ZHideAmountsButton(),
            ],
          ),
          const SizedBox(height: ZSpacing.sm),
          _Header(pageKey: pageKey, name: name),
          gap,
          _OtherCurrencies(pageKey: pageKey),
          _Tiles(pageKey: pageKey, name: name),
          gap,
          _SixPeriods(pageKey: pageKey, name: name),
          _Places(pageKey: pageKey, name: name),
          _Tip(pageKey: pageKey, name: name),
          _AllTransactions(pageKey: pageKey, name: name),
        ],
      ),
    );
  }
}

String _categoryName(BuildContext context, WidgetRef ref, String? id) {
  final l = AppLocalizations.of(context);
  if (id == null) return l.transactionsListFilterUncategorized;
  final arabic = Localizations.localeOf(context).languageCode == 'ar';
  final rows = ref.watch(categoryRowsProvider).value;
  if (rows == null) return '';
  for (final r in rows) {
    if (r.id == id) return arabic ? r.nameAr : r.nameEn;
  }
  // Archived: its row still has names.
  final names = ref.watch(categoryNameProvider(id)).value;
  if (names != null) return arabic ? names.ar : names.en;
  return l.insightsChartsOtherSlice;
}

/// The period as the page words it: a budget month by its D-82 name (with the
/// year when [withYear]), anything else as a date range.
String categoryPagePeriodName(
  BuildContext context,
  WidgetRef ref,
  ResolvedChartPeriod r, {
  required bool withYear,
}) {
  final lang = Localizations.localeOf(context).languageCode;
  if (!r.isCycle) return ChartPeriodText.of(context, ref).range(r.period);
  final month = ZDateFormat.cycleMonthName(r.period.from, lang);
  if (!withYear) return month;
  final year = ref
      .watch(digitsModeProvider(lang))
      .render('${cycleLabelMonth(r.period.from).year}');
  return '$month $year';
}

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
        key: const Key('cat-page-back'),
        tooltip: tooltip,
        constraints: const BoxConstraints(
          minWidth: ZSpacing.minTarget,
          minHeight: ZSpacing.minTarget,
        ),
        icon: Icon(Icons.chevron_left, color: c.text),
        onPressed: () => Navigator.of(context).maybePop(),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.pageKey, required this.name});
  final CategoryPageKey pageKey;
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final resolved = ref.watch(categoryPageResolvedProvider(pageKey)).value;
    final figures = ref.watch(categoryPageFiguresProvider(pageKey)).value;
    String? sub;
    if (resolved != null) {
      final period = categoryPagePeriodName(
        context,
        ref,
        resolved,
        withYear: true,
      );
      sub = figures == null || !figures.exists
          ? period
          : l.insightsCatPageSubtitle(
              period,
              chartPercentBp(ref, context, figures.shareBp),
            );
    }
    return Semantics(
      container: true,
      header: true,
      label: sub == null ? name : '$name. $sub',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            key: const Key('cat-page-title'),
            style: ZType.display.copyWith(color: c.text),
          ),
          if (sub != null)
            Text(
              sub,
              key: const Key('cat-page-subtitle'),
              style: ZType.caption.copyWith(color: c.textMuted),
            ),
        ],
      ),
    );
  }
}

class _OtherCurrencies extends ConsumerWidget {
  const _OtherCurrencies({required this.pageKey});
  final CategoryPageKey pageKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final figures = ref.watch(categoryPageFiguresProvider(pageKey)).value;
    if (figures == null || figures.otherCurrencies.isEmpty) {
      return const SizedBox.shrink();
    }
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    return Column(
      children: [
        for (final m in figures.otherCurrencies)
          Semantics(
            button: true,
            label: a11yAmounts(
              l,
              l.insightsCatPageOtherCurrency(chartMoney(ref, context, m)),
            ),
            excludeSemantics: true,
            child: InkWell(
              key: Key('cat-page-other-${m.currency.code}'),
              borderRadius: BorderRadius.circular(ZRadius.sm),
              // The same page in the other currency replaces this one: back
              // still returns to where the user came from.
              onTap: () => Navigator.of(context).pushReplacement<void, void>(
                _route(pageKey.categoryId, m.currency.code, pageKey.selection),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: ZSpacing.minTarget,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l.insightsCatPageOtherCurrency(
                          isolate(chartMoney(ref, context, m)),
                        ),
                        style: ZType.bodySmall.copyWith(color: c.primary),
                      ),
                    ),
                    Icon(Icons.chevron_right, color: c.primary),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Tiles extends ConsumerWidget {
  const _Tiles({required this.pageKey, required this.name});
  final CategoryPageKey pageKey;
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final async = ref.watch(categoryPageFiguresProvider(pageKey));
    return async.when(
      loading: () => Semantics(
        label: l.insightsChartsLoadingA11y,
        container: true,
        child: Row(
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: ZSpacing.sm),
              Expanded(
                child: DecoratedBox(
                  key: const Key('cat-page-tile-skeleton'),
                  decoration: BoxDecoration(
                    color: c.surfaceAlt,
                    borderRadius: BorderRadius.circular(ZRadius.lg),
                  ),
                  child: const SizedBox(height: 64),
                ),
              ),
            ],
          ],
        ),
      ),
      error: (_, _) => ChartError(
        title: name,
        onRetry: () => ref.invalidate(categoryPageFiguresProvider(pageKey)),
      ),
      data: (f) {
        final resolved = ref.watch(categoryPageResolvedProvider(pageKey)).value;
        String money(Money m) => chartMoney(ref, context, m);
        final tiles = <Widget>[
          _Tile(
            tileKey: _TileId.spent,
            label: l.insightsSummarySpent,
            value: money(f.amount),
          ),
        ];
        final left = f.leftOfBudget;
        if (left != null) {
          final over = left.minor < 0;
          tiles.add(
            _Tile(
              tileKey: _TileId.left,
              label: over ? l.insightsCatPageOver : l.insightsV2StatLeft,
              value: money(over ? Money(left.currency, -left.minor) : left),
              valueColor: over ? c.dangerText : null,
            ),
          );
        } else if (resolved != null &&
            resolved.isCycle &&
            !f.budgetInOtherCurrency &&
            pageKey.categoryId != null) {
          tiles.add(
            _Tile(
              tileKey: _TileId.noBudget,
              label: l.budgetOverviewNotBudgeted,
              actionLabel: l.budgetOverviewEmptyAction,
              onAction: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => EditBudgetsScreen(
                    initialCurrency: Currency.of(pageKey.code),
                    initialCategoryId: pageKey.categoryId,
                  ),
                ),
              ),
            ),
          );
        } else {
          tiles.add(
            _Tile(
              tileKey: _TileId.count,
              label: l.insightsCatPageCount,
              value: v2Digits(ref, context, f.count),
            ),
          );
        }
        if (f.count > 0 && f.average != null) {
          tiles.add(
            _Tile(
              tileKey: _TileId.avg,
              label: l.insightsCatPageAvg,
              value: money(f.average!),
            ),
          );
        }
        return LayoutBuilder(
          builder: (context, box) {
            const gap = ZSpacing.sm;
            const minTile = 104.0;
            final big = MediaQuery.textScalerOf(context).scale(16) > 18.5;
            final n = tiles.length;
            final fitsOne = (box.maxWidth - gap * (n - 1)) / n >= minTile;
            final perRow = (!big && fitsOne) ? n : (n > 1 ? 2 : 1);
            final width = (box.maxWidth - gap * (perRow - 1)) / perRow;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final t in tiles) SizedBox(width: width, child: t),
              ],
            );
          },
        );
      },
    );
  }
}

/// Which tile (its key); not user-facing text.
enum _TileId { spent, left, noBudget, count, avg }

/// ICU select keys of the change tip (not user-facing text).
enum _Trend { up, down, other }

class _Tile extends StatelessWidget {
  const _Tile({
    required this.tileKey,
    required this.label,
    this.value,
    this.valueColor,
    this.actionLabel,
    this.onAction,
  });
  final _TileId tileKey;
  final String label;
  final String? value;
  final Color? valueColor;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = ZColors.of(context);
    final l = AppLocalizations.of(context);
    return DecoratedBox(
      key: Key('cat-page-tile-${tileKey.name}'),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(ZRadius.lg),
        border: c.flatBorder,
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: ZSpacing.md,
          vertical: ZSpacing.sm + 2,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              container: true,
              label: value == null
                  ? label
                  : a11yAmounts(l, '$label: ${isolate(value!)}'),
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: ZType.caption.copyWith(color: c.textMuted),
                  ),
                  if (value != null) ...[
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        isolate(value!),
                        key: Key('cat-page-value-${tileKey.name}'),
                        style: ZType.titleSmall.copyWith(
                          color: valueColor ?? c.text,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (actionLabel != null)
              Semantics(
                button: true,
                label: actionLabel,
                excludeSemantics: true,
                child: InkWell(
                  key: const Key('cat-page-set-budget'),
                  onTap: onAction,
                  borderRadius: BorderRadius.circular(ZRadius.sm),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: ZSpacing.minTarget,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        actionLabel!,
                        style: ZType.label.copyWith(
                          color: c.primary,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.underline,
                        ),
                      ),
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

class _SixPeriods extends ConsumerWidget {
  const _SixPeriods({required this.pageKey, required this.name});
  final CategoryPageKey pageKey;
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final title = l.insightsV2CatsTrendTitle(name);
    final async = ref.watch(categoryPagePeriodsProvider(pageKey));
    return async.when(
      loading: () => ChartSkeleton(title: title),
      error: (_, _) => ChartError(
        title: title,
        onRetry: () => ref.invalidate(categoryPagePeriodsProvider(pageKey)),
      ),
      data: (p) {
        final cur = Currency.of(pageKey.code);
        final lang = Localizations.localeOf(context).languageCode;
        String period(CategoryPageBar b) =>
            ZDateFormat.cycleMonthName(b.period.from, lang, short: true);
        String money(int m) => chartMoney(ref, context, Money(cur, m));
        final items = [
          for (final b in p.bars)
            if (!b.hasData)
              l.insightsV2TrendsInOutEmptyA11y(period(b))
            else if (b.inProgress)
              l.insightsV2CatsTrendItemOpen(period(b), money(b.minor))
            else
              l.insightsV2CatsTrendItem(period(b), money(b.minor)),
        ].join('. ');
        final line = p.budgetLine;
        final a11y = [
          l.insightsV2CatsTrendA11y(name, items),
          if (line != null) l.insightsCatPageTrendBudgetA11y(money(line.minor)),
        ].join(' ');
        return V2Card(
          title: title,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                container: true,
                label: a11yAmounts(l, a11y),
                excludeSemantics: true,
                child: SizedBox(
                  key: const Key('cat-page-bars'),
                  height: 160,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: CategoryPageBarsPainter(
                      bars: p.bars,
                      budgetMinor: line?.minor,
                      budgetLabel: line == null
                          ? null
                          : '${l.insightsV2LegendBudget} '
                                '${v2AxisMoney(ref, context, line.minor, cur)}',
                      colors: c,
                      barColor: paceLineColor(c),
                      textDirection: Directionality.of(context),
                      textScale: MediaQuery.textScalerOf(context),
                      valueLabel: (m) => v2AxisMoney(ref, context, m, cur),
                      periodLabel: period,
                    ),
                  ),
                ),
              ),
              if (line != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: ZSpacing.sm),
                  child: Text(
                    l.insightsCatPageBudgetNote(name),
                    key: const Key('cat-page-budget-note'),
                    style: ZType.caption.copyWith(color: c.textMuted),
                  ),
                ),
              if (p.bars.any((b) => b.inProgress))
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: ZSpacing.sm),
                  child: Text(
                    l.insightsV2CatsTrendOpen,
                    key: const Key('cat-page-open-note'),
                    style: ZType.caption.copyWith(color: c.textMuted),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Places extends ConsumerWidget {
  const _Places({required this.pageKey, required this.name});
  final CategoryPageKey pageKey;
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final title = l.insightsCatPagePlacesTitle;
    final figures = ref.watch(categoryPageFiguresProvider(pageKey)).value;
    final resolved = ref.watch(categoryPageResolvedProvider(pageKey)).value;
    final async = ref.watch(categoryPagePlacesProvider(pageKey));
    return async.when(
      loading: () => ChartSkeleton(title: title),
      error: (_, _) => ChartError(
        title: title,
        onRetry: () => ref.invalidate(categoryPagePlacesProvider(pageKey)),
      ),
      data: (p) {
        if (figures != null && !figures.exists && resolved != null) {
          // EC-89: the spend became 0; say so instead of listing places.
          return V2Card(
            title: title,
            child: Text(
              l.insightsCatPageEmpty(
                name,
                categoryPagePeriodName(context, ref, resolved, withYear: false),
              ),
              key: const Key('cat-page-empty'),
              style: ZType.caption.copyWith(color: c.textMuted),
            ),
          );
        }
        if (p.cashNote) {
          return V2Card(
            title: title,
            child: Text(
              l.insightsCoveredEarlier(
                isolate(
                  chartMoney(
                    ref,
                    context,
                    figures?.amount ?? Money.zero(Currency.of(pageKey.code)),
                  ),
                ),
              ),
              key: const Key('cat-page-cash-note'),
              style: ZType.caption.copyWith(color: c.textMuted),
            ),
          );
        }
        final rows = <_PlaceRowData>[
          for (final r in p.top)
            _PlaceRowData(
              key: r.key,
              name: r.name,
              amount: r.amount,
              count: r.count,
              tappable: true,
            ),
          if (p.noPlace != null)
            _PlaceRowData(
              key: '_none',
              name: l.insightsCatPageNoPlace,
              amount: p.noPlace!,
              count: p.noPlaceCount,
            ),
          if (p.other != null)
            _PlaceRowData(
              key: '_other',
              name: l.insightsChartsOtherSlice,
              amount: p.other!,
              count: null,
            ),
        ];
        if (rows.isEmpty) return const SizedBox.shrink();
        var top = 1;
        for (final r in rows) {
          if (r.amount.minor > top) top = r.amount.minor;
        }
        return V2Card(
          title: title,
          child: Column(
            children: [
              for (final r in rows)
                _PlaceRow(
                  data: r,
                  top: top,
                  onTap: !r.tappable || resolved == null
                      ? null
                      : () => openChartDrill(
                          context,
                          code: pageKey.code,
                          period: resolved.period,
                          previous: resolved.previous,
                          categoryIds: pageKey.categoryId == null
                              ? const {}
                              : {pageKey.categoryId!},
                          includeUncategorized: pageKey.categoryId == null,
                          merchantNorm: r.key,
                          merchantName: r.name,
                        ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _PlaceRowData {
  const _PlaceRowData({
    required this.key,
    required this.name,
    required this.amount,
    required this.count,
    this.tappable = false,
  });
  final String key;
  final String name;
  final Money amount;

  /// Null: no count (the folded "Other" line).
  final int? count;
  final bool tappable;
}

class _PlaceRow extends ConsumerWidget {
  const _PlaceRow({required this.data, required this.top, required this.onTap});
  final _PlaceRowData data;
  final int top;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final count = data.count == null
        ? null
        : l.insightsChartsPlaceCount(
            data.count!,
            v2Digits(ref, context, data.count!),
          );
    final amount = chartMoney(ref, context, data.amount);
    final body = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: ZSpacing.minTarget),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(vertical: ZSpacing.xs),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    data.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: ZType.titleSmall.copyWith(color: c.text),
                  ),
                ),
                if (count != null) ...[
                  const SizedBox(width: ZSpacing.sm),
                  Flexible(
                    child: Text(
                      count,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ZType.caption.copyWith(color: c.textMuted),
                    ),
                  ),
                ],
                const SizedBox(width: ZSpacing.md),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(
                      isolate(amount),
                      style: ZType.titleSmall.copyWith(
                        color: c.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: ZSpacing.xs),
            ClipRRect(
              borderRadius: BorderRadius.circular(ZRadius.pill),
              child: SizedBox(
                height: 8,
                child: Stack(
                  children: [
                    Positioned.fill(child: ColoredBox(color: c.surfaceAlt)),
                    Positioned.fill(
                      child: FractionallySizedBox(
                        alignment: AlignmentDirectional.centerStart,
                        widthFactor: (data.amount.minor / top).clamp(0.0, 1.0),
                        child: ColoredBox(
                          key: Key('cat-page-place-bar-${data.key}'),
                          color: paceLineColor(c),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (onTap == null) {
      // Not tappable: read as plain text, with a masked amount spoken as
      // "amount hidden".
      return Semantics(
        container: true,
        excludeSemantics: true,
        label: a11yAmounts(l, [data.name, ?count, amount].join(' ')),
        child: KeyedSubtree(
          key: Key('cat-page-place-${data.key}'),
          child: body,
        ),
      );
    }
    return Semantics(
      button: true,
      label: a11yAmounts(
        l,
        l.insightsChartsPlaceRowA11y(data.name, count ?? '', amount),
      ),
      excludeSemantics: true,
      child: InkWell(
        key: Key('cat-page-place-${data.key}'),
        borderRadius: BorderRadius.circular(ZRadius.sm),
        onTap: onTap,
        child: body,
      ),
    );
  }
}

class _Tip extends ConsumerWidget {
  const _Tip({required this.pageKey, required this.name});
  final CategoryPageKey pageKey;
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A tip is a bonus: while loading or when it fails the page shows none.
    final tip = ref.watch(categoryPageTipProvider(pageKey)).value;
    final resolved = ref.watch(categoryPageResolvedProvider(pageKey)).value;
    if (tip == null || resolved == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final cur = Currency.of(pageKey.code);
    final places = ref.watch(categoryPagePlacesProvider(pageKey)).value;
    ({String name, int count})? place;
    for (final p in places?.top ?? const <CategoryPlace>[]) {
      if (p.key == tip.placeKey) place = (name: p.name, count: p.count);
    }
    String money(int m) => isolate(chartMoney(ref, context, Money(cur, m)));
    String saving() => l.insightsCatPageTipSaving(money(tip.saving ?? 0));
    final period = categoryPagePeriodName(
      context,
      ref,
      resolved,
      withYear: false,
    );
    String? text;
    switch (tip.kind) {
      case CategoryTipKind.bigPlace:
        if (place != null) {
          text = [
            l.insightsCatPageTipBigPlace(
              isolate(place.name),
              money(tip.placeSum ?? 0),
              chartPercentBp(ref, context, tip.shareBp ?? 0),
              name,
            ),
            if (tip.saving != null) saving(),
          ].join(' ');
        }
      case CategoryTipKind.placeCount:
        if (place != null) {
          text = [
            l.insightsCatPageTipPlaceCount(
              isolate(place.name),
              l.insightsChartsPlaceCount(
                place.count,
                v2Digits(ref, context, place.count),
              ),
              period,
            ),
            saving(),
          ].join(' ');
        }
      case CategoryTipKind.change:
        final now = ref.watch(categoryPageFiguresProvider(pageKey)).value;
        final before = ref.watch(categoryPagePreviousProvider(pageKey)).value;
        if (now != null && before != null) {
          final diff = now.amount.minor - before.minor;
          text = l.insightsExplainCategoriesDeep(
            (diff > 0 ? _Trend.up : (diff < 0 ? _Trend.down : _Trend.other))
                .name,
            name,
            money(diff.abs()),
            ChartPeriodText.of(context, ref).prevName(resolved),
          );
        }
      case CategoryTipKind.cut:
        final now = ref.watch(categoryPageFiguresProvider(pageKey)).value;
        if (now != null) {
          // The existing "cap it a little below this" tip: a tenth.
          text = l.insightsExplainCategoriesTip(
            name,
            money(now.amount.minor ~/ 10),
          );
        }
      case CategoryTipKind.uncategorised:
        text = l.insightsCatPageTipUncategorised;
    }
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: ZSpacing.md),
      child: ZaghlolNote(text: text, showAvatar: true),
    );
  }
}

class _AllTransactions extends ConsumerWidget {
  const _AllTransactions({required this.pageKey, required this.name});
  final CategoryPageKey pageKey;
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(categoryPageCountProvider(pageKey)).value ?? 0;
    final resolved = ref.watch(categoryPageResolvedProvider(pageKey)).value;
    if (count <= 0 || resolved == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final id = pageKey.categoryId;
    return ZButton(
      key: const Key('cat-page-all-txns'),
      label: l.insightsCatPageAllTxns(
        name,
        count,
        v2Digits(ref, context, count),
      ),
      variant: ZButtonVariant.secondary,
      expand: true,
      onPressed: () => openChartDrill(
        context,
        code: pageKey.code,
        period: resolved.period,
        previous: resolved.previous,
        categoryIds: id == null ? const {} : {id},
        includeUncategorized: id == null,
      ),
    );
  }
}
