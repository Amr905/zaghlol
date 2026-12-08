// T-418: S-29 widget tests, one per state, in ar and en.
//
// AC map (docs/04-tasks/tasks/T-418.md):
//  1 Dining November tiles + subtitle, currency on every amount:
//    'tiles and subtitle' (ar, en)
//  2 over budget / no budget link / non-cycle count / count 0:
//    'over budget', 'no budget', 'non-cycle period', 'count 0 / empty'
//  3 place rows: 'places: only named places open', 'cash note'
//  4 all-transactions button: 'all transactions button opens the list'
//  5 back returns with the same scroll: entry_points_test.dart
//  6 hide amounts: 'hide amounts'
//  7 130 % text at 360 dp: 'text scale 130 % at 360 dp'
//  8 goldens: category_page_golden_test.dart
//  + budget line, tip, one mascot, other currency, per-section states.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations.dart';
import 'package:zaghlol/core/l10n/money_format.dart' show kAmountMask;
import 'package:zaghlol/core/ui/z_button.dart';
import 'package:zaghlol/features/budget/presentation/edit_budgets_screen.dart';
import 'package:zaghlol/features/insights/domain/category_page_models.dart';
import 'package:zaghlol/features/insights/domain/chart_period_selection.dart';
import 'package:zaghlol/features/insights/presentation/category_page/category_page_screen.dart';
import 'package:zaghlol/features/insights/presentation/charts/chart_card.dart';
import 'package:zaghlol/features/mascot/presentation/zaghlol_avatar.dart';
import 'package:zaghlol/features/transactions/presentation/list/transactions_list_screen.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../../support/hide_amounts_support.dart';
import 'category_page_test_support.dart';

const _en = Locale('en');
const _ar = Locale('ar', 'EG');

Future<void> _pump(
  WidgetTester tester, {
  Locale locale = _ar,
  List<Override>? overrides,
  HideAmountsHarness? hidden,
  double scale = 1.0,
  bool dark = false,
  Size size = const Size(390, 2600),
  String code = 'EGP',
  String? categoryId = 'dining',
  ChartPeriodSelection selection = ChartPeriodSelection.thisCycle,
}) async {
  await initDateFormatting();
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    harness(
      CategoryPageScreen(pageKey: CategoryPageKey(code, categoryId, selection)),
      locale: locale,
      scale: scale,
      dark: dark,
      hideAmounts: hidden,
      overrides: overrides ?? pageOverrides(selection: selection),
    ),
  );
  await tester.pumpAndSettle();
}

final _bidi = RegExp(
  '[${String.fromCharCode(0x2068)}${String.fromCharCode(0x2069)}]',
);
String _text(WidgetTester t, String key) =>
    t.widget<Text>(find.byKey(Key(key))).data!.replaceAll(_bidi, '');

AppLocalizations _l(WidgetTester t) =>
    AppLocalizations.of(t.element(find.byType(CategoryPageScreen)));

