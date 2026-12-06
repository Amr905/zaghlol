// T-413 (charts-plus §2, D-110): the compare read model for the Categories,
// Top places and Cards & wallets charts. Per item "now" (the chart's own
// value) and "then" (the compared period(s), per item mean for the average).
// Integer minor units of one currency, never summed across currencies. The
// provider returns raw per-side maps; grouping (which depends on the plot
// width) is the pure [CompareData.grouped]. Nothing here logs.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/settings/setting_key.dart';
import '../../../core/settings/settings_providers.dart';
import '../../budget/application/budget_providers.dart';
import '../../gold/application/gating.dart';
import '../data/chart_providers.dart';
import '../data/chart_repository.dart';
import '../domain/chart_models.dart';
import '../domain/chart_compare_periods.dart';
import 'chart_gate.dart';
import 'chart_period_providers.dart';

/// The charts that can be compared (FR-CHT-09).
const Set<ChartId> compareCharts = {
  ChartId.categoryDonut,
  ChartId.topMerchants,
  ChartId.cardsSplit,
};

/// The remembered choice (`charts.compare`, A-80). Unset or unreadable text
/// is `previous`. It travels in the settings backup like `charts.period`.
final SettingKey<CompareBasis> chartCompareSetting =
    SettingKey.enumeration<CompareBasis>(
      'charts.compare',
      CompareBasis.values,
      byDefault: CompareBasis.previous,
    );

final chartCompareSettingProvider =
    AsyncNotifierProvider.autoDispose<
      ChartCompareSettingNotifier,
      CompareBasis
    >(ChartCompareSettingNotifier.new, name: 'chartCompareSettingProvider');

class ChartCompareSettingNotifier extends AsyncNotifier<CompareBasis> {
  @override
  Future<CompareBasis> build() async {
    final repo = await ref.watch(settingsRepositoryProvider.future);
    return repo.get(chartCompareSetting);
  }

  /// Applies [basis] at once and saves it. A failed save only means the
  /// choice does not survive a restart (a display preference).
  Future<void> select(CompareBasis basis) async {
    state = AsyncData(basis);
    try {
      final repo = await ref.read(settingsRepositoryProvider.future);
      await repo.set(chartCompareSetting, basis);
    } on Exception {
      // Deliberately not rethrown; nothing sensitive to log.
    }
  }
}

/// One chart's compare input: the raw sides and what is needed to group them.
final class CompareData {
  const CompareData({
    required this.chart,
    required this.code,
    required this.basis,
    required this.thenPeriods,
    required this.capped,
    required this.now,
    required this.then,
    required this.names,
    this.maxNamed,
  });

  final ChartId chart;
  final String code;
  final CompareBasis basis;

  /// The compared period(s); the average has 2..3 (its label count).
  final List<ChartPeriod> thenPeriods;
  final bool capped;

  /// Id -> minor units (> 0) in the period shown. Categories: `''` is
  /// uncategorised. Places: the merchant key. Cards: the account id.
  final Map<String, int> now;

  /// Id -> minor units (> 0) in the compared period(s); for the average the
  /// per-item mean over [thenPeriods] (BR-CHT-03).
  final Map<String, int> then;

  /// Display names the read model knows (places, cards); empty for
  /// categories, which the UI names from the category rows.
  final Map<String, String> names;

  /// Most named items (Top places: `topMerchantsLimitFor`, Free 5).
  final int? maxNamed;

  /// How many periods the average counted (1 for the others).
  int get countedPeriods => thenPeriods.length;

  bool get hasThen => then.values.any((v) => v > 0);

  /// The groups to draw for a plot that fits [maxGroups] (UX-D-28), capped
  /// by [maxNamed], and what changed most.
  CompareGrouping grouped({required int maxGroups}) {
    final cap = maxNamed == null
        ? maxGroups
        : (maxGroups < maxNamed! ? maxGroups : maxNamed!);
    final groups = groupForCompare(now, then, maxGroups: cap);
    return CompareGrouping(
      groups: groups,
      headline: headline(groups),
      totalNow: groups.fold(0, (a, g) => a + g.now),
      totalThen: groups.fold(0, (a, g) => a + g.then),
    );
  }
}

final class CompareGrouping {
  const CompareGrouping({
    required this.groups,
    required this.headline,
    required this.totalNow,
    required this.totalThen,
  });

  final List<CompareGroup> groups;
  final CompareHeadline headline;
  final int totalNow;
  final int totalThen;
}

ChartFilter _filter(String code) => ChartFilter(currency: Currency.of(code));

typedef _Side = ({Map<String, int> sums, Map<String, String> names});

