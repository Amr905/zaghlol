// T-416: the better not-enough state (C-45), behind the charts-plus gate.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations.dart';
import 'package:zaghlol/features/insights/data/chart_providers.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol/features/insights/presentation/charts/chart_preview_shapes.dart';
import 'package:zaghlol/features/insights/presentation/charts/chart_thin.dart';

import 'charts_test_support.dart';

const _ar = Locale('ar', 'EG');

Future<void> _pump(
  WidgetTester tester,
  ChartNotEnoughData<Object?> r, {
  ChartId chart = ChartId.dayHourPattern,
  Locale locale = const Locale('en'),
  bool plus = true,
  double scale = 1.0,
  bool dark = false,
  bool disableAnimations = false,
}) async {
  await tester.binding.setSurfaceSize(const Size(390, 800));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final List<Override> overrides = [
    ...chartOverrides(),
    chartsPlusEnabledProvider.overrideWithValue(plus),
  ];
  await tester.pumpWidget(
    harness(
      MediaQuery(
        data: MediaQueryData(
          disableAnimations: disableAnimations,
          textScaler: TextScaler.linear(scale),
        ),
        child: Scaffold(
          body: SingleChildScrollView(
            child: ChartNotEnough(chart: chart, result: r, fallback: 'x'),
          ),
        ),
      ),
      locale: locale,
      dark: dark,
      overrides: overrides,
    ),
  );
  await tester.pump();
}

ChartNotEnoughData<Object?> _txns(int have) => ChartNotEnoughData<Object?>(
  NotEnoughReason.tooFewTransactions,
  have: have,
  need: 10,
);

void main() {
  testWidgets('shape map has the 12 charts, all drawn', (tester) async {
    expect(chartPreviewShapeOf.length, 12);
    expect(chartPreviewShapeOf.containsKey(ChartId.budgetProgress), isFalse);
  });

  testWidgets('6 of 10 transactions: preview, line, bar (en)', (tester) async {
    await _pump(tester, _txns(6));
    expect(find.byType(ChartPreviewShapeView), findsOneWidget);
    expect(find.text('6 of 10 transactions'), findsOneWidget);
    expect(find.text('4 transactions to go'), findsOneWidget);
    expect(find.byKey(const Key('thin-progress-bar')), findsOneWidget);
  });

  testWidgets('Arabic digits and RTL (ar)', (tester) async {
    await _pump(tester, _txns(6), locale: _ar);
    expect(find.text('٦ من ١٠ حركات'), findsOneWidget);
    expect(find.text('فاضل ٤ حركات'), findsOneWidget);
    // The bar fills from the start edge: the right one in RTL.
    final bar = tester.getRect(find.byKey(const Key('thin-progress')));
    final fill = tester.getRect(find.byType(FractionallySizedBox));
    expect(fill.right, closeTo(bar.right, 1));
  });

  testWidgets('one snapshot: 1 of 2 months, 1 month to go', (tester) async {
    await _pump(
      tester,
      const ChartNotEnoughData<Object?>(
        NotEnoughReason.tooFewSnapshots,
        have: 1,
        need: 2,
      ),
      chart: ChartId.netWorth,
      locale: _ar,
    );
    expect(find.text('١ من شهرين'), findsOneWidget);
    expect(find.text('فاضل شهر'), findsOneWidget);
  });

  testWidgets('noData and noIncome: shape, no bar', (tester) async {
    for (final reason in [NotEnoughReason.noData, NotEnoughReason.noIncome]) {
      await _pump(
        tester,
        ChartNotEnoughData<Object?>(reason, have: 0, need: 1),
        chart: ChartId.fiftyThirtyTwenty,
      );
      expect(find.byType(ChartPreviewShapeView), findsOneWidget);
      expect(find.byKey(const Key('thin-progress')), findsNothing);
    }
  });

  testWidgets('semantics: one progress node, preview excluded', (tester) async {
    final h = tester.ensureSemantics();
    await _pump(tester, _txns(6));
    final l = AppLocalizations.of(tester.element(find.byType(ChartNotEnough)));
    expect(
      find.bySemanticsLabel(
        l.insightsThinProgressA11y(
          '6 of 10 transactions',
          '4 transactions to go',
        ),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(ChartPreviewShapeView),
        matching: find.byType(Semantics),
      ),
      findsNothing,
    );
    h.dispose();
  });

  testWidgets('the preview never animates; bar static with reduce motion', (
    tester,
  ) async {
    await _pump(tester, _txns(6), disableAnimations: true);
    // Nothing scheduled: the bar is already full-width at its value.
    expect(tester.binding.hasScheduledFrame, isFalse);
    final fill = tester.getSize(find.byType(FractionallySizedBox));
    final track = tester.getSize(find.byKey(const Key('thin-progress')));
    expect(fill.width, closeTo(track.width * .6, 1));
  });

  testWidgets('with motion on the bar grows once in 200 ms', (tester) async {
    await _pump(tester, _txns(6));
    await tester.pump(const Duration(milliseconds: 250));
    final fill = tester.getSize(find.byType(FractionallySizedBox));
    final track = tester.getSize(find.byKey(const Key('thin-progress')));
    expect(fill.width, closeTo(track.width * .6, 1));
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('gate off: no shape, no bar', (tester) async {
    await _pump(tester, _txns(6), plus: false);
    expect(find.byType(ChartPreviewShapeView), findsNothing);
    expect(find.byKey(const Key('thin-progress')), findsNothing);
  });

  testWidgets('130% text, True Black: no overflow', (tester) async {
    for (final locale in [const Locale('en'), _ar]) {
      await _pump(tester, _txns(6), scale: 1.3, dark: true, locale: locale);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('inflation: the line says places, not months (ungated)', (
    tester,
  ) async {
    await _pump(
      tester,
      const ChartNotEnoughData<Object?>(
        NotEnoughReason.tooFewMerchants,
        have: 0,
        need: 3,
      ),
      chart: ChartId.personalInflation,
      plus: false,
    );
    expect(
      find.text('I need prices from 3 more places for this chart to show.'),
      findsOneWidget,
    );
    expect(find.textContaining('month'), findsNothing);
  });

  testWidgets('the shape is excluded from semantics and paints statically', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        Column(
          children: [
            for (final s in ChartPreviewShape.values)
              ChartPreviewShapeView(shape: s),
          ],
        ),
        locale: _ar,
        overrides: chartOverrides(),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
