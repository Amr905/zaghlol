// The weekly summary screen: what the Friday notification opens, and the
// "Weekly summary" row of the Insights Overview. One section per currency
// (never summed): the total against the week before, the seven days, and the
// categories. Amounts follow the hide-amounts switch (D-67).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/z_tokens.dart';
import '../../../../core/ui/amount_semantics.dart';
import '../../../../core/ui/z_card.dart';
import '../../../../core/ui/z_empty_state.dart';
import '../../../../core/ui/z_hide_amounts_button.dart';
import '../../../../core/ui/z_money_text.dart';
import '../../../budget/application/budget_providers.dart' show todayProvider;
import '../../application/week_summary_providers.dart';
import '../../domain/chart_models.dart';
import '../../domain/chart_summary.dart';
import '../../domain/overview_models.dart';
import '../../domain/week_summary.dart';
import '../charts/chart_card.dart';
import '../charts/chart_drill.dart';
import '../charts/chart_format.dart';
import '../charts/chart_overview.dart';
import '../charts/chart_period_text.dart';
import '../v2/category_rows.dart';
import '../v2/pace_chart.dart' show paceLineColor;
import '../v2/v2_card.dart';
import '../v2/v2_format.dart';

/// Opens the summary that went out on [day] (`YYYY-MM-DD`), else the newest.
/// Root navigator: a notification tap has no tab.
Future<void> openWeekSummary(BuildContext context, {String? day}) =>
    Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(builder: (_) => WeekSummaryScreen(day: day)),
    );

/// The Insights Overview row that opens the newest summary.
class WeekSummaryRow extends ConsumerWidget {
  const WeekSummaryRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final friday = summaryFridayOn(ref.watch(todayProvider));
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: ZSpacing.md),
      child: ZCard(
        padding: EdgeInsets.zero,
        child: ListTile(
          key: const Key('week-summary-row'),
          minTileHeight: ZSpacing.minTarget,
          leading: Icon(Icons.date_range_outlined, color: c.primary),
          title: Text(
            l.insightsWeekTitle,
            style: ZType.titleSmall.copyWith(color: c.text),
          ),
          subtitle: Text(
            ChartPeriodText.of(context, ref).range(weeklySummaryPeriod(friday)),
            style: ZType.caption.copyWith(color: c.textMuted),
          ),
          // The chevrons mirror themselves in RTL (`matchTextDirection`).
          trailing: Icon(Icons.chevron_right, color: c.textMuted),
          onTap: () => unawaited(openWeekSummary(context)),
        ),
      ),
    );
  }
}

class WeekSummaryScreen extends ConsumerStatefulWidget {
  const WeekSummaryScreen({super.key, this.day});

  /// The day the summary went out (`YYYY-MM-DD`); null: the newest.
  final String? day;

  @override
  ConsumerState<WeekSummaryScreen> createState() => _WeekSummaryScreenState();
}

