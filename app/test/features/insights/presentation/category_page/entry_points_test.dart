// T-418: the entry points of S-29 (gate on) and the unchanged behaviour with
// the gate off.
//
// AC map: back returns with the same scroll from S-21 rows ('S-21 rows'),
// the Overview card ('Overview card') and the Categories tab
// ('Categories tab'); "Other" never opens a page ('slice bubble');
// gate off => today's behaviour (each group's 'gate off' test).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol/features/insights/domain/chart_period_selection.dart';
import 'package:zaghlol/features/insights/domain/chart_summary.dart';
import 'package:zaghlol/features/insights/presentation/category_page/category_page_screen.dart';
import 'package:zaghlol/features/insights/presentation/charts/chart_bodies.dart';
import 'package:zaghlol/features/insights/presentation/v2/categories_tab.dart';
import 'package:zaghlol/features/insights/presentation/v2/category_rows.dart';

import '../v2/categories_test_support.dart';
import 'category_page_test_support.dart';

const _ar = Locale('ar', 'EG');
const _en = Locale('en');

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Locale locale = _en,
  required List<Override> overrides,
  Size size = const Size(390, 520),
}) async {
  await initDateFormatting();
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(harness(child, locale: locale, overrides: overrides));
  await tester.pumpAndSettle();
}

double _offset(WidgetTester t) =>
    t.state<ScrollableState>(find.byType(Scrollable).first).position.pixels;

CategoryPageScreen _page(WidgetTester t) =>
    t.widget<CategoryPageScreen>(find.byType(CategoryPageScreen));

Future<void> _back(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('cat-page-back')));
  await tester.pumpAndSettle();
}

List<Override> _tabOverrides({bool gate = true}) => [
  ...catsOverrides(),
  ...pageSectionOverrides(gate: gate),
];

CategoryDonut _wide() => CategoryDonut(
  total: egpM(8000),
  slices: [
    for (var i = 0; i < 8; i++)
      CategorySlice(
        categoryId: 'c$i',
        amount: egpM(1000 - i * 50),
        shareBp: 1000,
        count: 3,
      ),
  ],
);

