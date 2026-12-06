// T-209 (CHARTS-V2): ranked horizontal category bars with a grey tick at the
// previous period's same-days amount and a change chip. [CategoryBarRow] is
// reused by the Categories tab (T-210); [WhereItWentCard] is the Overview card.

import '../../data/chart_providers.dart' show chartsPlusEnabledProvider;
import '../charts/chart_preview_shapes.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/z_tokens.dart';
import '../../../../core/ui/amount_semantics.dart';
import '../../../budget/presentation/budget_providers_ui.dart'
    show categoryRowsProvider;
import '../../../categorization/presentation/category_visuals.dart';
import '../../domain/chart_models.dart';
import '../../domain/overview_models.dart';
import '../category_page/category_page_screen.dart';
import '../charts/chart_card.dart';
import '../charts/chart_drill.dart';
import '../charts/chart_format.dart';
import '../charts/chart_overview.dart';
import '../charts/charts_providers.dart';
import 'pace_chart.dart' show paceLineColor;
import 'v2_card.dart';
import 'v2_format.dart';

/// One ranked row: icon, name, change chip, amount; under it a bar scaled to
/// [scaleMinor] with a tick at [CategoryRowData.previousMinor].
class CategoryBarRow extends ConsumerWidget {
  const CategoryBarRow({
    super.key,
    required this.row,
    required this.currency,
    required this.scaleMinor,
    required this.onTap,
    this.hint,
  });

  final CategoryRowData row;
  final Currency currency;

  /// The amount a full-width bar stands for (the largest of the list).
  final int scaleMinor;
  final VoidCallback? onTap;

  /// Spoken after the label (T-418: "opens the category page").
  final String? hint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final cats = ref.watch(categoryRowsProvider).value ?? const [];
    var name = row.categoryId == null
        ? l.transactionsListFilterUncategorized
        : l.insightsChartsOtherSlice;
    var icon = Icons.category_outlined;
    for (final r in cats) {
      if (r.id == row.categoryId) {
        name = arabic ? r.nameAr : r.nameEn;
        icon = iconFor(r.icon);
      }
    }
    final amount = chartMoney(ref, context, row.amount);
    final tone = toneOf(row.change, moreIsGood: false);
    final status = changeA11y(ref, context, l, row.change);
    final scale = scaleMinor <= 0 ? 1 : scaleMinor;
    double frac(int v) => (v / scale).clamp(0.0, 1.0);
    return Semantics(
      button: onTap != null,
      hint: onTap == null ? null : hint,
      label: a11yAmounts(l, l.insightsV2CatRowA11y(name, amount, status)),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(ZRadius.md),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: ZSpacing.minTarget),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              vertical: ZSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.primaryContainer,
                        borderRadius: BorderRadius.circular(ZRadius.md - 2),
                      ),
                      child: SizedBox(
                        width: 32,
                        height: 32,
                        child: Icon(
                          icon,
                          size: 18,
                          color: c.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(width: ZSpacing.md - 2),
                    Expanded(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: ZSpacing.sm,
                        runSpacing: ZSpacing.xs,
                        children: [
                          Text(
                            name,
                            style: ZType.titleSmall.copyWith(color: c.text),
                          ),
                          ChangeChip(change: row.change, tone: tone),
                        ],
                      ),
                    ),
                    const SizedBox(width: ZSpacing.sm),
                    Text(
                      isolate(amount),
                      key: Key('cat-amount-${row.categoryId}'),
                      style: ZType.titleSmall.copyWith(
                        color: c.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: ZSpacing.sm - 2),
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: 32 + ZSpacing.md - 2,
                  ),
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final w = box.maxWidth;
                      return SizedBox(
                        height: 10,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned.fill(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: c.surfaceAlt,
                                  borderRadius: BorderRadius.circular(
                                    ZRadius.pill,
                                  ),
                                ),
                              ),
                            ),
                            PositionedDirectional(
                              start: 0,
                              top: 0,
                              bottom: 0,
                              width: w * frac(row.amount.minor),
                              child: DecoratedBox(
                                key: Key('cat-bar-${row.categoryId}'),
                                decoration: BoxDecoration(
                                  color: paceLineColor(c),
                                  borderRadius: BorderRadius.circular(
                                    ZRadius.pill,
                                  ),
                                ),
                              ),
                            ),
                            if (row.previousMinor > 0)
                              PositionedDirectional(
                                start: (w * frac(row.previousMinor) - 1).clamp(
                                  0.0,
                                  w - 2,
                                ),
                                top: -3,
                                bottom: -3,
                                width: 2,
                                child: DecoratedBox(
                                  key: Key('cat-tick-${row.categoryId}'),
                                  decoration: BoxDecoration(
                                    color: c.textMuted,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The Overview card: the top four categories of the period.
class WhereItWentCard extends ConsumerWidget {
  const WhereItWentCard({
    super.key,
    required this.code,
    required this.onSeeAll,
    this.limit = 4,
  });
  final String code;
  final VoidCallback onSeeAll;
  final int limit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final donut = ref.watch(donutChartProvider(code));
    return donut.when(
      loading: () => ChartSkeleton(title: l.insightsV2CatTitle),
      error: (_, _) => ChartError(
        title: l.insightsV2CatTitle,
        onRetry: () => ref.invalidate(donutChartProvider(code)),
      ),
      data: (r) => V2Card(
        title: l.insightsV2CatTitle,
        subtitle: l.insightsV2CatSub,
        actionLabel: l.insightsV2CatSeeAll,
        actionKey: const Key('cat-see-all'),
        onAction: onSeeAll,
        child: switch (r) {
          ChartNotEnoughData() => ChartThinState(
            shape: ref.watch(chartsPlusEnabledProvider)
                ? ChartPreviewShape.rows
                : null,
            message: l.insightsThinNoData,
          ),
          ChartReady<CategoryDonut>(:final data) => _Rows(
            code: code,
            donut: data,
            limit: limit,
          ),
        },
      ),
    );
  }
}

class _Rows extends ConsumerWidget {
  const _Rows({required this.code, required this.donut, required this.limit});
  final String code;
  final CategoryDonut donut;
  final int limit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resolved = ref.watch(chartsResolvedPeriodProvider).value;
    final previous = ref.watch(previousDonutProvider(code)).value;
    final rows = rankedCategories(donut, previous: previous, limit: limit);
    final plus = ref.watch(chartsPlusEnabledProvider);
    final hint = plus
        ? AppLocalizations.of(context).insightsCatPageOpenHint
        : null;
    var scale = 0;
    for (final r in rows) {
      if (r.amount.minor > scale) scale = r.amount.minor;
      if (r.previousMinor > scale) scale = r.previousMinor;
    }
    return Column(
      children: [
        for (final r in rows)
          CategoryBarRow(
            row: r,
            currency: Currency.of(code),
            scaleMinor: scale,
            hint: hint,
            // T-418: with charts plus on, a row opens the category page.
            onTap: plus
                ? () => openCategoryPageFromCharts(
                    context,
                    ref,
                    categoryId: r.categoryId,
                    code: code,
                  )
                : resolved == null
                ? null
                : () => openChartDrill(
                    context,
                    code: code,
                    period: resolved.period,
                    previous: resolved.previous,
                    categoryIds: r.categoryId == null
                        ? const {}
                        : {r.categoryId!},
                    includeUncategorized: r.categoryId == null,
                  ),
          ),
      ],
    );
  }
}
