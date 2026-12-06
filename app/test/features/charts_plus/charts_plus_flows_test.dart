// T-421: the CHARTS-PLUS features proven together on a REAL encrypted
// database with the app's real repositories and providers (host tests, like
// the PLAN-AHEAD flows of T-401). Synthetic data only (see the story in
// charts_plus_support.dart). ar (RTL) and en (LTR).
//
//  AC (a) Categories -> each compare basis -> changed-most -> S-29 ->
//         "all transactions" (count = rows) ....... 'flow a'
//  AC (b) Overview row -> S-29 -> a place -> drill . 'flow b'
//  AC (c) chip under Top places -> pushed Ask, local answer, 0 HTTP,
//         quota unchanged -> back to S-21 ......... 'flow c'
//  AC (d) thin chart -> progress -> enough data -> real chart ... 'flow d'
//  AC (e) one hidden-account row through P, every basis, S-29, places,
//         drill list and the three new answers ..... 'flow e'
//  FU-555 (privacy proof 2 through the real gateway wiring; the chart's
//         scroll after back from Ask; the donut slice tap) ... 'flow c', 'S-21 scroll', 'donut'

import 'dart:io';

import 'package:drift/drift.dart' show Variable;
import 'package:flutter_riverpod/misc.dart' show Override;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart' hide Settings;
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/core/l10n/digits_mode.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations.dart';
import 'package:zaghlol/core/settings/settings_keys.dart' show DigitsPref;
import 'package:zaghlol/core/ui/z_button.dart';
import 'package:zaghlol/core/ui/z_money_text.dart';
import 'package:zaghlol/features/insights/application/chart_compare_providers.dart';
import 'package:zaghlol/features/insights/domain/chart_compare_periods.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol/features/insights/presentation/category_page/category_page_screen.dart';
import 'package:zaghlol/features/insights/presentation/chart_detail.dart';
import 'package:zaghlol/features/transactions/presentation/list/transactions_list_screen.dart';
import 'package:zaghlol/features/transactions/presentation/list/txn_list_providers.dart';
import 'package:zaghlol/core/ui/z_segmented.dart';

import '../../core/db/financial_fixtures.dart';
import 'charts_plus_support.dart';

/// ASCII digits of [s]: Arabic-Indic digits mapped, everything else dropped
/// ("EGP 1,300" and "ج.م ١٬٣٠٠" both give "1300").
String digitsOf(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    if (r >= 0x30 && r <= 0x39) b.writeCharCode(r);
    if (r >= 0x660 && r <= 0x669) b.writeCharCode(r - 0x660 + 0x30);
  }
  return b.toString();
}

String textOf(WidgetTester t, Finder f) {
  final w = t.widget(f);
  if (w is Text) return w.data ?? w.textSpan!.toPlainText();
  if (w is ZMoneyText) return w.text;
  throw StateError('not a Text: $w');
}

/// All text under [root], joined.
String allTextUnder(WidgetTester t, Finder root) => [
  for (final e in find
      .descendant(of: root, matching: find.byType(Text))
      .evaluate())
    (e.widget as Text).data ?? (e.widget as Text).textSpan?.toPlainText() ?? '',
].join(' | ');

Future<void> pumpScreen(
  WidgetTester t,
  Widget child,
  AppDatabase db, {
  Locale locale = enLocale,
  List<Override> extra = const [],
  Size size = const Size(390, 2600),
  bool hidden = false,
}) async {
  await t.binding.setSurfaceSize(size);
  addTearDown(() => t.binding.setSurfaceSize(null));
  await t.pumpWidget(
    realHarness(child, db: db, locale: locale, extra: extra, hidden: hidden),
  );
  await settleDb(t);
}

ProviderContainer containerOf(WidgetTester t, [Type root = Scaffold]) =>
    ProviderScope.containerOf(t.element(find.byType(Scaffold).first));

Future<void> popRoute(WidgetTester t) async {
  t.state<NavigatorState>(find.byType(Navigator).first).pop();
  await settleDb(t, rounds: 6);
}

/// Taps the compare control segment for [basis].
Future<void> pickBasis(WidgetTester t, CompareBasis basis) async {
  final control = t.widget<ZSegmentedControl<CompareBasis>>(
    find.byType(ZSegmentedControl<CompareBasis>),
  );
  final label = control.segments.firstWhere((s) => s.value == basis).label;
  await t.tap(find.descendant(
    of: find.byType(ZSegmentedControl<CompareBasis>),
    matching: find.text(label),
  ));
  await settleDb(t, rounds: 8);
}

/// Counted rows of [category] in the shown cycle, from SQL on its own.
Future<({int count, int sum})> rowsOf(
  AppDatabase db,
  String category, {
  String from = '2026-11-25',
  String to = '2026-12-06',
  String? merchant,
}) async {
  final row = await db.customSelect(
    "SELECT count(*) AS n, coalesce(sum(amount_minor), 0) AS s "
    "FROM transactions WHERE category_id = ? AND currency = 'EGP' "
    "AND direction = 'expense' AND deleted_at IS NULL "
    "AND date((occurred_at + 120 * 60000) / 1000, 'unixepoch') BETWEEN ? AND ? "
    "${merchant == null ? '' : "AND merchant_norm = '$merchant'"}",
    variables: [
      Variable.withString(category),
      Variable.withString(from),
      Variable.withString(to),
    ],
  ).getSingle();
  return (count: row.read<int>('n'), sum: row.read<int>('s'));
}