void main() {
  group('Categories tab', () {
    for (final locale in [_ar, _en]) {
      testWidgets(
        'row opens the page; tip strip and trend card are gone; back keeps '
        'the scroll (${locale.languageCode})',
        (tester) async {
          await _pump(
            tester,
            const CategoriesTab(),
            locale: locale,
            overrides: _tabOverrides(),
          );
          expect(find.byKey(const Key('cats-tip')), findsNothing);
          expect(find.byKey(const Key('cats-trend')), findsNothing);
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, -150),
          );
          await tester.pumpAndSettle();
          final before = _offset(tester);
          expect(before, greaterThan(0));
          final row = find.byKey(const Key('cat-amount-misc'));
          await tester.ensureVisible(row);
          final scrolled = _offset(tester);
          await tester.tap(row);
          await tester.pumpAndSettle();
          expect(_page(tester).pageKey.categoryId, 'misc');
          expect(_page(tester).pageKey.code, 'EGP');
          await _back(tester);
          expect(find.byType(CategoryPageScreen), findsNothing);
          expect(_offset(tester), scrolled);
        },
      );
    }

    testWidgets('gate off: selects the row, keeps the tip strip and trend', (
      tester,
    ) async {
      await _pump(
        tester,
        const CategoriesTab(),
        overrides: _tabOverrides(gate: false),
        size: const Size(390, 2400),
      );
      expect(find.byKey(const Key('cats-tip')), findsOneWidget);
      await tester.tap(find.byKey(const Key('cat-bar-bills')));
      await tester.pumpAndSettle();
      expect(find.byType(CategoryPageScreen), findsNothing);
      expect(find.byKey(const Key('cats-trend')), findsOneWidget);
    });
  });

  group('Overview card', () {
    testWidgets('row opens the page; back keeps the scroll', (tester) async {
      await _pump(
        tester,
        ListView(
          children: [
            const SizedBox(height: 300),
            WhereItWentCard(code: 'EGP', onSeeAll: () {}),
            const SizedBox(height: 600),
          ],
        ),
        overrides: [...v2Overrides(), ...pageSectionOverrides()],
      );
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -200));
      await tester.pumpAndSettle();
      final scrolled = _offset(tester);
      await tester.tap(find.byKey(const Key('cat-bar-food')));
      await tester.pumpAndSettle();
      expect(_page(tester).pageKey.categoryId, 'food');
      await _back(tester);
      expect(_offset(tester), scrolled);
    });

    testWidgets('gate off: the row still opens the drill list', (tester) async {
      await _pump(
        tester,
        ListView(
          children: [WhereItWentCard(code: 'EGP', onSeeAll: () {})],
        ),
        overrides: [...v2Overrides(), ...pageSectionOverrides(gate: false)],
      );
      await tester.tap(find.byKey(const Key('cat-bar-food')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(CategoryPageScreen), findsNothing);
    });
  });

  group('S-21 rows (DonutRows)', () {
    Widget rows() => Builder(
      builder: (context) => ListView(
        children: [
          const SizedBox(height: 250),
          DonutRows(
            donut: categoryData(),
            nameOf: (id) => id ?? '',
            categories: sampleCategories(),
          ),
          const SizedBox(height: 600),
        ],
      ),
    );

    testWidgets('row opens the page, in its currency and the charts period; '
        'back keeps the scroll', (tester) async {
      await _pump(
        tester,
        rows(),
        overrides: [...v2Overrides(), ...pageSectionOverrides()],
      );
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -200));
      await tester.pumpAndSettle();
      final scrolled = _offset(tester);
      await tester.tap(find.byKey(const Key('donut-page-row-bills')));
      await tester.pumpAndSettle();
      expect(_page(tester).pageKey.categoryId, 'bills');
      expect(_page(tester).pageKey.code, 'EGP');
      expect(_page(tester).pageKey.selection, ChartPeriodSelectionX.thisCycle);
      await _back(tester);
      expect(_offset(tester), scrolled);
    });

    testWidgets('rows are 48 dp targets with the page hint', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        rows(),
        overrides: [...v2Overrides(), ...pageSectionOverrides()],
        size: const Size(390, 1200),
      );
      final row = find.byKey(const Key('donut-page-row-food'));
      expect(tester.getSize(row).height, greaterThanOrEqualTo(48));
      final l = AppLocalizations.of(tester.element(row));
      expect(
        find.bySemanticsLabel(
          RegExp(
            RegExp.escape(
              l
                  .insightsChartDetailLegendRowPageA11y('food', '', '')
                  .split(':')
                  .first,
            ),
          ),
        ),
        findsWidgets,
      );
      handle.dispose();
    });

    testWidgets('gate off: rows are plain', (tester) async {
      await _pump(
        tester,
        rows(),
        overrides: [...v2Overrides(), ...pageSectionOverrides(gate: false)],
        size: const Size(390, 1200),
      );
      expect(find.byKey(const Key('donut-page-row-food')), findsNothing);
    });
  });

  group('slice bubble (S-20 card)', () {
    Widget body(void Function(DonutEntry) onOpen) => ListView(
      children: [
        DonutBody(
          donut: _wide(),
          nameOf: (id) => id ?? '',
          onOpenEntry: onOpen,
        ),
      ],
    );

    testWidgets('a slice offers "See details" and opens its page; Other has '
        'no action', (tester) async {
      var drilled = 0;
      await _pump(
        tester,
        body((_) => drilled++),
        overrides: [...v2Overrides(), ...pageSectionOverrides()],
        size: const Size(390, 900),
      );
      final l = AppLocalizations.of(tester.element(find.byType(DonutBody)));
      // Entries: five slices, then Other.
      await tester.tap(find.byKey(const Key('donut-row-5')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('donut-bubble')), findsOneWidget);
      expect(find.byKey(const Key('donut-open')), findsNothing);

      await tester.tap(find.byKey(const Key('donut-row-1')));
      await tester.pumpAndSettle();
      expect(find.text(l.insightsThinSeeDetails), findsOneWidget);
      await tester.tap(find.byKey(const Key('donut-open')));
      await tester.pumpAndSettle();
      expect(_page(tester).pageKey.categoryId, 'c1');
      expect(drilled, 0);
    });

    testWidgets('gate off: "See the N transactions" opens the drill', (
      tester,
    ) async {
      var drilled = 0;
      await _pump(
        tester,
        body((_) => drilled++),
        overrides: [...v2Overrides(), ...pageSectionOverrides(gate: false)],
        size: const Size(390, 900),
      );
      await tester.tap(find.byKey(const Key('donut-row-1')));
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(tester.element(find.byType(DonutBody)));
      expect(find.text(l.insightsThinSeeDetails), findsNothing);
      await tester.tap(find.byKey(const Key('donut-open')));
      await tester.pump();
      expect(drilled, 1);
    });
  });
}

/// The default selection, named for readability.
abstract final class ChartPeriodSelectionX {
  static const thisCycle = ChartPeriodSelection.thisCycle;
}
