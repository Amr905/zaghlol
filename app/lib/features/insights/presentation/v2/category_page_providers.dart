// T-414 (charts-plus §3, FR-CHT-15..19): the providers behind S-29. One
// provider per section so each loads and fails alone (UX 2.7). Each resolves
// the key's period itself; nothing here follows the Charts screen's current
// selection. All `autoDispose`; money stays integer minor units per currency.

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../../core/db/app_database_providers.dart';
import '../../../budget/application/budget_providers.dart';
import '../../../budget/presentation/budget_providers_ui.dart'
    show budgetProgressFor;
import '../../data/chart_providers.dart';
import '../../domain/category_page_models.dart';
import '../../domain/chart_models.dart';
import '../../domain/chart_period_selection.dart';
import '../chart_explain_providers.dart' show essentialCategoryIdsProvider;
import 'categories_providers.dart';

export '../../domain/category_page_models.dart';

/// Names of any category row, archived ("deleted") included; null when the
/// id has no row at all. The caller falls back to its "other" label.
final categoryNameProvider = FutureProvider.autoDispose
    .family<CategoryNames?, String>((ref, id) async {
      final db = await ref.watch(appDatabaseProvider.future);
      final rows =
          await (db.select(db.categories)
                ..where((c) => c.id.equals(id))
                ..orderBy([(c) => OrderingTerm.asc(c.sort)]))
              .get();
      if (rows.isEmpty) return null;
      return (ar: rows.first.nameAr, en: rows.first.nameEn);
    }, name: 'categoryNameProvider');

/// The key's selection resolved on today's date under the payday schedule.
final categoryPageResolvedProvider = FutureProvider.autoDispose
    .family<ResolvedChartPeriod, CategoryPageKey>((ref, key) async {
      final schedule = await ref.watch(paydayScheduleProvider.future);
      return key.selection.resolveAll(ref.watch(todayProvider), schedule);
    }, name: 'categoryPageResolvedProvider');

ChartFilter _filter(String code) => ChartFilter(currency: Currency.of(code));

CategorySlice? _sliceIn(ChartResult<CategoryDonut> r, String? id) {
  if (r case ChartReady<CategoryDonut>(:final data)) {
    for (final s in data.slices) {
      if (s.categoryId == id) return s;
    }
  }
  return null;
}

/// Header and the three figures.
final categoryPageFiguresProvider = FutureProvider.autoDispose
    .family<CategoryPageFigures, CategoryPageKey>((ref, key) async {
      final resolved = await ref.watch(
        categoryPageResolvedProvider(key).future,
      );
      final repo = await ref.watch(chartRepositoryProvider.future);
      final schedule = await ref.watch(paydayScheduleProvider.future);
      final currency = Currency.of(key.code);
      final slice = _sliceIn(
        await repo.categoryDonut(resolved.period, _filter(key.code)),
        key.categoryId,
      );
      final amount = slice?.amount ?? Money.zero(currency);
      final count = slice?.count ?? 0;

      // Left of budget: one cycle, a category budget in this currency (BR-CHT-07).
      Money? left;
      final id = key.categoryId;
      if (slice != null && id != null && resolved.isCycle) {
        final cycle = schedule.cycleOn(resolved.period.from);
        final progress = (await budgetProgressFor(ref, cycle))[(id, currency)];
        left = progress?.remaining;
      }

      var budgetElsewhere = false;
      if (id != null && left == null) {
        final budgets = await repo.categoryBudgets(id);
        budgetElsewhere = budgets.keys.any((c) => c != currency);
      }

      final others = <Money>[];
      for (final c in await repo.currenciesWithActivity(resolved.period)) {
        if (c == currency) continue;
        final s = _sliceIn(
          await repo.categoryDonut(resolved.period, ChartFilter(currency: c)),
          key.categoryId,
        );
        if (s != null && s.amount.minor > 0) others.add(s.amount);
      }
      return CategoryPageFigures(
        period: resolved.period,
        exists: slice != null,
        amount: amount,
        count: count,
        shareBp: slice?.shareBp ?? 0,
        average: count > 0
            ? Money(currency, meanMinor(amount.minor, count))
            : null,
        leftOfBudget: left,
        budgetInOtherCurrency: budgetElsewhere,
        otherCurrencies: others,
      );
    }, name: 'categoryPageFiguresProvider');

/// The count the "all transactions" button shows: the slice's own count, equal
/// to the rows of the chart-scoped drill list (FR-CHT-19).
final categoryPageCountProvider = FutureProvider.autoDispose
    .family<int, CategoryPageKey>((ref, key) async {
      final resolved = await ref.watch(
        categoryPageResolvedProvider(key).future,
      );
      final repo = await ref.watch(chartRepositoryProvider.future);
      return _sliceIn(
            await repo.categoryDonut(resolved.period, _filter(key.code)),
            key.categoryId,
          )?.count ??
          0;
    }, name: 'categoryPageCountProvider');

