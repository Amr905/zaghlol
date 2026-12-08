// T-420: S-21 compare (control, columns, tooltip band, line, button), every
// state in ar and en. Synthetic data only.
//
// AC map (task file):
//  AC1 Bills tooltip + line + button        -> 'tooltip opens on the changed-most item', 'line and button'
//  AC2 new / gone / flat / compared total 0 -> 'new item', 'gone item', 'flat line', 'compared total 0'
//  AC3 hide amounts                         -> 'hide amounts'
//  AC4 6 / 5 groups, 48 dp, live region     -> 'group cap', 'semantics'
//  AC5 RTL order                            -> 'RTL order'
//  AC6 no danger / apricot, gate / none     -> 'gate off', 'no option'
//  AC7 compare error keeps the list         -> 'errors'

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/rendering.dart';
import 'package:zaghlol/features/insights/application/chart_compare_providers.dart';
import 'package:zaghlol/features/insights/domain/chart_compare_periods.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol/features/insights/presentation/category_page/category_page_screen.dart';
import 'package:zaghlol/features/insights/presentation/charts/chart_bodies.dart';
import 'package:zaghlol/features/insights/presentation/charts/compare/compare_columns.dart';
import 'package:zaghlol/core/ui/zaghlol_note.dart';
import 'package:zaghlol/features/mascot/presentation/zaghlol_avatar.dart';

import 'compare_test_support.dart';

Finder _group(int i) => find.byKey(Key('compare-group-$i'));
int _groupCount() => find
    .byWidgetPredicate((w) {
      final k = w.key;
      return k is Key && k.toString().startsWith("[<'compare-group-");
    })
    .evaluate()
    .length;

Map<CompareBasis, CompareData> _only(CompareData d) => {d.basis: d};

