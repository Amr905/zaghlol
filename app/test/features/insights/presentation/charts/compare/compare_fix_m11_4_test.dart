// M11-4 fix round (T-420): chips beside every non-loading compare state, no
// skeleton flash on option switch, groupWithin, the "compare" chip hidden
// while compare shows, and the control's semantics in ar.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/features/gold/application/gating.dart';
import 'package:zaghlol/features/insights/data/chart_providers.dart'
    show chartsPlusEnabledProvider;
import 'package:zaghlol/features/insights/application/chart_compare_providers.dart';
import 'package:zaghlol/features/insights/domain/chart_compare_periods.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol/features/insights/presentation/charts/compare/compare_columns.dart';
import 'package:zaghlol/features/insights/presentation/charts/compare/compare_section.dart';

import 'compare_test_support.dart';

/// The chips row's header text (the row widget itself is always mounted).
Finder _chips(WidgetTester t) => find.text(lOf(t).chatChartChipsLabel);
Finder _compareChip() => find.byKey(const Key('chart-ask-compare'));

/// compareOverrides' fakes with a custom compare-data provider.
List<Override> _overrides(
  FutureOr<CompareData?> Function(Ref, (ChartId, String, CompareBasis)) data,
) => [
  ...chartOverrides(categories: compareCats),
  chartsPlusEnabledProvider.overrideWithValue(true),
  chartsOpenToFreeProvider.overrideWithValue(true),
  chartCompareSettingProvider.overrideWith(
    () => FakeCompareSetting(CompareBasis.previous),
  ),
  compareOptionsProvider.overrideWith(
    (ref, key) async => const [
      CompareBasis.previous,
      CompareBasis.average,
      CompareBasis.lastYear,
    ],
  ),
  chartCompareProvider.overrideWith(data),
];

void main() {
  group('chips row', () {
    testWidgets('compare loaded: once', (tester) async {
      await pumpCompare(tester);
      expect(_chips(tester), findsOneWidget);
    });

    testWidgets('compare data error: once', (tester) async {
      await pumpCompare(
        tester,
        overrides: compareOverrides(dataError: StateError('x')),
      );
      expect(find.byKey(const Key('compare-retry')), findsOneWidget);
      expect(_chips(tester), findsOneWidget);
    });

    testWidgets('compare data null: once', (tester) async {
      await pumpCompare(
        tester,
        overrides: compareOverrides(data: <CompareBasis, CompareData>{}),
      );
      expect(_chips(tester), findsOneWidget);
    });

    testWidgets('options error: once', (tester) async {
      await pumpCompare(
        tester,
        overrides: compareOverrides(optionsError: StateError('x')),
      );
      expect(find.byKey(const Key('compare-retry')), findsOneWidget);
      expect(_chips(tester), findsOneWidget);
    });

    testWidgets('compare loading: none', (tester) async {
      await tester.runAsync(() async {});
      await pumpCompareNoSettle(
        tester,
        overrides: _overrides((ref, key) => Completer<CompareData?>().future),
      );
      expect(_chips(tester), findsNothing);
    });

    testWidgets('compare chip hidden while compare shows', (tester) async {
      await pumpCompare(tester);
      expect(find.byType(CompareColumns), findsOneWidget);
      expect(_chips(tester), findsOneWidget);
      expect(_compareChip(), findsNothing);
      expect(find.byKey(const Key('chart-ask-topMerchants')), findsOneWidget);
    });

    testWidgets('gate off: no chips row', (tester) async {
      await pumpCompare(tester, overrides: compareOverrides(plus: false));
      expect(_compareChip(), findsNothing); // gate off: no row at all
      expect(_chips(tester), findsNothing);
    });

    testWidgets('compare chip back when compare errored', (tester) async {
      await pumpCompare(
        tester,
        overrides: compareOverrides(optionsError: StateError('x')),
      );
      expect(_compareChip(), findsOneWidget);
    });
  });

  testWidgets('switching the option keeps the old data, no skeleton', (
    tester,
  ) async {
    final gate = Completer<CompareData?>();
    await pumpCompare(
      tester,
      overrides: _overrides((ref, key) async {
        if (key.$3 == CompareBasis.average) return gate.future;
        return compareData(basis: key.$3);
      }),
    );
    final l = lOf(tester);
    await tester.tap(find.text('Average of 3 months'));
    // Every frame until the new data lands: never the skeleton.
    for (var i = 0; i < 4; i++) {
      await tester.pump();
      expect(find.bySemanticsLabel(l.insightsChartsLoadingA11y), findsNothing);
      expect(find.byType(CompareColumns), findsOneWidget);
    }
    expect(find.text('October'), findsWidgets); // old data, its own name
    gate.complete(compareData(basis: CompareBasis.average));
    await tester.pumpAndSettle();
    expect(find.byType(CompareColumns), findsOneWidget);
  });

  testWidgets('control in ar: each segment taps through semantics', (
    tester,
  ) async {
    final h = tester.ensureSemantics();
    await pumpCompare(tester, locale: arLocale);
    for (final label in [
      'الشهر اللي فات',
      'متوسط ٣ شهور',
      'نفس الشهر من سنة',
    ]) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(label)),
        matchesSemantics(
          label: label,
          isButton: true,
          hasSelectedState: true,
          isSelected: label == 'الشهر اللي فات',
          hasTapAction: true,
        ),
      );
    }
    tester.semantics.tap(find.semantics.byLabel('متوسط ٣ شهور'));
    await tester.pumpAndSettle();
    expect(FakeCompareSetting.writes, [CompareBasis.average]);
    h.dispose();
  });

  group('groupWithin', () {
    final now = {for (var i = 0; i < 9; i++) 'k$i': p(100 + i * 10)};
    final then = {for (var i = 0; i < 9; i++) 'k$i': p(90 + i * 7)};
    int sum(Iterable<int> v) => v.fold(0, (a, b) => a + b);

    test('regroups with maxGroups - 1 when Other makes it 7', () {
      final d = compareData(now: now, then: then);
      final direct = d.grouped(maxGroups: 6);
      expect(direct.groups.length, 7); // 6 named + Other
      final g = groupWithin(d, 6);
      expect(g.groups.length, 6);
      expect(g.groups.last.id, isNull); // Other
      expect(g.groups.where((x) => x.id != null).length, 5);
    });

    test('both sides still sum to the period totals', () {
      final d = compareData(now: now, then: then);
      for (final n in [6, 5]) {
        final g = groupWithin(d, n);
        expect(g.groups.length, lessThanOrEqualTo(n));
        expect(sum(g.groups.map((x) => x.now)), sum(now.values));
        expect(sum(g.groups.map((x) => x.then)), sum(then.values));
        expect(g.totalNow, sum(now.values));
        expect(g.totalThen, sum(then.values));
      }
    });

    test('maxNamed caps the named items; 320 dp cap of 5', () {
      final d = compareData(now: now, then: then, maxNamed: 3);
      final g = groupWithin(d, 6);
      expect(g.groups.where((x) => x.id != null).length, lessThanOrEqualTo(3));
      expect(sum(g.groups.map((x) => x.now)), sum(now.values));
      expect(compareMaxGroups(250), 5);
      final five = groupWithin(compareData(now: now, then: then), 5);
      expect(five.groups.length, 5);
      expect(five.groups.where((x) => x.id != null).length, 4);
    });

    test('fits without Other: unchanged', () {
      final d = compareData();
      final g = groupWithin(d, 6);
      expect(g.groups.length, lessThanOrEqualTo(6));
    });
  });
}
