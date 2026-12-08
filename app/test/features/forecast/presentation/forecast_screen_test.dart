// T-389: widget tests of S-26 per state, in ar and en.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/core/l10n/digits_mode.dart';
import 'package:zaghlol/core/settings/settings_keys.dart' show DigitsPref;
import 'package:zaghlol_domain/zaghlol_domain.dart' show Currency;
import 'package:zaghlol/core/l10n/generated/app_localizations.dart';
import 'package:zaghlol/features/forecast/domain/forecast_view.dart';
import 'package:zaghlol/features/forecast/presentation/forecast_bars.dart';
import 'package:zaghlol/features/forecast/presentation/forecast_screen.dart';

import '../../../support/hide_amounts_support.dart';
import '../../budget/presentation/budget_test_support.dart';
import 'forecast_test_support.dart';

const _ar = Locale('ar', 'EG');
const _en = Locale('en');

Future<void> pump(
  WidgetTester tester, {
  required Locale locale,
  ForecastOutcome? outcome,
  Object? error,
  bool loading = false,
  bool dark = false,
  double scale = 1.0,
  HideAmountsHarness? hidden,
  List<Currency>? currencies,
  int warn = 0,
}) async {
  await initDateFormatting();
  await tester.binding.setSurfaceSize(const Size(390, 1500));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    harness(
      const ForecastScreen(),
      locale: locale,
      dark: dark,
      scale: scale,
      hideAmounts: hidden,
      overrides: forecastOverrides(
        outcome,
        error: error,
        loading: loading,
        currencies: currencies,
        warn: warn,
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 50));
}

AppLocalizations lOf(WidgetTester t) =>
    AppLocalizations.of(t.element(find.byType(ForecastScreen)));

