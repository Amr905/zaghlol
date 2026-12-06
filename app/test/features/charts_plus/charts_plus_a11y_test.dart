// T-421: the accessibility pass over the CHARTS-PLUS screens, in ar (RTL) and
// en (LTR), on the real encrypted database: 130 % text without overflow,
// screen-reader labels, hide-amounts masking with no `****` in a spoken
// label, and 48 dp targets. Synthetic data only.
//
//  S-21 with compare and chips ........ group 'S-21 compare and chips'
//  S-29 category page ................. group 'S-29'
//  the not-enough states .............. group 'thin states'
//  the pushed Ask (S-50) over a chart . group 'pushed Ask'

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart' show AppDatabase;
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/core/l10n/digits_mode.dart';
import 'package:zaghlol/core/settings/settings_keys.dart' show DigitsPref;
import 'package:zaghlol/core/ui/z_button.dart';
import 'package:zaghlol/core/ui/z_segmented.dart';
import 'package:zaghlol/features/ask/presentation/ask_screen.dart';
import 'package:zaghlol/features/insights/domain/chart_compare_periods.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol/features/insights/domain/category_page_models.dart'
    show CategoryPageKey;
import 'package:zaghlol/features/insights/domain/chart_period_selection.dart';
import 'package:zaghlol/features/insights/presentation/category_page/category_page_screen.dart';
import 'package:zaghlol/features/insights/presentation/chart_detail.dart';

import '../../core/db/financial_fixtures.dart';
import 'charts_plus_support.dart';

/// Every non-empty label, value, tooltip and hint of the semantics tree.
List<String> spoken(WidgetTester t) {
  final out = <String>[];
  void walk(SemanticsNode n) {
    for (final s in [n.label, n.value, n.tooltip, n.hint]) {
      if (s.isNotEmpty) out.add(s);
    }
    n.visitChildren((c) {
      walk(c);
      return true;
    });
  }

  walk(t.getSemantics(find.byType(MaterialApp)));
  return out;
}

/// The visible text of the screen.
List<String> visible(WidgetTester t) => [
  for (final e in find.byType(Text).evaluate())
    (e.widget as Text).data ?? (e.widget as Text).textSpan?.toPlainText() ?? '',
];

void expectTarget(WidgetTester t, Finder f, {String? reason}) {
  expect(f, findsWidgets, reason: reason);
  for (final e in f.evaluate()) {
    final s = (e.renderObject! as RenderBox).size;
    expect(
      s.height,
      greaterThanOrEqualTo(47.99),
      reason: '${reason ?? e.widget} height',
    );
    expect(
      s.width,
      greaterThanOrEqualTo(47.99),
      reason: '${reason ?? e.widget} width',
    );
  }
}

Future<void> pumpA11y(
  WidgetTester t,
  Widget child,
  AppDatabase db, {
  required Locale locale,
  double scale = 1.0,
  bool hidden = false,
  double width = 360,
  double height = 3200,
  bool dark = false,
}) async {
  await t.binding.setSurfaceSize(Size(width, height));
  addTearDown(() => t.binding.setSurfaceSize(null));
  await t.pumpWidget(
    realHarness(
      child,
      db: db,
      locale: locale,
      scale: scale,
      hidden: hidden,
      dark: dark,
    ),
  );
  await settleDb(t);
}