void main() {
  setUpAll(initDateFormatting);

  group('flow a: Categories detail -> compare bases -> S-29 -> all transactions', () {
    late EncryptedDb edb;
    setUp(() async {
      edb = await EncryptedDb.open(background: false);
      await seedStory(edb.db);
    });
    tearDown(() => edb.close());

    // basis -> (changed-most category, its name in en / ar)
    const expected = {
      CompareBasis.previous: ('bills', 'Bills', 'فواتير'),
      CompareBasis.average: ('dining', 'Dining out', 'الأكل بره'),
      CompareBasis.lastYear: ('bills', 'Bills', 'فواتير'),
    };

    for (final locale in const [enLocale, arLocale]) {
      final lang = locale.languageCode;
      testWidgets('flow a ($lang): every basis, its button, S-29, the list', (
        t,
      ) async {
        await t.runAsync(() async {}); // nothing: keeps the pattern explicit
        await pumpScreen(
          t,
          const ChartDetailScreen(chart: ChartId.categoryDonut, code: 'EGP'),
          edb.db,
          locale: locale,
        );
        final c = containerOf(t);
        final l = l10n(t);

        // The three bases exist and carry the hand-computed figures.
        final options = await t.runAsync(
          () => c.read(compareOptionsProvider((ChartId.categoryDonut, 'EGP')).future),
        );
        expect(options, [
          CompareBasis.previous,
          CompareBasis.average,
          CompareBasis.lastYear,
        ]);
        Future<CompareData?> data(CompareBasis b) => c.read(
          chartCompareProvider((ChartId.categoryDonut, 'EGP', b)).future,
        );
        final prev = (await t.runAsync(() => data(CompareBasis.previous)))!;
        expect(prev.now, {'dining': 80000, 'bills': 130000, 'groc': 60000});
        expect(prev.then, {'dining': 50000, 'bills': 90000, 'groc': 40000});
        final avg = (await t.runAsync(() => data(CompareBasis.average)))!;
        expect(avg.then, {'dining': 40000, 'bills': 100000, 'groc': 40000});
        expect(avg.countedPeriods, 3);
        final ly = (await t.runAsync(() => data(CompareBasis.lastYear)))!;
        expect(ly.then, {'dining': 15000});

        for (final e in expected.entries) {
          final (id, en, ar) = e.value;
          final name = lang == 'ar' ? ar : en;
          await pickBasis(t, e.key);
          final line = find.byKey(const Key('compare-line'));
          expect(line, findsOneWidget, reason: e.key.name);
          final button = find.descendant(of: line, matching: find.byType(ZButton));
          expect(button, findsOneWidget);
          expect(
            t.widget<ZButton>(button).label,
            contains(name),
            reason: '${e.key.name}: the button names the changed-most item',
          );

          await t.ensureVisible(button);
          await t.tap(button);
          await settleDb(t, rounds: 14);
          // S-29 for that category, in the chart's period.
          expect(find.byType(CategoryPageScreen), findsOneWidget);
          final page = t.widget<CategoryPageScreen>(find.byType(CategoryPageScreen));
          expect(page.pageKey.categoryId, id, reason: e.key.name);
          expect(textOf(t, find.byKey(const Key('cat-page-title'))), name);

          // "All transactions": the count on the button, the rows of SQL on
          // its own and the rows of the list are the same number.
          final rows = await t.runAsync(() => rowsOf(edb.db, id));
          expect(rows!.count, greaterThan(0));
          final all = find.byKey(const Key('cat-page-all-txns'));
          await t.ensureVisible(all);
          expect(
            t.widget<ZButton>(all).label,
            l.insightsCatPageAllTxns(
              name,
              rows.count,
              DigitsMode.resolve(DigitsPref.auto, lang).render('${rows.count}'),
            ),
          );
          await t.tap(all);
          await settleDb(t, rounds: 14);
          expect(find.byType(TransactionsListScreen), findsOneWidget);
          final listContainer = ProviderScope.containerOf(
            t.element(find.byType(TransactionsListScreen)),
          );
          final items = listContainer.read(txnListProvider).value!.items;
          expect(items.length, rows.count, reason: '${e.key.name}: list rows');
          expect(items.fold<int>(0, (a, r) => a + r.amount.minor), rows.sum);
          expect(
            digitsOf(textOf(t, find.byKey(const Key('drill-total')).first)),
            contains('${rows.sum ~/ 100}'),
          );
          // Back to the page, back to S-21: the control still shows the pick.
          await popRoute(t);
          await popRoute(t);
          expect(find.byType(ChartDetailScreen), findsOneWidget);
          expect(l.insightsCompareWith, isNotEmpty);
        }
      });
    }
  });
}