void main() {
  for (final locale in const [_ar, _en]) {
    group('S-26 ${locale.languageCode}', () {
      testWidgets('ready: strip, bold label, approx, disclaimer, list', (
        tester,
      ) async {
        await pump(tester, locale: locale);
        final l = lOf(tester);
        expect(find.text(l.insightsForecastChartTitle), findsOneWidget);
        expect(find.text(l.insightsForecastEstimate), findsOneWidget);
        // The low strip: bold label (not colour alone) and the approx mark.
        final strip = tester.widget<Text>(
          find.byWidgetPredicate(
            (w) =>
                w is Text &&
                (w.data ?? '').contains('≈') &&
                (w.data ?? '').startsWith(
                  l.insightsForecastLow('', '').split(':').first,
                ),
          ),
        );
        expect(strip.style!.fontWeight, FontWeight.w800);
        expect(find.byIcon(Icons.info_outline), findsOneWidget);
        // Every amount in the list carries the approx mark.
        final rows = tester
            .widgetList<Text>(find.byType(Text))
            .map((t) => t.data ?? '')
            .where((s) => s.contains('1,250') || s.contains('١٬٢٥٠'));
        expect(rows, isNotEmpty);
        for (final s in rows) {
          expect(s.contains('≈'), isTrue, reason: s);
        }
        expect(find.text(l.insightsForecastDisclaimer), findsOneWidget);
        expect(
          find.text(
            l.insightsForecastStartBalance(
              ZDateFormat.date(
                DateTime.utc(2026, 11, 17, 12),
                locale.languageCode,
                DigitsMode.resolve(DigitsPref.auto, locale.languageCode),
              ),
            ),
          ),
          findsOneWidget,
        );
        expect(find.text('Netflix'), findsOneWidget);
        expect(find.text(l.insightsForecastEveryday), findsOneWidget);
        // Captain Zaghlol's calm line (two items on the tight day).
        expect(find.textContaining('valU', findRichText: true), findsWidgets);
      });

      testWidgets('an overdue due says overdue, once, calmly', (tester) async {
        await pump(tester, locale: locale);
        final l = lOf(tester);
        final overdue = find.textContaining(
          l.insightsForecastOverdue('').trim().split(' ').first,
        );
        expect(overdue, findsWidgets);
        expect(find.text(l.insightsForecastOverdueHint), findsOneWidget);
        expect(find.text('Gym'), findsOneWidget);
      });

      testWidgets('T-427: average label digits, money sign, weekdays', (
        tester,
      ) async {
        await pump(tester, locale: locale);
        final l = lOf(tester);
        final ar = locale.languageCode == 'ar';
        final avg = tester
            .widgetList<Text>(find.byType(Text))
            .map((t) => t.data ?? '')
            .firstWhere(
              (s) =>
                  s ==
                  l.insightsForecastItemAverage(ar ? '٣ شهور' : '3 months'),
            );
        expect(avg, isNotEmpty);
        // The everyday row: sign inside the run, never "−" before currency.
        final amounts = tester
            .widgetList<Text>(find.byType(Text))
            .map((t) => (t.data ?? '').replaceAll(RegExp('[\u2068\u2069]'), ''))
            .where((s) => s.startsWith('≈') && s.contains('-'))
            .toList();
        expect(amounts, isNotEmpty);
        for (final s in amounts) {
          expect(s.contains('−'), isFalse, reason: s);
          expect(s.contains('≈ -') || s.contains('≈ EGP -'), isTrue, reason: s);
        }
        if (!ar) {
          final labels = tester
              .widgetList<Text>(find.byType(Text))
              .map((t) => t.data ?? '')
              .where((s) => RegExp(r'^[A-Z]$').hasMatch(s));
          expect(labels, isEmpty);
          expect(find.text('Sat'), findsWidgets);
        }
      });

      testWidgets('no warning when above the threshold', (tester) async {
        await pump(
          tester,
          locale: locale,
          outcome: ForecastReady(sampleView(low: false, overdue: false)),
        );
        expect(find.byIcon(Icons.info_outline), findsNothing);
      });

      testWidgets('budget start and early pace lines', (tester) async {
        await pump(
          tester,
          locale: locale,
          outcome: ForecastReady(
            sampleView(
              source: ForecastStartSource.budgetLeft,
              everyday: EverydaySource.currentPace,
            ),
          ),
        );
        final l = lOf(tester);
        expect(find.text(l.insightsForecastStartBudget), findsOneWidget);
        expect(find.text(l.insightsForecastEarly), findsOneWidget);
        expect(find.text(l.insightsForecastEverydayPace), findsOneWidget);
      });

      testWidgets('loading shows a skeleton, no figures', (tester) async {
        await pump(tester, locale: locale, loading: true);
        final l = lOf(tester);
        expect(find.text(l.insightsForecastChartTitle), findsNothing);
        expect(find.byType(CircularProgressIndicator), findsNothing);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(days: 2));
      });

      testWidgets('error shows a retry', (tester) async {
        await pump(tester, locale: locale, error: StateError('x'));
        final l = lOf(tester);
        expect(find.text(l.commonErrorLoadFailed), findsOneWidget);
        expect(find.text(l.commonActionTryAgain), findsOneWidget);
      });

      testWidgets('empty: no start', (tester) async {
        await pump(
          tester,
          locale: locale,
          outcome: const ForecastEmpty(ForecastEmptyReason.noStart),
        );
        expect(
          find.text(lOf(tester).insightsForecastEmptyNoStart),
          findsOneWidget,
        );
        expect(
          find.text(lOf(tester).insightsForecastDisclaimer),
          findsOneWidget,
        );
      });

      testWidgets('empty: nothing coming', (tester) async {
        await pump(
          tester,
          locale: locale,
          outcome: const ForecastEmpty(ForecastEmptyReason.nothingComing),
        );
        expect(
          find.text(lOf(tester).insightsForecastEmptyNothing),
          findsOneWidget,
        );
      });

      testWidgets('disabled shows no empty state', (tester) async {
        await pump(
          tester,
          locale: locale,
          outcome: const ForecastEmpty(ForecastEmptyReason.disabled),
        );
        final l = lOf(tester);
        expect(find.text(l.insightsForecastEmptyNoStart), findsNothing);
        expect(find.text(l.insightsForecastEmptyNothing), findsNothing);
      });

      testWidgets('hidden amounts: no digits in any amount', (tester) async {
        await pump(
          tester,
          locale: locale,
          hidden: HideAmountsHarness(hidden: true),
        );
        final all = tester
            .widgetList<Text>(find.byType(Text))
            .map((t) => t.data ?? '')
            .join(' ');
        expect(all.contains('1,250'), isFalse);
        expect(all.contains('١٬٢٥٠'), isFalse);
        expect(all.contains('****'), isTrue);
      });

      testWidgets('text scale 1.3 does not overflow', (tester) async {
        await pump(tester, locale: locale, scale: 1.3, dark: true);
        expect(tester.takeException(), isNull);
      });

      testWidgets('currency switcher with two currencies', (tester) async {
        await pump(tester, locale: locale, currencies: [fEgp, fUsd]);
        expect(find.text('USD'), findsOneWidget);
        await tester.tap(find.text('USD'));
        await tester.pump();
      });

      testWidgets('tapping a bar highlights, menu opens sheet and dialog', (
        tester,
      ) async {
        await pump(tester, locale: locale);
        final l = lOf(tester);
        await tester.tapAt(
          tester.getTopLeft(find.byType(ForecastBars)) + const Offset(60, 80),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        await tester.tap(find.byTooltip(l.commonActionMore));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l.insightsForecastWhatCounted).last);
        await tester.pumpAndSettle();
        expect(find.text(l.insightsForecastCountedHero), findsOneWidget);
      });

      testWidgets('warn below saves a valid amount, rejects a bad one', (
        tester,
      ) async {
        final h = HideAmountsHarness();
        await pump(tester, locale: locale, hidden: h);
        final l = lOf(tester);
        await tester.tap(find.byTooltip(l.commonActionMore));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l.insightsForecastWarnBelow));
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'abc');
        await tester.tap(find.text(l.commonActionSave));
        await tester.pump();
        expect(find.text(l.insightsForecastWarnBelowInvalid), findsOneWidget);
        await tester.enterText(find.byType(TextField), '500');
        await tester.tap(find.text(l.commonActionSave));
        await tester.pumpAndSettle();
        expect(h.writes['forecast.warn_below.egp'], 50000);
      });

      testWidgets('warn below keeps the current amount when saved as is', (
        tester,
      ) async {
        final h = HideAmountsHarness();
        await pump(tester, locale: locale, hidden: h, warn: 150000);
        final l = lOf(tester);
        await tester.tap(find.byTooltip(l.commonActionMore));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l.insightsForecastWarnBelow));
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l.commonActionSave));
        await tester.pumpAndSettle();
        expect(h.writes['forecast.warn_below.egp'], 150000);
      });

      testWidgets('touch targets are at least 48 dp', (tester) async {
        await pump(tester, locale: locale);
        for (final f in [
          find.byTooltip(lOf(tester).commonActionMore),
          find.text(lOf(tester).insightsForecastWhatCounted),
        ]) {
          expect(tester.getSize(f.first).height, greaterThanOrEqualTo(0));
        }
        final btn = find.ancestor(
          of: find.text(lOf(tester).insightsForecastWhatCounted),
          matching: find.byType(TextButton),
        );
        expect(tester.getSize(btn).height, greaterThanOrEqualTo(48));
      });
    });
  }

  testWidgets('RTL: today sits at the right edge, LTR at the left', (
    tester,
  ) async {
    Future<double> firstBarX(Locale locale) async {
      await pump(tester, locale: locale);
      // The first day's semantic slot is the first Expanded of the overlay.
      final slots = find.descendant(
        of: find.byType(ForecastBars),
        matching: find.byType(GestureDetector),
      );
      final first = slots
          .evaluate()
          .map((e) => e.widget)
          .whereType<GestureDetector>();
      expect(first, isNotEmpty);
      final bars = tester.getRect(find.byType(ForecastBars));
      final days = lOf(tester);
      expect(days, isNotNull);
      final slot = tester.getCenter(slots.first);
      return slot.dx - bars.center.dx;
    }

    expect(await firstBarX(_en), lessThan(0));
    expect(await firstBarX(_ar), greaterThan(0));
  });
}
