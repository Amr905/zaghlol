// The figures of one summary week, per currency with spending (primary
// currency first). Reads the chart repository, like the notification does.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/settings/settings_providers.dart';
import '../data/chart_providers.dart';
import '../domain/chart_models.dart';
import '../domain/week_summary.dart';

final weekSummaryProvider = FutureProvider.autoDispose
    .family<List<WeekSummary>, ChartPeriod>((ref, period) async {
      final primary = ref.watch(primaryCurrencyProvider).value;
      final repo = await ref.watch(chartRepositoryProvider.future);
      final before = ChartPeriod(
        period.from.plusDays(-period.lengthDays),
        period.from.plusDays(-1),
      );
      final out = <WeekSummary>[];
      for (final currency in await repo.currenciesWithActivity(period)) {
        final f = ChartFilter(currency: currency);
        final now = await repo.categoryDonut(period, f);
        // Same rule as the notification: no spending, no summary.
        if (now is! ChartReady<CategoryDonut>) continue;
        if (now.data.total.minor <= 0) continue;
        final prev = await repo.categoryDonut(before, f);
        final prevDonut = prev is ChartReady<CategoryDonut> ? prev.data : null;
        out.add(
          WeekSummary(
            donut: now.data,
            daily: await repo.dailySpend(period, f),
            previousSpent: prevDonut?.total ?? Money.zero(currency),
            previousDonut: prevDonut,
          ),
        );
      }
      return [
        ...out.where((w) => w.spent.currency == primary),
        ...out.where((w) => w.spent.currency != primary),
      ];
    }, name: 'weekSummaryProvider');

/// The user's first day with data: no summary week ends before it.
final weekSummaryFirstDayProvider = FutureProvider.autoDispose<CivilDate?>(
  (ref) async =>
      (await ref.watch(chartRepositoryProvider.future)).firstDataDay(),
  name: 'weekSummaryFirstDayProvider',
);