class _WeekSummaryScreenState extends ConsumerState<WeekSummaryScreen> {
  /// The week the user moved to with the arrows; null until then, so the
  /// asked week is worked out again when "today" catches up (a tap can be
  /// handled before the resume refreshes [todayProvider]).
  CivilDate? _picked;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final today = ref.watch(todayProvider);
    final friday = _picked ?? summaryFridayFor(widget.day, today);
    final period = weeklySummaryPeriod(friday);
    final latest = summaryFridayOn(today);
    final firstDay = ref.watch(weekSummaryFirstDayProvider).value;
    final weeks = ref.watch(weekSummaryProvider(period));
    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        backgroundColor: c.bg,
        title: Text(l.insightsWeekTitle),
        actions: const [ZHideAmountsButton()],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: ZSpacing.sm,
              ),
              child: Row(
                children: [
                  IconButton(
                    key: const Key('week-prev'),
                    tooltip: l.insightsWeekPrevA11y,
                    icon: const Icon(Icons.chevron_left),
                    onPressed: firstDay != null && firstDay < period.from
                        ? () => setState(() => _picked = friday.plusDays(-7))
                        : null,
                  ),
                  Expanded(
                    child: Text(
                      ChartPeriodText.of(context, ref).range(period),
                      key: const Key('week-range'),
                      textAlign: TextAlign.center,
                      style: ZType.titleSmall.copyWith(color: c.text),
                    ),
                  ),
                  IconButton(
                    key: const Key('week-next'),
                    tooltip: l.insightsWeekNextA11y,
                    icon: const Icon(Icons.chevron_right),
                    onPressed: friday < latest
                        ? () => setState(() => _picked = friday.plusDays(7))
                        : null,
                  ),
                ],
              ),
            ),
            Expanded(
              child: weeks.when(
                skipLoadingOnReload: true,
                loading: () => ListView(
                  padding: _padding,
                  children: [ChartSkeleton(title: l.insightsWeekSpent)],
                ),
                error: (_, _) => ListView(
                  padding: _padding,
                  children: [
                    ChartError(
                      title: l.insightsWeekSpent,
                      onRetry: () =>
                          ref.invalidate(weekSummaryProvider(period)),
                    ),
                  ],
                ),
                data: (list) => list.isEmpty
                    ? ZEmptyState(title: l.insightsWeekEmpty)
                    : ListView(
                        padding: _padding,
                        children: [
                          for (final w in list) ...[
                            _TotalCard(week: w, period: period),
                            _CategoriesCard(week: w, period: period),
                          ],
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _padding = EdgeInsetsDirectional.all(ZSpacing.screen);

/// The total, its change against the week before, and the seven days.
class _TotalCard extends ConsumerWidget {
  const _TotalCard({required this.week, required this.period});
  final WeekSummary week;
  final ChartPeriod period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final code = week.spent.currency.code;
    final spent = chartMoney(ref, context, week.spent);
    final hasPrevious = week.previousSpent.minor > 0;
    final change = percentChange(week.spent.minor, week.previousSpent.minor);
    final previous = l.insightsWeekVs(
      isolate(chartMoney(ref, context, week.previousSpent)),
    );
    return V2Card(
      title: l.insightsWeekSpent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            container: true,
            excludeSemantics: true,
            label: a11yAmounts(
              l,
              hasPrevious
                  ? '$spent. ${changeA11y(ref, context, l, change)}. $previous'
                  : spent,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ZMoneyText(
                  key: Key('week-spent-$code'),
                  text: spent,
                  size: ZMoneySize.display,
                ),
                if (hasPrevious)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(top: ZSpacing.xs),
                    child: Wrap(
                      spacing: ZSpacing.sm,
                      runSpacing: ZSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        ChangeChip(
                          change: change,
                          tone: toneOf(change, moreIsGood: false),
                        ),
                        Text(
                          previous,
                          style: ZType.caption.copyWith(color: c.textMuted),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: ZSpacing.lg),
          _DayBars(week: week, period: period),
        ],
      ),
    );
  }
}

/// Seven bars scaled to the biggest day; they run in the reading direction.
class _DayBars extends ConsumerWidget {
  const _DayBars({required this.week, required this.period});
  final WeekSummary week;
  final ChartPeriod period;

  static const double _height = 88;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final currency = week.spent.currency;
    final top = week.daily.fold<int>(1, (a, v) => v > a ? v : a);
    DateTime date(int i) {
      final d = period.from.plusDays(i);
      return DateTime(d.year, d.month, d.day);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final (i, v) in week.daily.indexed)
          Expanded(
            child: Semantics(
              container: true,
              excludeSemantics: true,
              label: a11yAmounts(
                l,
                l.insightsWeekDayA11y(
                  DateFormat.EEEE(lang).format(date(i)),
                  chartMoney(ref, context, Money(currency, v)),
                ),
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: ZSpacing.xs / 2,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (v > 0)
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          isolate(v2AxisMoney(ref, context, v, currency)),
                          style: ZType.caption.copyWith(color: c.textMuted),
                        ),
                      ),
                    const SizedBox(height: ZSpacing.xs),
                    Container(
                      key: Key('week-bar-${currency.code}-$i'),
                      height: v <= 0 ? 3 : 3 + (_height - 3) * v / top,
                      decoration: BoxDecoration(
                        color: v <= 0 ? c.surfaceAlt : paceLineColor(c),
                        borderRadius: BorderRadius.circular(ZRadius.sm),
                      ),
                    ),
                    const SizedBox(height: ZSpacing.xs),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        DateFormat.E(lang).format(date(i)),
                        style: ZType.caption.copyWith(color: c.textMuted),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Every category of the week, biggest first; a row opens its transactions.
class _CategoriesCard extends ConsumerWidget {
  const _CategoriesCard({required this.week, required this.period});
  final WeekSummary week;
  final ChartPeriod period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final currency = week.spent.currency;
    final covered = week.donut.coveredEarlier;
    final rows = rankedCategories(week.donut, previous: week.previousDonut);
    var scale = 0;
    for (final r in rows) {
      if (r.amount.minor > scale) scale = r.amount.minor;
      if (r.previousMinor > scale) scale = r.previousMinor;
    }
    return V2Card(
      title: l.insightsV2CatTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final r in rows)
            CategoryBarRow(
              row: r,
              currency: currency,
              scaleMinor: scale,
              onTap: () => unawaited(
                openChartDrill(
                  context,
                  code: currency.code,
                  period: period,
                  previous: ChartPeriod(
                    period.from.plusDays(-period.lengthDays),
                    period.from.plusDays(-1),
                  ),
                  categoryIds: r.categoryId == null
                      ? const {}
                      : {r.categoryId!},
                  includeUncategorized: r.categoryId == null,
                ),
              ),
            ),
          // Why the categories can add up to more than the total.
          if (covered != null && covered.minor > 0)
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                vertical: ZSpacing.sm,
              ),
              child: Text(
                l.insightsCoveredEarlier(chartMoney(ref, context, covered)),
                key: Key('week-covered-${currency.code}'),
                style: ZType.caption.copyWith(
                  color: ZColors.of(context).textMuted,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
