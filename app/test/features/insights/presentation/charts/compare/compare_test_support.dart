// T-420 test support: the S-21 compare data of the mockup (Dec vs Nov style,
// here the budget month November vs October), as provider overrides.
// Synthetic data only.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart' show CategoryRow;
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations.dart';
import 'package:zaghlol/features/gold/application/gating.dart';
import 'package:zaghlol/features/insights/application/chart_compare_providers.dart';
import 'package:zaghlol/features/insights/data/chart_providers.dart';
import 'package:zaghlol/features/insights/domain/chart_compare_periods.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol/features/insights/presentation/chart_detail.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../../../support/hide_amounts_support.dart';
import '../../category_page/category_page_test_support.dart'
    show pageSectionOverrides;
import '../charts_test_support.dart';

export '../charts_test_support.dart';

const arLocale = Locale('ar', 'EG');
const enLocale = Locale('en');

CategoryRow catRow(String id, String en, String ar) => CategoryRow(
  id: id,
  systemCode: null,
  parentId: null,
  nameAr: ar,
  nameEn: en,
  icon: 'x',
  color: '#000000',
  bucket: 'wants',
  isCustom: 0,
  isArchived: 0,
  sort: 0,
);

final List<CategoryRow> compareCats = [
  catRow('eat', 'Eating out', 'الأكل بره'),
  catRow('bills', 'Bills', 'فواتير'),
  catRow('groc', 'Groceries', 'السوبر ماركت'),
  catRow('trans', 'Transport', 'المواصلات'),
  catRow('fun', 'Fun', 'الترفيه'),
  catRow('misc', 'Misc', 'متفرقات'),
  catRow('misc2', 'Misc two', 'متفرقات تانية'),
];

/// Whole pounds to minor units.
int p(int pounds) => pounds * 100;

/// November (shown) and October (compared): Bills is +285 (+31 %).
Map<String, int> novNow() => {
  'eat': p(1350),
  'bills': p(1200),
  'groc': p(980),
  'trans': p(760),
  'fun': p(420),
  'misc': p(300),
  'misc2': p(174),
};

Map<String, int> octThen() => {
  'eat': p(1330),
  'bills': p(915),
  'groc': p(950),
  'trans': p(740),
  'fun': p(410),
  'misc': p(300),
  'misc2': p(170),
};

CompareData compareData({
  ChartId chart = ChartId.categoryDonut,
  CompareBasis basis = CompareBasis.previous,
  Map<String, int>? now,
  Map<String, int>? then,
  Map<String, String> names = const {},
  int? maxNamed,
  String code = 'EGP',
  bool capped = true,
}) => CompareData(
  chart: chart,
  code: code,
  basis: basis,
  thenPeriods: basis == CompareBasis.lastYear
      ? [ChartPeriod(CivilDate(2025, 10, 25), CivilDate(2025, 11, 24))]
      : basis == CompareBasis.average
      ? [
          ChartPeriod(CivilDate(2026, 9, 25), CivilDate(2026, 10, 24)),
          ChartPeriod(CivilDate(2026, 8, 25), CivilDate(2026, 9, 24)),
          ChartPeriod(CivilDate(2026, 7, 25), CivilDate(2026, 8, 24)),
        ]
      : [ChartPeriod(CivilDate(2026, 9, 25), CivilDate(2026, 10, 24))],
  capped: capped,
  now: now ?? novNow(),
  then: then ?? octThen(),
  names: names,
  maxNamed: maxNamed,
);

/// Records what the control stores.
class FakeCompareSetting extends ChartCompareSettingNotifier {
  FakeCompareSetting(this.initial);
  final CompareBasis initial;
  static final List<CompareBasis> writes = [];

  @override
  Future<CompareBasis> build() async => initial;

  @override
  Future<void> select(CompareBasis basis) async {
    writes.add(basis);
    state = AsyncData(basis);
  }
}

