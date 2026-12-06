@Tags(['golden'])
library;

// T-420: S-21 compare goldens. Categories, Top places and Cards & wallets,
// ar + en x light + True Black x 100 % / 130 %, the tooltip open (it opens on
// the changed-most item), and hide amounts. PNG baselines are not committed;
// they come from the GitHub run.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/features/insights/domain/chart_compare_periods.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol/features/insights/presentation/chart_detail.dart';

import 'compare_test_support.dart';

Future<void> _shoot(
  WidgetTester tester, {
  required String name,
  required ChartId chart,
  required Locale locale,
  required bool dark,
  required double scale,
  bool hidden = false,
}) async {
  final overrides = switch (chart) {
    ChartId.topMerchants => compareOverrides(
      chart: chart,
      options: [CompareBasis.previous, CompareBasis.average],
      data: {
        for (final b in [CompareBasis.previous, CompareBasis.average])
          b: compareData(
            chart: chart,
            basis: b,
            now: {'c': p(900), 't': p(760), 'u': p(300)},
            then: {'c': p(500), 't': p(740), 'u': p(310)},
            names: {'c': 'Carrefour', 't': 'Talabat', 'u': 'Uber'},
            maxNamed: 5,
          ),
      },
    ),
    ChartId.cardsSplit => compareOverrides(
      chart: chart,
      options: [CompareBasis.previous, CompareBasis.average],
      data: {
        for (final b in [CompareBasis.previous, CompareBasis.average])
          b: compareData(
            chart: chart,
            basis: b,
            now: {'a1': p(700), 'a2': p(300)},
            then: {'a1': p(400), 'a2': p(310)},
            names: {'a1': 'CIB 1234', 'a2': 'Visa 5678'},
          ),
      },
    ),
    _ => compareOverrides(),
  };
  await pumpCompare(
    tester,
    chart: chart,
    locale: locale,
    dark: dark,
    scale: scale,
    hidden: hidden,
    size: const Size(390, 1500),
    overrides: overrides,
    wrap: RepaintBoundary(
      key: const ValueKey('golden-root'),
      child: ChartDetailScreen(chart: chart, code: 'EGP'),
    ),
  );
  await expectLater(
    find.byKey(const ValueKey('golden-root')),
    matchesGoldenFile('../../../../../goldens/chart_compare_$name.png'),
  );
}

void main() {
  const charts = {
    ChartId.categoryDonut: 'categories',
    ChartId.topMerchants: 'places',
    ChartId.cardsSplit: 'cards',
  };
  for (final entry in charts.entries) {
    for (final locale in const [Locale('ar', 'EG'), Locale('en')]) {
      for (final dark in [false, true]) {
        for (final scale in [1.0, 1.3]) {
          final name =
              '${entry.value}_${locale.languageCode}_'
              '${dark ? 'dark' : 'light'}${scale == 1.0 ? '' : '_x1.3'}';
          testWidgets('compare golden $name', (tester) async {
            await _shoot(
              tester,
              name: name,
              chart: entry.key,
              locale: locale,
              dark: dark,
              scale: scale,
            );
          });
        }
      }
    }
  }
  for (final locale in const [Locale('ar', 'EG'), Locale('en')]) {
    testWidgets('compare golden hidden amounts ${locale.languageCode}', (
      tester,
    ) async {
      await _shoot(
        tester,
        name: 'categories_hidden_${locale.languageCode}',
        chart: ChartId.categoryDonut,
        locale: locale,
        dark: false,
        scale: 1.0,
        hidden: true,
      );
    });
  }
}
