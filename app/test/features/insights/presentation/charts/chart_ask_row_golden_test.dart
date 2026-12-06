@Tags(['golden'])
library;

// T-417: the chip row on S-21 (ar + en, light + True Black, 100 % + 130 % text)
// and the Ask screen pushed over a chart (header with its back button). The
// chips gate is on here; the gate-off pages are the existing chart_detail
// goldens. PNGs are not committed (baselines come from GitHub).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';

import 'chart_ask_row_test.dart'
    show AskRowEngine, askRowOverrides, paceFigure, pumpAskRow;

import 'package:zaghlol_domain/zaghlol_domain.dart' show PaceState;

void main() {
  for (final locale in const [Locale('ar', 'EG'), Locale('en')]) {
    for (final dark in [false, true]) {
      for (final scale in [1.0, 1.3]) {
        final name =
            '${locale.languageCode}_${dark ? 'dark' : 'light'}_${(scale * 100).round()}';
        testWidgets('chip row golden $name', (tester) async {
          await pumpAskRow(
            tester,
            chart: ChartId.burnCurve,
            locale: locale,
            dark: dark,
            scale: scale,
            overrides: askRowOverrides(
              engine: AskRowEngine(pace: paceFigure(PaceState.faster)),
            ),
          );
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('../../../../goldens/chart_ask_row_$name.png'),
          );
        });
      }
    }
  }

  for (final locale in const [Locale('ar', 'EG'), Locale('en')]) {
    final tag = locale.languageCode;
    testWidgets('pushed Ask header golden $tag', (tester) async {
      await pumpAskRow(
        tester,
        chart: ChartId.cashFlow,
        locale: locale,
        overrides: askRowOverrides(engine: AskRowEngine()),
      );
      await tester.tap(find.byKey(const ValueKey('chart-ask-savings')));
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('../../../../goldens/chart_ask_pushed_$tag.png'),
      );
    });
  }
}