void main() {
  setUpAll(initDateFormatting);

  group('S-21 compare and chips', () {
    late EncryptedDb edb;
    setUp(() async {
      edb = await EncryptedDb.open(background: false);
      await seedStory(edb.db);
    });
    tearDown(() => edb.close());

    for (final locale in const [enLocale, arLocale]) {
      final lang = locale.languageCode;
      for (final scale in const [1.0, 1.3]) {
        testWidgets('$lang x$scale: no overflow, 48 dp targets, labelled', (
          t,
        ) async {
          final handle = t.ensureSemantics();
          await pumpA11y(
            t,
            const ChartDetailScreen(chart: ChartId.categoryDonut, code: 'EGP'),
            edb.db,
            locale: locale,
            scale: scale,
          );
          expect(t.takeException(), isNull);
          // The compare control: one 48 dp target per basis.
          final control = find.byType(ZSegmentedControl<CompareBasis>);
          expect(control, findsOneWidget);
          expectTarget(
            t,
            find.descendant(of: control, matching: find.byType(InkWell)),
            reason: 'compare segment',
          );
          // The changed-most button and the three chips.
          expectTarget(
            t,
            find.descendant(
              of: find.byKey(const Key('compare-line')),
              matching: find.byType(ZButton),
            ),
            reason: 'changed-most button',
          );
          // The "compare" chip is hidden while the compare block shows
          // (FU-556, T-420 fix round).
          expect(find.byKey(const ValueKey('chart-ask-compare')), findsNothing);
          for (final chip in const ['topMerchants', 'biggestExpense']) {
            expectTarget(
              t,
              find.byKey(ValueKey('chart-ask-$chip')),
              reason: chip,
            );
          }
          // The columns (each a button with its own spoken sentence).
          for (var i = 0; i < 3; i++) {
            expectTarget(
              t,
              find.byKey(Key('compare-group-$i')),
              reason: 'compare column $i',
            );
          }

          // Screen readers: each column says item, both periods, both
          // amounts and the change; the plot says what it compares.
          final said = spoken(t);
          for (final name
              in lang == 'ar'
                  ? const ['فواتير', 'الأكل بره', 'السوبر ماركت']
                  : const ['Bills', 'Dining out', 'Groceries']) {
            expect(
              said
                  .where((s) => s.contains(name) && s.contains('130') == false)
                  .isNotEmpty,
              isTrue,
              reason: 'a spoken label names $name',
            );
          }
          final bills = said.firstWhere(
            (s) =>
                s.contains(lang == 'ar' ? 'فواتير' : 'Bills') &&
                digitsOf(s).contains('1300') &&
                digitsOf(s).contains('900'),
          );
          expect(digitsOf(bills), contains('1300'));
          handle.dispose();
        });
      }

      testWidgets('$lang: the compare segments can be activated by a screen '
          'reader (FU-560)', (t) async {
        final handle = t.ensureSemantics();
        await pumpA11y(
          t,
          const ChartDetailScreen(chart: ChartId.categoryDonut, code: 'EGP'),
          edb.db,
          locale: locale,
        );
        final control = t.widget<ZSegmentedControl<CompareBasis>>(
          find.byType(ZSegmentedControl<CompareBasis>),
        );
        for (final s in control.segments) {
          final node = t.getSemantics(
            find.descendant(
              of: find.byType(ZSegmentedControl<CompareBasis>),
              matching: find.bySemanticsLabel(s.label),
            ),
          );
          expect(
            node.getSemanticsData().hasAction(SemanticsAction.tap),
            isTrue,
            reason: '"${s.label}" has no tap action',
          );
        }
        handle.dispose();
      });

      testWidgets('$lang: hide amounts masks the figures and no spoken label '
          'carries the mask glyphs', (t) async {
        final handle = t.ensureSemantics();
        await pumpA11y(
          t,
          const ChartDetailScreen(chart: ChartId.categoryDonut, code: 'EGP'),
          edb.db,
          locale: locale,
          hidden: true,
          scale: 1.3,
        );
        final l = l10n(t);
        expect(t.takeException(), isNull);
        // On screen the amounts are masked and percentages stay.
        final shown = visible(t);
        expect(shown.where((s) => s.contains('****')), isNotEmpty);
        expect(
          shown.where((s) => RegExp(r'1[,٬]?300|١[,٬]?٣٠٠').hasMatch(s)),
          isEmpty,
          reason: 'the Bills amount is not drawn',
        );
        expect(
          shown.where((s) => s.contains('%') || s.contains('٪')),
          isNotEmpty,
          reason: 'percentages are not amounts',
        );
        // To a screen reader: "amount hidden", never the glyphs.
        final said = spoken(t);
        expect(said.where((s) => s.contains('****')), isEmpty);
        expect(said.where((s) => s.contains(l.commonAmountHidden)), isNotEmpty);
        handle.dispose();
      });
    }

    testWidgets('en dark, 130 %: no overflow', (t) async {
      await pumpA11y(
        t,
        const ChartDetailScreen(chart: ChartId.topMerchants, code: 'EGP'),
        edb.db,
        locale: enLocale,
        scale: 1.3,
        dark: true,
      );
      expect(t.takeException(), isNull);
      expect(find.byKey(const Key('compare-line')), findsOneWidget);
    });
  });

  group('S-29', () {
    late EncryptedDb edb;
    setUp(() async {
      edb = await EncryptedDb.open(background: false);
      await seedStory(edb.db);
    });
    tearDown(() => edb.close());

    const page = CategoryPageScreen(
      pageKey: CategoryPageKey('EGP', 'dining', ChartPeriodSelection.thisCycle),
    );

    for (final locale in const [enLocale, arLocale]) {
      final lang = locale.languageCode;
      for (final scale in const [1.0, 1.3]) {
        testWidgets('$lang x$scale: no overflow, 48 dp, spoken labels', (
          t,
        ) async {
          final handle = t.ensureSemantics();
          await pumpA11y(t, page, edb.db, locale: locale, scale: scale);
          expect(t.takeException(), isNull);
          expectTarget(
            t,
            find.byKey(const Key('cat-page-back')),
            reason: 'back',
          );
          expectTarget(
            t,
            find.byKey(const Key('cat-page-all-txns')),
            reason: 'all transactions',
          );
          expectTarget(
            t,
            find.byKey(const Key('cat-page-set-budget')),
            reason: 'set budget',
          );
          for (final k in const ['talabat', 'cilantro']) {
            expectTarget(t, find.byKey(Key('cat-page-place-$k')), reason: k);
          }
          final said = spoken(t);
          final name = lang == 'ar' ? 'الأكل بره' : 'Dining out';
          // The header is one spoken line with the name; the figures are
          // spoken with their labels ("label: value").
          expect(said.where((s) => s.startsWith(name)), isNotEmpty);
          expect(
            said.where((s) => digitsOf(s).contains('800')),
            isNotEmpty,
            reason: 'the amount is spoken',
          );
          // Every place row is a button saying name, count and amount.
          final talabat = said.where(
            (s) => s.contains('Talabat') && digitsOf(s).contains('600'),
          );
          expect(talabat, isNotEmpty);
          handle.dispose();
        });
      }

      testWidgets('$lang: hide amounts, 130 %', (t) async {
        final handle = t.ensureSemantics();
        await pumpA11y(
          t,
          page,
          edb.db,
          locale: locale,
          scale: 1.3,
          hidden: true,
        );
        final l = l10n(t);
        expect(t.takeException(), isNull);
        final shown = visible(t);
        expect(shown.where((s) => s.contains('****')), isNotEmpty);
        expect(
          shown.where((s) => RegExp('800|٨٠٠').hasMatch(s)),
          isEmpty,
          reason: 'no amount is drawn',
        );
        final said = spoken(t);
        expect(said.where((s) => s.contains('****')), isEmpty);
        expect(said.where((s) => s.contains(l.commonAmountHidden)), isNotEmpty);
        handle.dispose();
      });
    }
  });

  group('thin states', () {
    late EncryptedDb edb;
    setUp(() async {
      edb = await EncryptedDb.open(background: false);
      await edb.db.into(edb.db.accounts).insert(account('acc1'));
      for (var i = 0; i < 6; i++) {
        await addTxn(edb.db, 'w$i', 12000 + i, at(2026, 11, 26 + i));
      }
    });
    tearDown(() => edb.close());

    for (final locale in const [enLocale, arLocale]) {
      final lang = locale.languageCode;
      for (final scale in const [1.0, 1.3]) {
        testWidgets('$lang x$scale: the progress is spoken and does not '
            'overflow', (t) async {
          final handle = t.ensureSemantics();
          await pumpA11y(
            t,
            const ChartDetailScreen(chart: ChartId.dayHourPattern, code: 'EGP'),
            edb.db,
            locale: locale,
            scale: scale,
          );
          expect(t.takeException(), isNull);
          final l = l10n(t);
          final digits = DigitsMode.resolve(DigitsPref.auto, lang);
          final node = t
              .getSemantics(find.byKey(const Key('thin-progress')))
              .getSemanticsData();
          // The label says what is missing, the value how far along it is:
          // 60 %, in the digits and with the percent sign of the language.
          final label = l.insightsThinProgressTxns(
            10,
            digits.render('6'),
            digits.render('10'),
          );
          expect(node.label, contains(label));
          expect(node.value, digits.render('60%'));
          // The preview shape is decoration: a screen reader skips it.
          final said = spoken(t);
          expect(said.where((s) => s.contains(label)), isNotEmpty);
          // Nothing else competes with the line: no explainer, no chips.
          expect(find.text(l.insightsChartsExplain), findsNothing);
          handle.dispose();
        });
      }
    }
  });

  group('pushed Ask', () {
    late EncryptedDb edb;
    setUp(() async {
      edb = await EncryptedDb.open(background: false);
      await seedStory(edb.db);
    });
    tearDown(() => edb.close());

    for (final locale in const [enLocale, arLocale]) {
      final lang = locale.languageCode;
      for (final hidden in const [false, true]) {
        testWidgets('$lang hidden=$hidden x1.3: S-50 over the chart', (
          t,
        ) async {
          final handle = t.ensureSemantics();
          await pumpA11y(
            t,
            const ChartDetailScreen(chart: ChartId.topMerchants, code: 'EGP'),
            edb.db,
            locale: locale,
            scale: 1.3,
            hidden: hidden,
            height: 2600,
          );
          final chip = find.byKey(const ValueKey('chart-ask-biggestExpense'));
          await t.ensureVisible(chip);
          await t.tap(chip);
          await settleDb(t, rounds: 14);
          expect(find.byType(AskScreen), findsOneWidget);
          expect(t.takeException(), isNull);
          final l = l10n(t);
          // The way back is a 48 dp target with its name.
          expectTarget(
            t,
            find.descendant(
              of: find.byType(AskScreen),
              matching: find.byTooltip(l.commonActionBackA11y),
            ),
            reason: 'back',
          );
          expectTarget(
            t,
            find.descendant(
              of: find.byType(AskScreen),
              matching: find.byType(TextField),
            ),
            reason: 'composer',
          );
          // The answer: the biggest expense, with its amount masked when
          // amounts are hidden and spoken as "amount hidden".
          final shown = visible(t).join(' | ');
          expect(shown, contains('Telecom'));
          final said = spoken(t);
          expect(said.where((s) => s.contains('****')), isEmpty);
          if (hidden) {
            expect(shown, contains('****'));
            expect(
              RegExp('1[,٬]?300|١[,٬]?٣٠٠').hasMatch(shown),
              isFalse,
              reason: 'the amount is not drawn',
            );
            expect(
              said.where((s) => s.contains(l.commonAmountHidden)),
              isNotEmpty,
            );
          } else {
            expect(digitsOf(shown), contains('1300'));
          }
          handle.dispose();
        });
      }
    }
  });
}