void main() {
  for (final locale in [enLocale, arLocale]) {
    final tag = locale.languageCode;
    final ar = tag == 'ar';

    group('control and legend ($tag)', () {
      testWidgets('three options, real names, mint pair', (tester) async {
        await pumpCompare(tester, locale: locale);
        final l = lOf(tester);
        expect(find.text(l.insightsCompareWith), findsOneWidget);
        expect(find.text(ar ? 'الشهر اللي فات' : 'Last month'), findsOneWidget);
        expect(
          find.text(ar ? 'متوسط ٣ شهور' : 'Average of 3 months'),
          findsOneWidget,
        );
        expect(
          find.text(ar ? 'نفس الشهر من سنة' : 'Same month last year'),
          findsOneWidget,
        );
        // Legend: the real period names, never fixed words.
        expect(find.text(ar ? 'نوفمبر' : 'November'), findsWidgets);
        expect(find.text(ar ? 'أكتوبر' : 'October'), findsWidgets);
        // The open-period note names the shown month.
        expect(find.byKey(const Key('compare-open-note')), findsOneWidget);
        expect(
          find.text(l.insightsCompareOpenNote(ar ? 'نوفمبر' : 'November')),
          findsOneWidget,
        );
      });

      testWidgets('each option: stores the pick and draws its own names', (
        tester,
      ) async {
        await pumpCompare(tester, locale: locale);
        final l = lOf(tester);
        await tester.tap(
          find.text(ar ? 'متوسط ٣ شهور' : 'Average of 3 months'),
        );
        await tester.pumpAndSettle();
        expect(FakeCompareSetting.writes, [CompareBasis.average]);
        // Legend + tip use the average's name; the line says "your average".
        expect(
          find.text(ar ? 'متوسط ٣ شهور' : 'Average of 3 months'),
          findsWidgets,
        );
        expect(tipText(tester).l2, contains(ar ? 'متوسط ٣ شهور' : 'Average'));
        final line = lineText(tester);
        expect(
          line,
          contains(
            ar
                ? l.insightsLegendAverage
                : l.insightsLegendAverage.toLowerCase(),
          ),
        );

        await tester.tap(
          find.text(ar ? 'نفس الشهر من سنة' : 'Same month last year'),
        );
        await tester.pumpAndSettle();
        expect(FakeCompareSetting.writes, [
          CompareBasis.average,
          CompareBasis.lastYear,
        ]);
        // Same month, a year back: the names carry the year.
        expect(
          find.textContaining('2025'.replaceAll('2025', ar ? '٢٠٢٥' : '2025')),
          findsWidgets,
        );
      });

      testWidgets('one option only: no control, the legend names both', (
        tester,
      ) async {
        await pumpCompare(
          tester,
          locale: locale,
          overrides: compareOverrides(options: [CompareBasis.previous]),
        );
        final l = lOf(tester);
        expect(find.text(l.insightsCompareWith), findsNothing);
        expect(find.text(ar ? 'أكتوبر' : 'October'), findsWidgets);
        expect(_group(0), findsOneWidget);
      });

      testWidgets('remembered choice is selected', (tester) async {
        await pumpCompare(
          tester,
          locale: locale,
          overrides: compareOverrides(stored: CompareBasis.lastYear),
        );
        expect(
          tester.getSemantics(
            find.bySemanticsLabel(
              ar ? 'نفس الشهر من سنة' : 'Same month last year',
            ),
          ),
          matchesSemantics(
            label: ar ? 'نفس الشهر من سنة' : 'Same month last year',
            isButton: true,
            isSelected: true,
            hasSelectedState: true,
            // FU-560 (T-421): a screen reader can activate a segment.
            hasTapAction: true,
          ),
        );
      });

      testWidgets('an unavailable stored choice shows the first offered one '
          'and is never overwritten', (tester) async {
        await pumpCompare(
          tester,
          locale: locale,
          overrides: compareOverrides(
            stored: CompareBasis.average,
            options: [CompareBasis.previous, CompareBasis.lastYear],
          ),
        );
        expect(
          tester.getSemantics(
            find.bySemanticsLabel(ar ? 'الشهر اللي فات' : 'Last month'),
          ),
          matchesSemantics(
            label: ar ? 'الشهر اللي فات' : 'Last month',
            isButton: true,
            isSelected: true,
            hasSelectedState: true,
            // FU-560 (T-421): a screen reader can activate a segment.
            hasTapAction: true,
          ),
        );
        expect(FakeCompareSetting.writes, isEmpty);
      });
    });

    group('tooltip, line and button ($tag)', () {
      testWidgets('tooltip opens on the changed-most item (AC1)', (
        tester,
      ) async {
        await pumpCompare(tester, locale: locale);
        final tip = tipText(tester);
        if (ar) {
          expect(tip.l1, contains('فواتير'));
          expect(tip.l1, contains('١٬٢٠٠'));
          expect(tip.l2, contains('أكتوبر'));
          expect(tip.l2, contains('٩١٥'));
          expect(tip.l2, contains('زادت ٣١%'));
        } else {
          expect(tip.l1, contains('Bills'));
          expect(tip.l1, contains('1,200'));
          expect(tip.l2, contains('October'));
          expect(tip.l2, contains('915'));
          expect(tip.l2, contains('up 31%'));
        }
      });

      testWidgets('tooltip moves, closes on a second tap and outside', (
        tester,
      ) async {
        await pumpCompare(tester, locale: locale);
        expect(find.byKey(const Key('compare-tip')), findsOneWidget);
        // Groups: Eating out, Bills, Groceries... Tap Groceries.
        await tester.tap(_group(2));
        await tester.pumpAndSettle();
        expect(tipText(tester).l1, contains(ar ? 'السوبر ماركت' : 'Groceries'));
        // Second tap closes: the band shows the hint.
        await tester.tap(_group(2));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('compare-tip')), findsNothing);
        expect(find.byKey(const Key('compare-tip-hint')), findsOneWidget);
        // Tap opens again, then a tap outside the plot closes it.
        await tester.tap(_group(1));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('compare-tip')), findsOneWidget);
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('compare-tip')), findsNothing);
        // The control does not count as "outside".
        await tester.tap(_group(1));
        await tester.pumpAndSettle();
        await tester.tap(
          find.text(ar ? 'متوسط ٣ شهور' : 'Average of 3 months'),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('compare-tip')), findsOneWidget);
      });

      testWidgets(
        'line names Bills; the button opens its category page (AC1)',
        (tester) async {
          await pumpCompare(
            tester,
            locale: locale,
            overrides: compareOverrides(pageSections: true),
          );
          final l = lOf(tester);
          final text = lineText(tester);
          if (ar) {
            expect(text, contains('أكبر فرق كان في فواتير'));
            expect(text, contains('زاد ٢٨٥ ج.م عن أكتوبر'));
          } else {
            expect(text, contains('The biggest change was Bills'));
            expect(text, contains('up EGP 285 on October'));
          }
          // No mascot on S-21's compare line (the explainer holds the one).
          expect(
            find.descendant(
              of: find.byType(ZaghlolNote),
              matching: find.byType(ZaghlolAvatar),
            ),
            findsNothing,
          );
          final label = l.insightsCompareOpenCategory(
            ar ? 'فواتير' : 'Bills',
            ar ? 'نوفمبر' : 'November',
          );
          expect(find.text(label), findsOneWidget);
          final button = find.byKey(const Key('zaghlol-note-button'));
          expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
          await tester.ensureVisible(button);
          await tester.tap(button);
          await tester.pumpAndSettle();
          final page = tester.widget<CategoryPageScreen>(
            find.byType(CategoryPageScreen),
          );
          expect(page.pageKey.categoryId, 'bills');
          expect(page.pageKey.code, 'EGP');
        },
      );

      testWidgets('new item shows "new" with no percent (EC-83)', (
        tester,
      ) async {
        final then = octThen()..remove('bills');
        await pumpCompare(
          tester,
          locale: locale,
          overrides: compareOverrides(
            options: [CompareBasis.previous],
            data: _only(compareData(then: then)),
          ),
        );
        expect(tipText(tester).l1, contains(ar ? 'فواتير' : 'Bills'));
        final l2 = tipText(tester).l2!;
        expect(l2, contains(ar ? 'جديدة' : 'new'));
        // T-425: the compared amount reads as zero, never a bare currency.
        expect(l2, contains(ar ? '٠٫٠٠' : '0.00'));
        expect(l2, isNot(contains('%')));
        expect(l2, isNot(contains('٪')));
      });

      testWidgets('gone item: ghost bar alone, "down 100%" (EC-84)', (
        tester,
      ) async {
        final now = {'eat': p(1350), 'groc': p(980), 'trans': p(760)};
        await pumpCompare(
          tester,
          locale: locale,
          overrides: compareOverrides(
            options: [CompareBasis.previous],
            data: _only(compareData(now: now)),
          ),
        );
        // Bills is a C-only group at the end, before nothing else; select it.
        final groupsN = _groupCount();
        expect(groupsN, greaterThan(1));
        // The headline is still Bills (largest change): its tip is open.
        expect(tipText(tester).l1, contains(ar ? 'فواتير' : 'Bills'));
        final l2 = tipText(tester).l2!;
        expect(l2, contains(ar ? '١٠٠%' : '100%'));
        expect(l2, contains(ar ? 'مفيش في نوفمبر' : 'none in November'));
      });

      testWidgets('flat line has no button (EC-85)', (tester) async {
        await pumpCompare(
          tester,
          locale: locale,
          overrides: compareOverrides(
            options: [CompareBasis.previous],
            data: _only(compareData(then: novNow())),
          ),
        );
        final l = lOf(tester);
        final text = lineText(tester);
        expect(
          text,
          l.insightsCompareLineFlat(
            ar ? 'نوفمبر' : 'November',
            ar ? 'أكتوبر' : 'October',
          ),
        );
        expect(find.byKey(const Key('zaghlol-note-button')), findsNothing);
        // Nothing changed most: the band shows the hint.
        expect(find.byKey(const Key('compare-tip')), findsNothing);
        expect(find.byKey(const Key('compare-tip-hint')), findsOneWidget);
      });

      testWidgets('compared total 0: ghost stubs, no line (FU-542)', (
        tester,
      ) async {
        await pumpCompare(
          tester,
          locale: locale,
          overrides: compareOverrides(
            options: [CompareBasis.average],
            data: _only(
              compareData(basis: CompareBasis.average, then: const {}),
            ),
          ),
        );
        // T-425: a calm line says there was nothing in the compared period.
        final l = lOf(tester);
        expect(
          lineText(tester),
          l.insightsCompareLineNothingThen(ar ? 'متوسطك' : 'your average'),
        );
        expect(find.byKey(const Key('zaghlol-note-button')), findsNothing);
        // The bars still show and the tooltip still answers "new".
        expect(_group(0), findsOneWidget);
      });

      testWidgets('USD chart with ghost bars only (EC-90)', (tester) async {
        await pumpCompare(
          tester,
          locale: locale,
          overrides: compareOverrides(
            options: [CompareBasis.previous],
            data: _only(
              compareData(code: 'USD', now: const {}, then: {'bills': 4000}),
            ),
            donut: const ChartNotEnoughData(
              NotEnoughReason.noData,
              have: 0,
              need: 1,
            ),
          ),
        );
        expect(_group(0), findsOneWidget);
        // T-425: nothing yet in the shown period gets its own calm line.
        final l = lOf(tester);
        expect(
          lineText(tester),
          l.insightsCompareLineNothingNow(
            ar ? 'نوفمبر' : 'November',
            ar ? 'أكتوبر' : 'October',
          ),
        );
      });

      testWidgets('hide amounts masks the tooltip, line and labels (AC3)', (
        tester,
      ) async {
        await pumpCompare(
          tester,
          locale: locale,
          hidden: true,
          overrides: compareOverrides(),
        );
        final tip = tipText(tester);
        expect(tip.l1, contains('****'));
        expect(tip.l2, contains('****'));
        expect(tip.l2, contains(ar ? '٣١%' : '31%'));
        final line = lineText(tester);
        expect(line, contains('****'));
        expect(line, isNot(contains('285')));
        expect(line, isNot(contains('٢٨٥')));
        // Screen readers never hear the glyphs.
        final l = lOf(tester);
        expect(
          find.bySemanticsLabel(RegExp(RegExp.escape(l.commonAmountHidden))),
          findsWidgets,
        );
        expect(find.bySemanticsLabel(RegExp(r'\*\*\*\*')), findsNothing);
      });
    });

    group('states ($tag)', () {
      testWidgets('gate off: S-21 as today (donut, no compare)', (
        tester,
      ) async {
        await pumpCompare(
          tester,
          locale: locale,
          overrides: compareOverrides(plus: false),
        );
        final l = lOf(tester);
        expect(find.text(l.insightsCompareWith), findsNothing);
        expect(find.byType(CompareColumns), findsNothing);
        expect(find.byType(DonutBody), findsOneWidget);
        expect(find.byType(DonutRows), findsOneWidget);
      });

      testWidgets('no option: S-21 as today', (tester) async {
        await pumpCompare(
          tester,
          locale: locale,
          overrides: compareOverrides(options: const []),
        );
        expect(find.byType(CompareColumns), findsNothing);
        expect(find.byType(DonutBody), findsOneWidget);
      });

      testWidgets('compare replaces the donut; the list stays below', (
        tester,
      ) async {
        await pumpCompare(tester, locale: locale);
        expect(find.byType(DonutBody), findsNothing);
        expect(find.byType(CompareColumns), findsOneWidget);
        expect(find.byType(DonutRows), findsOneWidget);
        final cols = tester.getTopLeft(find.byType(CompareColumns)).dy;
        final rows = tester.getTopLeft(find.byType(DonutRows)).dy;
        expect(cols, lessThan(rows));
      });

      testWidgets('loading shows the skeleton; the list stays', (tester) async {
        await tester.runAsync(() async {});
        await pumpCompareNoSettle(
          tester,
          locale: locale,
          overrides: compareOverrides(optionsLoading: true),
        );
        final l = lOf(tester);
        expect(
          find.bySemanticsLabel(l.insightsChartsLoadingA11y),
          findsWidgets,
        );
        expect(find.byType(CompareColumns), findsNothing);
        expect(find.byType(DonutRows), findsOneWidget);
      });

      testWidgets('options error: retry in the block, list stays', (
        tester,
      ) async {
        await pumpCompare(
          tester,
          locale: locale,
          overrides: compareOverrides(optionsError: StateError('x')),
        );
        final l = lOf(tester);
        expect(find.text(l.insightsChartsCardError), findsOneWidget);
        expect(find.byKey(const Key('compare-retry')), findsOneWidget);
        expect(find.byType(CompareColumns), findsNothing);
        expect(find.byType(DonutRows), findsOneWidget);
      });

      testWidgets('compare query error hides control and line', (tester) async {
        await pumpCompare(
          tester,
          locale: locale,
          overrides: compareOverrides(dataError: StateError('x')),
        );
        final l = lOf(tester);
        expect(find.text(l.insightsCompareWith), findsNothing);
        expect(find.byKey(const Key('compare-retry')), findsOneWidget);
        expect(find.byKey(const Key('compare-line')), findsNothing);
        expect(find.byType(DonutRows), findsOneWidget);
      });
    });

    group('layout ($tag)', () {
      testWidgets('RTL order: the largest group at the start edge', (
        tester,
      ) async {
        await pumpCompare(tester, locale: locale);
        final first = tester.getCenter(_group(0)).dx;
        final second = tester.getCenter(_group(1)).dx;
        if (ar) {
          expect(first, greaterThan(second));
        } else {
          expect(first, lessThan(second));
        }
      });

      testWidgets('the earlier bar is at the start edge of each pair', (
        tester,
      ) async {
        await pumpCompare(tester, locale: locale);
        final render = tester.renderObject<RenderCustomPaint>(
          find.descendant(of: _group(0), matching: find.byType(CustomPaint)),
        );
        final rec = TestRecordingCanvas();
        render.painter!.paint(rec, render.size);
        double? solidLeft;
        double? ghostLeft;
        for (final i in rec.invocations) {
          final name = i.invocation.memberName;
          final args = i.invocation.positionalArguments;
          if (name == #drawRRect) {
            final rr = args[0] as RRect;
            // The solid bar of this period (not the selected column).
            if (rr.width < 30) solidLeft = rr.left;
          } else if (name == #drawPath) {
            final b = (args[0] as Path).getBounds();
            ghostLeft ??= b.left;
          }
        }
        expect(solidLeft, isNotNull);
        expect(ghostLeft, isNotNull);
        if (ar) {
          expect(ghostLeft, greaterThan(solidLeft!));
        } else {
          expect(ghostLeft, lessThan(solidLeft!));
        }
      });

      testWidgets('6 groups at 360 dp, 5 at 320 dp, each at least 48 dp', (
        tester,
      ) async {
        await pumpCompare(tester, locale: locale, size: const Size(360, 2000));
        // 7 categories fold: 5 named + Other = 6 groups.
        expect(_groupCount(), 6);
        for (var i = 0; i < 6; i++) {
          expect(tester.getSize(_group(i)).width, greaterThanOrEqualTo(48));
          expect(tester.getSize(_group(i)).height, greaterThanOrEqualTo(48));
        }
        await pumpCompare(tester, locale: locale, size: const Size(320, 2000));
        expect(_groupCount(), 5);
        for (var i = 0; i < 5; i++) {
          expect(tester.getSize(_group(i)).width, greaterThanOrEqualTo(48));
        }
      });

      testWidgets('130 % text at 360 dp: no overflow', (tester) async {
        await pumpCompare(
          tester,
          locale: locale,
          scale: 1.3,
          size: const Size(360, 3000),
        );
        expect(tester.takeException(), isNull);
        expect(_groupCount(), 6);
        final band = tester.getSize(find.byKey(const Key('compare-tip-band')));
        expect(band.height, greaterThanOrEqualTo(56 * 1.3 - 0.5));
      });

      testWidgets('True Black draws without an exception', (tester) async {
        await pumpCompare(tester, locale: locale, dark: true);
        expect(tester.takeException(), isNull);
        expect(find.byType(CompareColumns), findsOneWidget);
      });

      testWidgets('reduce motion: switching is immediate', (tester) async {
        await pumpCompare(tester, locale: locale);
        await tester.tap(
          find.text(ar ? 'متوسط ٣ شهور' : 'Average of 3 months'),
        );
        await tester.pumpAndSettle();
        // StillMascot (reduce motion) is on in the harness: one card only.
        expect(find.byType(CompareColumns), findsOneWidget);
      });
    });

    group('semantics ($tag)', () {
      testWidgets('group label, selected state, polite live band', (
        tester,
      ) async {
        await pumpCompare(tester, locale: locale);
        // Screen-reader label per pair: item, now, compared name, change.
        final bills = clean(tester.getSemantics(_group(1)).label);
        if (ar) {
          expect(bills, startsWith('فواتير: نوفمبر ١٬٢٠٠ ج.م'));
          expect(bills, contains('أكتوبر ٩١٥ ج.م'));
          expect(bills, endsWith('زادت ٣١%'));
        } else {
          expect(bills, 'Bills: November EGP 1,200, October EGP 915, up 31%');
        }
        final groupNode = tester.getSemantics(_group(1));
        expect(groupNode.flagsCollection.isButton, isTrue);
        expect(
          groupNode.flagsCollection.isSelected.toString(),
          contains('isTrue'),
        );
        expect(
          tester.getSemantics(_group(0)).flagsCollection.isSelected.toString(),
          isNot(contains('isTrue')),
        );
        // The band speaks the open tooltip, as a live region.
        final band = tester.getSemantics(
          find.byKey(const Key('compare-tip-band')),
        );
        expect(clean(band.label), bills);
        expect(band.flagsCollection.isLiveRegion, isTrue);
      });
    });
  }
}
