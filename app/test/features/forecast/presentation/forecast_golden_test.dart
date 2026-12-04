@Tags(['golden'])
library;

// T-389: S-26 goldens, ar + en, light + True Black, plus hidden amounts and
// the empty state. PNGs come from the CI `app-regen` workflow, not from here.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/features/forecast/domain/forecast_view.dart';
import 'package:zaghlol/features/forecast/presentation/forecast_screen.dart';

import '../../../support/hide_amounts_support.dart';
import '../../budget/presentation/budget_test_support.dart';
import 'forecast_test_support.dart';

Future<void> _pump(
  WidgetTester tester, {
  required Locale locale,
  required bool dark,
  bool hidden = false,
  ForecastOutcome? outcome,
}) async {
  await initDateFormatting();
  await tester.binding.setSurfaceSize(const Size(390, 1500));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    harness(
      const RepaintBoundary(
        key: ValueKey('golden-root'),
        child: ForecastScreen(),
      ),
      locale: locale,
      dark: dark,
      hideAmounts: hidden ? HideAmountsHarness(hidden: true) : null,
      overrides: forecastOverrides(outcome),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final locale in const [Locale('ar', 'EG'), Locale('en')]) {
    for (final dark in [false, true]) {
      final name = '${locale.languageCode}_${dark ? 'dark' : 'light'}';
      testWidgets('forecast golden $name', (tester) async {
        await _pump(tester, locale: locale, dark: dark);
        await expectLater(
          find.byKey(const ValueKey('golden-root')),
          matchesGoldenFile('../../../goldens/forecast_$name.png'),
        );
      });
    }
    final name = '${locale.languageCode}_light';
    testWidgets('forecast hidden golden $name', (tester) async {
      await _pump(tester, locale: locale, dark: false, hidden: true);
      await expectLater(
        find.byKey(const ValueKey('golden-root')),
        matchesGoldenFile('../../../goldens/forecast_hidden_$name.png'),
      );
    });
    testWidgets('forecast empty golden $name', (tester) async {
      await _pump(
        tester,
        locale: locale,
        dark: false,
        outcome: const ForecastEmpty(ForecastEmptyReason.noStart),
      );
      await expectLater(
        find.byKey(const ValueKey('golden-root')),
        matchesGoldenFile('../../../goldens/forecast_empty_$name.png'),
      );
    });
  }
}
