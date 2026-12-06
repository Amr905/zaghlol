// T-418 test support: the S-29 data of the mockup (Dining, November 2026:
// 2,070 in 24 rows, budget 2,500, 31 % of spend) as provider overrides.

import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:zaghlol/core/db/app_database.dart' show CategoryRow;
import 'package:zaghlol/features/insights/data/chart_providers.dart';
import 'package:zaghlol/features/insights/domain/category_page_models.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol/features/insights/domain/chart_period_selection.dart';
import 'package:zaghlol/features/insights/presentation/v2/category_page_providers.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../charts/charts_test_support.dart';

export '../charts/charts_test_support.dart';

CategoryRow diningRow() => CategoryRow(
  id: 'dining',
  systemCode: null,
  parentId: null,
  nameAr: 'الأكل',
  nameEn: 'Dining',
  icon: 'x',
  color: '#000000',
  bucket: 'wants',
  isCustom: 0,
  isArchived: 0,
  sort: 0,
);

Money usd(int minor) => Money(Currency.of('USD'), minor);

/// Figures of the mockup; every field can be replaced.
CategoryPageFigures figures({
  bool exists = true,
  int amount = 207000,
  int count = 24,
  int? left = 43000,
  List<Money> others = const [],
}) => CategoryPageFigures(
  period: ChartPeriod(CivilDate(2026, 10, 25), CivilDate(2026, 11, 24)),
  exists: exists,
  amount: Money(egp, amount),
  count: count,
  shareBp: 3100,
  average: count > 0 ? Money(egp, 8625) : null,
  leftOfBudget: left == null ? null : Money(egp, left),
  otherCurrencies: others,
);

List<CategoryPageBar> bars({int firstWithData = 0}) {
  const vals = [185000, 210000, 196000, 238000, 205000, 207000];
  return [
    for (var i = 0; i < 6; i++)
      CategoryPageBar(
        period: ChartPeriod(
          CivilDate(2026, 6 + i, 1),
          CivilDate(2026, 6 + i, 28),
        ),
        minor: vals[i],
        inProgress: i == 5,
        hasData: i >= firstWithData,
      ),
  ];
}

CategoryPagePlaces places({bool cash = false}) => CategoryPagePlaces(
  top: [
    (key: 'talabat', name: 'Talabat', amount: Money(egp, 76000), count: 16),
    (key: 'mcd', name: 'McDonalds', amount: Money(egp, 33000), count: 2),
  ],
  noPlace: Money(egp, 15000),
  noPlaceCount: 1,
  other: Money(egp, 19000),
  cashNote: cash,
);

/// Overrides of every S-29 section; pass a value or `null` for the default.
List<Override> pageOverrides({
  ChartPeriodSelection selection = ChartPeriodSelection.thisCycle,
  CategoryPageFigures? fig,
  CategoryPagePeriods? periods,
  CategoryPagePlaces? placesData,
  CategoryTip? tip,
  bool noTip = false,
  int count = 24,
  bool placesError = false,
  bool figuresLoading = false,
  Money? previous,
}) => [
  ...chartOverrides(
    selection: selection,
    categories: [diningRow()],
    donut: ChartReady(donutData()),
  ),
  ...pageSectionOverrides(
    fig: fig,
    periods: periods,
    placesData: placesData,
    tip: tip,
    noTip: noTip,
    count: count,
    placesError: placesError,
    figuresLoading: figuresLoading,
    previous: previous,
  ),
];

/// Only the S-29 sections and the charts-plus gate (for tests of the entry
/// points, which bring their own chart overrides).
List<Override> pageSectionOverrides({
  CategoryPageFigures? fig,
  CategoryPagePeriods? periods,
  CategoryPagePlaces? placesData,
  CategoryTip? tip,
  bool noTip = false,
  int count = 24,
  bool placesError = false,
  bool figuresLoading = false,
  Money? previous,
  bool gate = true,
}) => [
  chartsPlusEnabledProvider.overrideWithValue(gate),
  categoryPageFiguresProvider.overrideWith((ref, key) async {
    if (figuresLoading) {
      return Completer<CategoryPageFigures>().future;
    }
    return fig ?? figures();
  }),
  categoryPageCountProvider.overrideWith((ref, key) async => count),
  categoryPagePeriodsProvider.overrideWith(
    (ref, key) async =>
        periods ??
        CategoryPagePeriods(bars: bars(), budgetLine: Money(egp, 250000)),
  ),
  categoryPagePlacesProvider.overrideWith((ref, key) async {
    if (placesError) throw StateError('boom');
    return placesData ?? places();
  }),
  categoryPageTipProvider.overrideWith(
    (ref, key) async => noTip
        ? null
        : tip ??
              const CategoryTip(
                kind: CategoryTipKind.bigPlace,
                placeKey: 'talabat',
                placeSum: 76000,
                shareBp: 3671,
                saving: 38000,
              ),
  ),
  categoryPagePreviousProvider.overrideWith((ref, key) async => previous),
];