void main() {
  group('ready', () {
    testWidgets('tiles and subtitle, ar', (tester) async {
      await _pump(tester);
      expect(_text(tester, 'cat-page-title'), 'الأكل');
      expect(_text(tester, 'cat-page-subtitle'), 'نوفمبر ٢٠٢٦ · ٣١٪ من صرفك');
      expect(_text(tester, 'cat-page-value-spent'), '٢٬٠٧٠ ج.م');
      expect(_text(tester, 'cat-page-value-left'), '٤٣٠ ج.م');
      expect(_text(tester, 'cat-page-value-avg'), '٨٦٫٢٥ ج.م');
      final l = _l(tester);
      expect(find.text(l.insightsSummarySpent), findsOneWidget);
      expect(find.text(l.insightsV2StatLeft), findsOneWidget);
      expect(find.text(l.insightsCatPageAvg), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('tiles and subtitle, en', (tester) async {
      await _pump(tester, locale: _en);
      expect(_text(tester, 'cat-page-title'), 'Dining');
      expect(_text(tester, 'cat-page-subtitle'), contains('November 2026'));
      expect(_text(tester, 'cat-page-subtitle'), contains('31%'));
      expect(_text(tester, 'cat-page-value-spent'), contains('2,070'));
      expect(_text(tester, 'cat-page-value-spent'), contains('EGP'));
      expect(_text(tester, 'cat-page-value-left'), contains('430'));
      expect(_text(tester, 'cat-page-value-avg'), contains('86.25'));
    });

    testWidgets('light and True Black both build', (tester) async {
      await _pump(tester, dark: true);
      expect(find.byKey(const Key('cat-page-bars')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('budget line: dashed note, and the spoken budget', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester);
      final l = _l(tester);
      expect(find.byKey(const Key('cat-page-budget-note')), findsOneWidget);
      final label = tester
          .getSemantics(find.byKey(const Key('cat-page-bars')))
          .label;
      expect(
        label.replaceAll(_bidi, ''),
        contains(l.insightsCatPageTrendBudgetA11y('٢٬٥٠٠ ج.م')),
      );
      expect(find.byKey(const Key('cat-page-open-note')), findsOneWidget);
      handle.dispose();
    });

    testWidgets('no budget line: no note', (tester) async {
      await _pump(
        tester,
        overrides: pageOverrides(
          periods: CategoryPagePeriods(bars: bars(), budgetLine: null),
        ),
      );
      expect(find.byKey(const Key('cat-page-budget-note')), findsNothing);
    });

    testWidgets('fewer than six periods keep six slots', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        overrides: pageOverrides(
          periods: CategoryPagePeriods(
            bars: bars(firstWithData: 4),
            budgetLine: Money(egp, 250000),
          ),
        ),
      );
      final l = _l(tester);
      final label = tester
          .getSemantics(find.byKey(const Key('cat-page-bars')))
          .label;
      expect(
        RegExp(
          RegExp.escape(l.insightsV2TrendsInOutEmptyA11y('PLACEHOLDER'))
              .replaceAll('PLACEHOLDER', '.+?'),
        ).allMatches(label),
        hasLength(4),
      );
      handle.dispose();
    });

    testWidgets('tip with one mascot; no tip, no card', (tester) async {
      await _pump(tester);
      expect(find.byType(ZaghlolAvatar), findsOneWidget);
      expect(find.byKey(const Key('zaghlol-note-text')), findsOneWidget);
      expect(_text(tester, 'zaghlol-note-text'), contains('Talabat'));
      expect(_text(tester, 'zaghlol-note-text'), contains('٣٧٪'));
      expect(_text(tester, 'zaghlol-note-text'), contains('٣٨٠'));
    });

    testWidgets('no tip: no card and no mascot', (tester) async {
      await _pump(tester, overrides: pageOverrides(noTip: true));
      expect(find.byKey(const Key('zaghlol-note-text')), findsNothing);
      expect(find.byType(ZaghlolAvatar), findsNothing);
    });

    testWidgets('uncategorised: its own title and tip', (tester) async {
      await _pump(
        tester,
        categoryId: null,
        overrides: pageOverrides(
          tip: const CategoryTip(kind: CategoryTipKind.uncategorised),
        ),
      );
      final l = _l(tester);
      expect(
        _text(tester, 'cat-page-title'),
        l.transactionsListFilterUncategorized,
      );
      expect(
        _text(tester, 'zaghlol-note-text'),
        l.insightsCatPageTipUncategorised,
      );
    });
  });

  group('tiles by case', () {
    testWidgets('over budget: its own label and dangerText', (tester) async {
      await _pump(tester, overrides: pageOverrides(fig: figures(left: -12000)));
      final l = _l(tester);
      expect(find.text(l.insightsCatPageOver), findsOneWidget);
      expect(find.text(l.insightsV2StatLeft), findsNothing);
      final style = tester
          .widget<Text>(find.byKey(const Key('cat-page-value-left')))
          .style!;
      expect(style.color, const Color(0xFF9E3F27));
      expect(_text(tester, 'cat-page-value-left'), '١٢٠ ج.م');
    });

    testWidgets('no budget: label and a 48 dp link to the budgets', (
      tester,
    ) async {
      await _pump(tester, overrides: pageOverrides(fig: figures(left: null)));
      final l = _l(tester);
      expect(find.text(l.budgetOverviewNotBudgeted), findsOneWidget);
      final link = find.byKey(const Key('cat-page-set-budget'));
      expect(tester.getSize(link).height, greaterThanOrEqualTo(48));
      await tester.tap(link);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(EditBudgetsScreen), findsOneWidget);
    });

    testWidgets('T-430: Set budget opens S-23 with the category focused', (
      tester,
    ) async {
      await _pump(tester, overrides: pageOverrides(fig: figures(left: null)));
      await tester.tap(find.byKey(const Key('cat-page-set-budget')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      final screen = tester.widget<EditBudgetsScreen>(
        find.byType(EditBudgetsScreen),
      );
      expect(screen.initialCategoryId, 'dining');
    });

    testWidgets('T-430: a budget only in another currency: count tile', (
      tester,
    ) async {
      await _pump(
        tester,
        overrides: pageOverrides(
          fig: figures(left: null, budgetElsewhere: true),
        ),
      );
      final l = _l(tester);
      expect(find.text(l.insightsCatPageCount), findsOneWidget);
      expect(find.byKey(const Key('cat-page-set-budget')), findsNothing);
      expect(find.text(l.budgetOverviewNotBudgeted), findsNothing);
    });

    testWidgets('non-cycle period: the count tile, no budget line', (
      tester,
    ) async {
      const sel = ChartPeriodSelection(ChartPreset.last3Months);
      await _pump(
        tester,
        selection: sel,
        overrides: pageOverrides(
          selection: sel,
          fig: figures(left: null),
          periods: CategoryPagePeriods(bars: bars(), budgetLine: null),
        ),
      );
      final l = _l(tester);
      expect(find.text(l.insightsCatPageCount), findsOneWidget);
      expect(_text(tester, 'cat-page-value-count'), '٢٤');
      expect(find.byKey(const Key('cat-page-set-budget')), findsNothing);
      expect(find.byKey(const Key('cat-page-budget-note')), findsNothing);
    });

    testWidgets('count 0 / empty: tile 3, tip and button are gone', (
      tester,
    ) async {
      await _pump(
        tester,
        overrides: pageOverrides(
          fig: figures(exists: false, amount: 0, count: 0, left: 250000),
          placesData: const CategoryPagePlaces(
            top: [],
            noPlace: null,
            noPlaceCount: 0,
            other: null,
            cashNote: false,
          ),
          noTip: true,
          count: 0,
        ),
      );
      final l = _l(tester);
      expect(find.byKey(const Key('cat-page-tile-avg')), findsNothing);
      expect(find.byKey(const Key('cat-page-empty')), findsOneWidget);
      expect(
        _text(tester, 'cat-page-empty'),
        l.insightsCatPageEmpty('الأكل', 'نوفمبر'),
      );
      expect(find.byKey(const Key('cat-page-all-txns')), findsNothing);
      expect(find.byType(ZaghlolAvatar), findsNothing);
    });
  });

  group('places', () {
    testWidgets('only named places open; no-place and Other do not', (
      tester,
    ) async {
      await _pump(tester);
      for (final k in ['talabat', 'mcd']) {
        final row = find.byKey(Key('cat-page-place-$k'));
        expect(tester.widget(row), isA<InkWell>());
        expect(tester.getSize(row).height, greaterThanOrEqualTo(48));
      }
      for (final k in ['_none', '_other']) {
        final row = find.byKey(Key('cat-page-place-$k'));
        expect(row, findsOneWidget);
        expect(
          find.descendant(of: row, matching: find.byType(InkWell)),
          findsNothing,
        );
      }
      await tester.ensureVisible(
        find.byKey(const Key('cat-page-place-talabat')),
      );
      await tester.tap(find.byKey(const Key('cat-page-place-talabat')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(TransactionsListScreen), findsOneWidget);
    });

    testWidgets('cash category shows the note, no rows', (tester) async {
      await _pump(
        tester,
        categoryId: 'sys:cash',
        overrides: pageOverrides(placesData: places(cash: true), noTip: true),
      );
      expect(find.byKey(const Key('cat-page-cash-note')), findsOneWidget);
      expect(find.byKey(const Key('cat-page-place-talabat')), findsNothing);
    });
  });

  group('all transactions', () {
    testWidgets('the button names the count and opens the list', (
      tester,
    ) async {
      await _pump(tester);
      final button = find.byKey(const Key('cat-page-all-txns'));
      await tester.ensureVisible(button);
      expect(
        find.descendant(of: button, matching: find.textContaining('٢٤')),
        findsOneWidget,
      );
      expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
      expect(tester.widget<ZButton>(button).variant, ZButtonVariant.secondary);
      await tester.tap(button);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(TransactionsListScreen), findsOneWidget);
    });
  });

  group('other currencies', () {
    testWidgets('a row replaces the page; back returns to the source', (
      tester,
    ) async {
      await initDateFormatting();
      await tester.binding.setSurfaceSize(const Size(390, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        harness(
          Builder(
            builder: (context) => TextButton(
              key: const Key('source'),
              onPressed: () => openCategoryPage(
                context,
                categoryId: 'dining',
                code: 'EGP',
                selection: ChartPeriodSelection.thisCycle,
              ),
              child: const Text('source'),
            ),
          ),
          locale: _ar,
          overrides: pageOverrides(fig: figures(others: [usd(4000)])),
        ),
      );
      await tester.tap(find.byKey(const Key('source')));
      await tester.pumpAndSettle();
      final other = find.byKey(const Key('cat-page-other-USD'));
      expect(tester.getSize(other).height, greaterThanOrEqualTo(48));
      await tester.tap(other);
      await tester.pumpAndSettle();
      // Now the USD page (this override returns the same figures for any key).
      expect(find.byType(CategoryPageScreen), findsOneWidget);
      expect(
        tester
            .widget<CategoryPageScreen>(find.byType(CategoryPageScreen))
            .pageKey
            .code,
        'USD',
      );
      await tester.tap(find.byKey(const Key('cat-page-back')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('source')), findsOneWidget);
      expect(find.byType(CategoryPageScreen), findsNothing);
    });
  });

  group('hide amounts', () {
    testWidgets('every amount is masked, percent and counts stay', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        hidden: HideAmountsHarness(hidden: true),
        overrides: pageOverrides(fig: figures(others: [usd(4000)])),
      );
      for (final k in ['spent', 'left', 'avg']) {
        expect(_text(tester, 'cat-page-value-$k'), contains(kAmountMask));
      }
      expect(_text(tester, 'cat-page-subtitle'), contains('٣١٪'));
      final note = _text(tester, 'zaghlol-note-text');
      expect(note, contains(kAmountMask));
      expect(note, contains('٣٧٪'));
      final l = _l(tester);
      // Screen readers say "amount hidden", never the glyphs.
      expect(
        find.bySemanticsLabel(RegExp(RegExp.escape(kAmountMask))),
        findsNothing,
      );
      expect(
        find.bySemanticsLabel(RegExp(l.insightsSummarySpent)),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp(RegExp.escape(l.commonAmountHidden))),
        findsWidgets,
      );
      handle.dispose();
    });
  });

  group('text scale and size', () {
    for (final locale in [_ar, _en]) {
      testWidgets('130 % at 360 dp, ${locale.languageCode}: no overflow', (
        tester,
      ) async {
        await _pump(
          tester,
          locale: locale,
          scale: 1.3,
          size: const Size(360, 3400),
          overrides: pageOverrides(fig: figures(others: [usd(4000)])),
        );
        expect(tester.takeException(), isNull);
        // Tiles wrap to two rows: not all three in one line.
        final a = tester
            .getTopLeft(find.byKey(const Key('cat-page-tile-spent')))
            .dy;
        final c = tester
            .getTopLeft(find.byKey(const Key('cat-page-tile-avg')))
            .dy;
        expect(c, greaterThan(a));
      });
    }

    testWidgets('back button is a 48 dp target', (tester) async {
      await _pump(tester);
      final s = tester.getSize(find.byKey(const Key('cat-page-back')));
      expect(s.width, greaterThanOrEqualTo(48));
      expect(s.height, greaterThanOrEqualTo(48));
    });
  });

  group('sections load and fail alone', () {
    testWidgets('places error keeps the rest; retry is offered', (
      tester,
    ) async {
      await _pump(tester, overrides: pageOverrides(placesError: true));
      expect(find.byType(ChartError), findsOneWidget);
      expect(find.byKey(const Key('cat-page-value-spent')), findsOneWidget);
      expect(find.byKey(const Key('cat-page-bars')), findsOneWidget);
    });

    testWidgets('figures still loading: header and skeletons', (tester) async {
      await initDateFormatting();
      await tester.binding.setSurfaceSize(const Size(390, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        harness(
          const CategoryPageScreen(
            pageKey: CategoryPageKey(
              'EGP',
              'dining',
              ChartPeriodSelection.thisCycle,
            ),
          ),
          locale: _en,
          overrides: pageOverrides(figuresLoading: true),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(_text(tester, 'cat-page-title'), 'Dining');
      expect(find.byKey(const Key('cat-page-tile-skeleton')), findsNWidgets(3));
      expect(find.byKey(const Key('cat-page-bars')), findsOneWidget);
    });
  });

  testWidgets('semantics: tiles, places and the button are labelled', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);
    final l = _l(tester);
    expect(
      find.bySemanticsLabel(RegExp('${l.insightsSummarySpent}.*٢٬٠٧٠')),
      findsOneWidget,
    );
    final place = tester.getSemantics(
      find.byKey(const Key('cat-page-place-talabat')),
    );
    expect(place.label, contains('Talabat'));
    expect(place.flagsCollection.isButton, isTrue);
    final b = tester.getSemantics(find.byKey(const Key('cat-page-all-txns')));
    expect(b.flagsCollection.isButton, isTrue);
    handle.dispose();
  });
}