/// Everything S-21 needs to show compare for [chart].
List<Override> compareOverrides({
  ChartId chart = ChartId.categoryDonut,
  bool plus = true,
  List<CompareBasis> options = const [
    CompareBasis.previous,
    CompareBasis.average,
    CompareBasis.lastYear,
  ],
  CompareBasis stored = CompareBasis.previous,
  Map<CompareBasis, CompareData>? data,
  Object? optionsError,
  Object? dataError,
  bool optionsLoading = false,
  bool pageSections = false,
  List<CategoryRow>? categories,
  List<Currency>? currencies,
  ChartResult<CategoryDonut>? donut,
  ChartResult<List<MerchantSpend>>? top,
}) {
  FakeCompareSetting.writes.clear();
  final byBasis =
      data ??
      {
        CompareBasis.previous: compareData(chart: chart),
        CompareBasis.average: compareData(
          chart: chart,
          basis: CompareBasis.average,
        ),
        CompareBasis.lastYear: compareData(
          chart: chart,
          basis: CompareBasis.lastYear,
        ),
      };
  return [
    ...chartOverrides(
      categories: categories ?? compareCats,
      currencies: currencies,
      donut: donut,
      top: top,
    ),
    if (pageSections)
      ...pageSectionOverrides(gate: plus)
    else
      chartsPlusEnabledProvider.overrideWithValue(plus),
    chartsOpenToFreeProvider.overrideWithValue(true),
    chartCompareSettingProvider.overrideWith(() => FakeCompareSetting(stored)),
    compareOptionsProvider.overrideWith((ref, key) async {
      if (optionsLoading) return Completer<List<CompareBasis>>().future;
      if (optionsError != null) throw optionsError;
      return plus ? options : const [];
    }),
    chartCompareProvider.overrideWith((ref, key) async {
      if (dataError != null) throw dataError;
      return byBasis[key.$3];
    }),
  ];
}

Future<void> pumpCompare(
  WidgetTester tester, {
  ChartId chart = ChartId.categoryDonut,
  Locale locale = enLocale,
  bool dark = false,
  double scale = 1.0,
  Size size = const Size(390, 2000),
  List<Override>? overrides,
  bool hidden = false,
  Widget? wrap,
}) async {
  await initDateFormatting();
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    harness(
      wrap ?? ChartDetailScreen(chart: chart, code: 'EGP'),
      locale: locale,
      dark: dark,
      scale: scale,
      hideAmounts: HideAmountsHarness(hidden: hidden),
      overrides: overrides ?? compareOverrides(chart: chart),
    ),
  );
  await tester.pumpAndSettle();
}

AppLocalizations lOf(WidgetTester t) =>
    AppLocalizations.of(t.element(find.byType(ChartDetailScreen)));

/// The tooltip's two lines.
({String? l1, String? l2}) tipText(WidgetTester t) {
  final a = find.byKey(const Key('compare-tip-line1'));
  final b = find.byKey(const Key('compare-tip-line2'));
  return (
    l1: a.evaluate().isEmpty ? null : clean(t.widget<Text>(a).data!),
    l2: b.evaluate().isEmpty ? null : clean(t.widget<Text>(b).data!),
  );
}

/// [x] without the bidi isolates the formatters add around amounts.
String clean(String x) => x.replaceAll(RegExp('[\u2066-\u2069]'), '');

/// The line's text (Captain Zaghlol's note), cleaned.
String lineText(WidgetTester t) =>
    clean(t.widget<Text>(find.byKey(const Key('zaghlol-note-text'))).data!);

/// Like [pumpCompare] but pumps a single frame (a loading provider never
/// settles).
Future<void> pumpCompareNoSettle(
  WidgetTester tester, {
  Locale locale = enLocale,
  List<Override>? overrides,
}) async {
  await initDateFormatting();
  await tester.binding.setSurfaceSize(const Size(390, 2000));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    harness(
      const ChartDetailScreen(chart: ChartId.categoryDonut, code: 'EGP'),
      locale: locale,
      overrides: overrides ?? compareOverrides(),
    ),
  );
  await tester.pump();
  await tester.pump();
}

/// [s] inside the bidi isolates the UI puts around place and card names.
String iso(String s) =>
    '${String.fromCharCode(0x2068)}$s${String.fromCharCode(0x2069)}';