Future<_Side> _side(
  ChartRepository repo,
  ChartId chart,
  ChartPeriod p,
  ChartFilter f, {
  required bool shown,
}) async {
  switch (chart) {
    case ChartId.categoryDonut:
      if (shown) {
        final r = await repo.categoryDonut(p, f);
        return (
          sums: {
            if (r case ChartReady<CategoryDonut>(:final data))
              for (final s in data.slices)
                if (s.amount.minor > 0) s.categoryId ?? '': s.amount.minor,
          },
          names: const <String, String>{},
        );
      }
      return (
        sums: await repo.categoryTotals(p, f),
        names: const <String, String>{},
      );
    case ChartId.topMerchants:
      final rows = await repo.merchantTotals(p, f);
      return (
        sums: {
          for (final r in rows)
            if (r.sum > 0) r.key: r.sum,
        },
        names: {for (final r in rows) r.key: r.name},
      );
    case ChartId.cardsSplit:
      final r = await repo.cardsSplit(p, f);
      final cards = r is ChartReady<List<CardSpend>>
          ? r.data
          : const <CardSpend>[];
      return (
        sums: {
          for (final c in cards)
            if (c.spend.minor > 0) c.accountId: c.spend.minor,
        },
        names: {for (final c in cards) c.accountId: c.label},
      );
    default:
      throw ArgumentError('chart cannot be compared');
  }
}

/// The compare options of a chart: the ones that exist for this period and
/// data, in the order previous, average, last year. Empty while the charts
/// plus gate is off and for charts without compare.
final compareOptionsProvider = FutureProvider.autoDispose
    .family<List<CompareBasis>, (ChartId, String)>((ref, key) async {
      if (!ref.watch(chartsPlusEnabledProvider)) return const [];
      if (!compareCharts.contains(key.$1)) return const [];
      final resolved = await ref.watch(chartsResolvedPeriodProvider.future);
      final schedule = await ref.watch(paydayScheduleProvider.future);
      final repo = await ref.watch(chartRepositoryProvider.future);
      final today = ref.watch(todayProvider);
      final first = await repo.firstDataDay();
      final out = <CompareBasis>[];
      // "previous" is offered when the query it runs anyway found a counted
      // spend item in the compared period (the same memoised read).
      final prev = await ref.watch(
        chartCompareProvider((key.$1, key.$2, CompareBasis.previous)).future,
      );
      if (prev != null && prev.hasThen) out.add(CompareBasis.previous);
      for (final b in [CompareBasis.average, CompareBasis.lastYear]) {
        if (compareTarget(b, resolved, today, schedule, firstDataDay: first) !=
            null) {
          out.add(b);
        }
      }
      return out;
    }, name: 'compareOptionsProvider');

/// The basis to show: the stored pick when it is offered, else the first
/// offered one (null when none). The stored pick is never overwritten.
final chartCompareEffectiveProvider = FutureProvider.autoDispose
    .family<CompareBasis?, (ChartId, String)>((ref, key) async {
      final stored = await ref.watch(chartCompareSettingProvider.future);
      final options = await ref.watch(compareOptionsProvider(key).future);
      if (options.isEmpty) return null;
      return options.contains(stored) ? stored : options.first;
    }, name: 'chartCompareEffectiveProvider');

/// Now and then per item for [key] (chart, currency code, basis); null when
/// the basis is not offered for the chosen period.
final chartCompareProvider = FutureProvider.autoDispose
    .family<CompareData?, (ChartId, String, CompareBasis)>((ref, key) async {
      final (chart, code, basis) = key;
      if (!compareCharts.contains(chart)) {
        throw ArgumentError('chart cannot be compared');
      }
      final resolved = await ref.watch(chartsResolvedPeriodProvider.future);
      final schedule = await ref.watch(paydayScheduleProvider.future);
      final repo = await ref.watch(chartRepositoryProvider.future);
      final today = ref.watch(todayProvider);
      final first = await repo.firstDataDay();
      final target = compareTarget(
        basis,
        resolved,
        today,
        schedule,
        firstDataDay: first,
      );
      if (target == null) return null;
      final f = _filter(code);
      final nowSide = await _side(repo, chart, resolved.period, f, shown: true);
      final sums = <String, int>{};
      final names = {...nowSide.names};
      for (final p in target.periods) {
        final s = await _side(repo, chart, p, f, shown: false);
        names.addAll({
          for (final e in s.names.entries) e.key: names[e.key] ?? e.value,
        });
        s.sums.forEach((id, v) => sums[id] = (sums[id] ?? 0) + v);
      }
      final n = target.periods.length;
      final then = n == 1
          ? sums
          : {for (final e in sums.entries) e.key: meanMinor(e.value, n)};
      return CompareData(
        chart: chart,
        code: code,
        basis: basis,
        thenPeriods: target.periods,
        capped: target.capped,
        now: nowSide.sums,
        then: then,
        names: names,
        maxNamed: chart == ChartId.topMerchants
            ? topMerchantsLimitFor(ref.watch(entitlementStateProvider))
            : null,
      );
    }, name: 'chartCompareProvider');
