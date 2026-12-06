@Tags(['golden'])
library;

// T-416: not-enough state goldens with the charts-plus gate on; ar + en,
// light + True Black, 100 % and 130 %. Baselines are generated on GitHub.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/features/insights/data/chart_providers.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol/features/insights/presentation/charts/chart_thin.dart';

import 'charts_test_support.dart';

void main() {
  const cards = <(String, ChartId, NotEnoughReason, int, int)>[
    ('week', ChartId.dayHourPattern, NotEnoughReason.tooFewTransactions, 6, 10),
    ('networth', ChartId.netWorth, NotEnoughReason.tooFewSnapshots, 1, 2),
    ('cashflow', ChartId.cashFlow, NotEnoughReason.noData, 0, 1),
  ];
  for (final locale in const [Locale('ar', 'EG'), Locale('en')]) {
    for (final dark in [false, true]) {
      for (final scale in [1.0, 1.3]) {
        final name =
            '${locale.languageCode}_${dark ? 'dark' : 'light'}_${(scale * 100).round()}';
        testWidgets('chart thin plus golden $name', (tester) async {
          await tester.binding.setSurfaceSize(const Size(390, 1100));
          addTearDown(() => tester.binding.setSurfaceSize(null));
          await tester.pumpWidget(
            harness(
              MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                child: Scaffold(
                  body: RepaintBoundary(
                    key: const ValueKey('golden-root'),
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        for (final c in cards)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: ChartNotEnough(
                              chart: c.$2,
                              result: ChartNotEnoughData<Object?>(
                                c.$3,
                                have: c.$4,
                                need: c.$5,
                              ),
                              fallback: 'x',
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              locale: locale,
              dark: dark,
              overrides: [
                ...chartOverrides(),
                chartsPlusEnabledProvider.overrideWithValue(true),
              ],
            ),
          );
          await tester.pump();
          await expectLater(
            find.byKey(const ValueKey('golden-root')),
            matchesGoldenFile('../../../../goldens/chart_thin_plus_$name.png'),
          );
        });
      }
    }
  }
}