/// Six periods ending at the chosen one, plus the budget line (FR-CHT-16).
final categoryPagePeriodsProvider = FutureProvider.autoDispose
    .family<CategoryPagePeriods, CategoryPageKey>((ref, key) async {
      final resolved = await ref.watch(
        categoryPageResolvedProvider(key).future,
      );
      final repo = await ref.watch(chartRepositoryProvider.future);
      final schedule = await ref.watch(paydayScheduleProvider.future);
      final today = ref.watch(todayProvider);
      final bars = await categoryTrendFor(
        repo: repo,
        resolved: resolved,
        schedule: schedule,
        today: today,
        code: key.code,
        categoryId: key.categoryId,
      );
      final first = await repo.firstDataDay();
      Money? line;
      final id = key.categoryId;
      if (id != null && resolved.bucketKind == ChartBucketKind.cycle) {
        line = (await repo.categoryBudgets(id))[Currency.of(key.code)];
      }
      return CategoryPagePeriods(
        bars: [
          for (final b in bars)
            CategoryPageBar(
              period: b.period,
              minor: b.minor,
              inProgress: b.inProgress,
              hasData: first != null && b.period.to >= first,
            ),
        ],
        budgetLine: line,
      );
    }, name: 'categoryPagePeriodsProvider');

/// Where it goes: top 5 places, no place, other (FR-CHT-17, BR-CHT-09).
final categoryPagePlacesProvider = FutureProvider.autoDispose
    .family<CategoryPagePlaces, CategoryPageKey>((ref, key) async {
      final resolved = await ref.watch(
        categoryPageResolvedProvider(key).future,
      );
      final repo = await ref.watch(chartRepositoryProvider.future);
      final currency = Currency.of(key.code);
      final f = _filter(key.code);
      if (key.categoryId == 'sys:cash' || key.categoryId == 'sys:savings') {
        // T-431: savings transfers are not places; no rows, no "other".
        return CategoryPagePlaces(
          top: const [],
          noPlace: null,
          noPlaceCount: 0,
          other: null,
          cashNote: key.categoryId == 'sys:cash',
        );
      }
      final uncat = key.categoryId == null;
      final all = await repo.merchantTotals(
        resolved.period,
        f,
        categoryId: key.categoryId,
        uncategorised: uncat,
      );
      final none = await repo.noPlaceTotal(
        resolved.period,
        f,
        categoryId: key.categoryId,
        uncategorised: uncat,
      );
      final slice =
          _sliceIn(
            await repo.categoryDonut(resolved.period, f),
            key.categoryId,
          )?.amount.minor ??
          0;
      final top = all.take(5).toList();
      final noPlace = none.amount.minor > 0 ? none.amount.minor : 0;
      final rest = slice - top.fold<int>(0, (a, r) => a + r.sum) - noPlace;
      return CategoryPagePlaces(
        top: [
          for (final r in top)
            (
              key: r.key,
              name: r.name,
              amount: Money(currency, r.sum),
              count: r.count,
            ),
        ],
        noPlace: noPlace > 0 ? Money(currency, noPlace) : null,
        noPlaceCount: noPlace > 0 ? none.count : 0,
        other: rest > 0 ? Money(currency, rest) : null,
        cashNote: false,
      );
    }, name: 'categoryPagePlacesProvider');

/// The one tip line, or null (BR-CHT-10).
final categoryPageTipProvider = FutureProvider.autoDispose
    .family<CategoryTip?, CategoryPageKey>((ref, key) async {
      final resolved = await ref.watch(
        categoryPageResolvedProvider(key).future,
      );
      final repo = await ref.watch(chartRepositoryProvider.future);
      final f = _filter(key.code);
      final slice = _sliceIn(
        await repo.categoryDonut(resolved.period, f),
        key.categoryId,
      );
      if (slice == null) return null;
      final id = key.categoryId;
      final places = id == 'sys:cash' || id == 'sys:savings'
          ? const <({String key, String name, int sum, int count})>[]
          : await repo.merchantTotals(
              resolved.period,
              f,
              categoryId: id,
              uncategorised: id == null,
            );
      final previous = _sliceIn(
        await repo.categoryDonut(resolved.previous, f),
        id,
      )?.amount.minor;
      final essential =
          id != null &&
          (await ref.watch(essentialCategoryIdsProvider.future)).contains(id);
      return categoryTip(
        uncategorised: id == null,
        essential: essential,
        currentPeriod: resolved.period.contains(ref.watch(todayProvider)),
        sliceMinor: slice.amount.minor,
        topPlace: places.isEmpty
            ? null
            : (
                key: places.first.key,
                sum: places.first.sum,
                count: places.first.count,
              ),
        previousMinor: previous,
      );
    }, name: 'categoryPageTipProvider');

/// T-418: the same category's slice in the period before (null when it had
/// none). The "change" tip names the difference in money, which the pure tip
/// (basis points only) cannot.
final categoryPagePreviousProvider = FutureProvider.autoDispose
    .family<Money?, CategoryPageKey>((ref, key) async {
      final resolved = await ref.watch(
        categoryPageResolvedProvider(key).future,
      );
      final repo = await ref.watch(chartRepositoryProvider.future);
      return _sliceIn(
        await repo.categoryDonut(resolved.previous, _filter(key.code)),
        key.categoryId,
      )?.amount;
    }, name: 'categoryPagePreviousProvider');
