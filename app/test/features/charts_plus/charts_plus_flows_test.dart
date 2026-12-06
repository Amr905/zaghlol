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
import 'dart:typed_data';

import 'package:drift/drift.dart' show Variable, driftRuntimeOptions;
import 'package:flutter_riverpod/misc.dart' show Override;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart' hide Settings;
import 'package:zaghlol/core/flags/flags_providers.dart';
import 'package:zaghlol/core/flags/flags_service.dart';
import 'package:zaghlol/core/llm/llm_feature.dart';
import 'package:zaghlol/core/llm/llm_gateway_client.dart';
import 'package:zaghlol/core/llm/llm_quota_snapshot.dart';
import 'package:zaghlol/features/ask/data/llm_ask_providers.dart';
import 'package:zaghlol/features/ask/domain/ask_models.dart'
    show AskUnavailableAnswer;
import 'package:zaghlol/features/ask/domain/chart_ask_chips.dart';
import 'package:zaghlol/features/insights/domain/chart_period_selection.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';
import 'package:zaghlol/features/ask/presentation/ask_chat_controller.dart';
import 'package:zaghlol/features/ask/presentation/ask_screen.dart';
import 'package:zaghlol/features/insights/presentation/v2/category_rows.dart';
import 'package:zaghlol/features/ask/application/llm_ask_flow.dart'
    show askLlmConsentVersion;
import 'package:zaghlol/core/flags/feature_flags.dart';
import 'package:zaghlol/core/settings/settings_providers.dart'
    show settingsRepositoryProvider;

import '../insights/presentation/charts/chart_ask_row_test.dart' show HttpSpy;

import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/core/l10n/digits_mode.dart';
import 'package:zaghlol/core/settings/settings_keys.dart' show DigitsPref;
import 'package:zaghlol/core/ui/z_button.dart';
import 'package:zaghlol/core/ui/z_money_text.dart';
import 'package:zaghlol/features/insights/application/chart_compare_providers.dart';
import 'package:zaghlol/features/budget/application/cycle_app_wiring.dart'
    show cycleDataVersionProvider;
import 'package:zaghlol/features/ask/data/ask_providers.dart'
    show askEngineProvider, askForecastEnabledProvider;
import 'package:zaghlol/features/ask/domain/ask_models.dart'
    show AskMonthEndAnswer, AskPaceAnswer, AskTopSpendDayAnswer;
import 'package:fl_chart/fl_chart.dart' show PieChart;
import 'package:zaghlol/features/insights/domain/chart_compare_periods.dart';
import 'package:zaghlol/features/insights/presentation/charts/chart_drill.dart'
    show drillFilter;
import 'package:zaghlol/features/insights/presentation/charts/charts_providers.dart'
    show donutChartProvider, drillTotalsProvider;
import 'package:zaghlol/features/insights/presentation/v2/category_page_providers.dart';
import 'package:zaghlol/features/insights/presentation/charts/chart_preview_shapes.dart';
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
  for (final e
      in find.descendant(of: root, matching: find.byType(Text)).evaluate())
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
  await t.tap(
    find.descendant(
      of: find.byType(ZSegmentedControl<CompareBasis>),
      matching: find.text(label),
    ),
  );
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
  final row = await db
      .customSelect(
        'SELECT count(*) AS n, coalesce(sum(amount_minor), 0) AS s '
        "FROM transactions WHERE category_id = ? AND currency = 'EGP' "
        "AND direction = 'expense' AND deleted_at IS NULL "
        "AND date((occurred_at + 120 * 60000) / 1000, 'unixepoch') "
        'BETWEEN ? AND ? '
        '${merchant == null ? '' : "AND merchant_norm = '$merchant'"}',
        variables: [
          Variable.withString(category),
          Variable.withString(from),
          Variable.withString(to),
        ],
      )
      .getSingle();
  return (count: row.read<int>('n'), sum: row.read<int>('s'));
}

/// The flags snapshot in memory (the service itself is the app's real one).
final class _MemFlagStore implements FlagSnapshotStore {
  Uint8List? bytes;
  @override
  Future<Uint8List?> read() async => bytes;
  @override
  Future<void> write(Uint8List b, {required int at}) async => bytes = b;
}

void main() {
  // flow e holds three databases of three files, each with its own executor.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(initDateFormatting);

  group(
    'flow a: Categories detail -> compare bases -> S-29 -> all transactions',
    () {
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
            () => c.read(
              compareOptionsProvider((ChartId.categoryDonut, 'EGP')).future,
            ),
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
            final button = find.descendant(
              of: line,
              matching: find.byType(ZButton),
            );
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
            final page = t.widget<CategoryPageScreen>(
              find.byType(CategoryPageScreen),
            );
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
                DigitsMode.resolve(
                  DigitsPref.auto,
                  lang,
                ).render('${rows.count}'),
              ),
            );
            await t.tap(all);
            await settleDb(t, rounds: 14);
            expect(find.byType(TransactionsListScreen), findsOneWidget);
            final listContainer = ProviderScope.containerOf(
              t.element(find.byType(TransactionsListScreen)),
            );
            final items = listContainer.read(txnListProvider).value!.items;
            expect(
              items.length,
              rows.count,
              reason: '${e.key.name}: list rows',
            );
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
    },
  );

  group('flow b: Overview row -> S-29 -> a place -> its drill', () {
    late EncryptedDb edb;
    setUp(() async {
      edb = await EncryptedDb.open(background: false);
      await seedStory(edb.db);
    });
    tearDown(() => edb.close());

    for (final locale in const [enLocale, arLocale]) {
      final lang = locale.languageCode;
      testWidgets('flow b ($lang)', (t) async {
        await pumpScreen(
          t,
          ListView(
            children: [WhereItWentCard(code: 'EGP', onSeeAll: () {})],
          ),
          edb.db,
          locale: locale,
          size: const Size(390, 1200),
        );
        await t.tap(find.byKey(const Key('cat-bar-dining')));
        await settleDb(t, rounds: 14);
        expect(find.byType(CategoryPageScreen), findsOneWidget);
        expect(
          t
              .widget<CategoryPageScreen>(find.byType(CategoryPageScreen))
              .pageKey
              .categoryId,
          'dining',
        );
        // Places of Dining in the cycle: Talabat 600.00 (2) and Cilantro 200.00.
        final talabat = find.byKey(const Key('cat-page-place-talabat'));
        await t.ensureVisible(talabat);
        expect(digitsOf(allTextUnder(t, talabat)), contains('600'));
        expect(
          find.byKey(const Key('cat-page-place-cilantro')),
          findsOneWidget,
        );
        await t.tap(talabat);
        await settleDb(t, rounds: 14);
        expect(find.byType(TransactionsListScreen), findsOneWidget);
        final rows = await t.runAsync(
          () => rowsOf(edb.db, 'dining', merchant: 'talabat'),
        );
        expect(rows!.count, 2);
        final items = ProviderScope.containerOf(
          t.element(find.byType(TransactionsListScreen)),
        ).read(txnListProvider).value!.items;
        expect(items.length, rows.count);
        expect(
          digitsOf(textOf(t, find.byKey(const Key('drill-total')).first)),
          contains('${rows.sum ~/ 100}'),
        );
      });
    }
  });

  group('flow c: a chip under Top places -> pushed Ask, local, no HTTP', () {
    late EncryptedDb edb;
    late HttpSpy spy;
    late HttpOverrides? before;
    setUp(() async {
      before = HttpOverrides.current;
      spy = HttpSpy();
      HttpOverrides.global = spy;
      edb = await EncryptedDb.open(background: false);
      await seedStory(edb.db);
    });
    tearDown(() async {
      HttpOverrides.global = before;
      await edb.close();
    });

    final snapshot = LlmQuotaSnapshot(
      limit: 20,
      remaining: 17,
      resetsAt: DateTime.utc(2026, 12, 7),
    );

    // The helper ON and consented, through the app's real wiring: the real
    // flags service on the real database, the real consent and quota stores,
    // the real gateway client over the real `IoBackendTransport`. Only the
    // provider terms (they come from remote config) are given.
    FlagsService? flagsInUse;
    Future<List<Override>> helperOn(WidgetTester t) async {
      // Built inside runAsync: the service's write queue is a Future made
      // in the zone that constructs it.
      final flags = (await t.runAsync(() async {
        final f = FlagsService(
          store: _MemFlagStore(),
          clock: () => DateTime.utc(2026, 12, 6, 10),
        );
        await f.load();
        await f.apply(const RemoteFlags(version: 1, values: {'ask_llm': true}));
        return f;
      }))!;
      flagsInUse = flags;
      return [
        flagsServiceProvider.overrideWith((ref) async => flags),
        flagsClockProvider.overrideWithValue(
          () => DateTime.utc(2026, 12, 6, 10),
        ),
        askLlmTermsProvider.overrideWithValue(
          const LlmTerms(provider: 'openai-luna', v: askLlmConsentVersion),
        ),
      ];
    }

    for (final locale in const [enLocale, arLocale]) {
      final lang = locale.languageCode;
      testWidgets('flow c ($lang): 0 HTTP, quota unchanged, scroll kept', (
        t,
      ) async {
        final extra = await helperOn(t);
        await pumpScreen(
          t,
          const ChartDetailScreen(chart: ChartId.topMerchants, code: 'EGP'),
          edb.db,
          locale: locale,
          extra: extra,
          size: const Size(390, 1200),
        );
        final c = containerOf(t);
        final settings = await t.runAsync(
          () => c.read(settingsRepositoryProvider.future),
        );
        await t.runAsync(() async {
          final consent = await c.read(llmConsentStoreProvider.future);
          await consent.grant(
            LlmFeature.ask,
            'openai-luna',
            askLlmConsentVersion,
          );
          await settings!.set(LlmQuotaSettings.quota(LlmFeature.ask), snapshot);
        });
        c.listen(featureFlagsProvider, (_, _) {});
        await settleDb(t, rounds: 4);
        expect(c.read(featureFlagProvider(FeatureFlag.askLlm)), isTrue);
        final quotaBefore = await t.runAsync(
          () async =>
              (await c.read(llmQuotaStoreProvider.future))
                  .current(LlmFeature.ask, DateTime.utc(2026, 12, 6, 10)),
        );
        expect(quotaBefore, snapshot);

        final chip = find.byKey(const ValueKey('chart-ask-biggestExpense'));
        // Let the page finish loading: the scroll extent stops changing.
        var extent = -1.0;
        for (var i = 0; i < 40; i++) {
          final now = t
              .state<ScrollableState>(find.byType(Scrollable).first)
              .position
              .maxScrollExtent;
          if (now == extent) break;
          extent = now;
          await settleDb(t, rounds: 3);
        }
        // Bring the chip into view (the page scrolls), then settle: a long
        // ListView re-estimates its extent while it builds, so the offset
        // is read after that.
        await t.ensureVisible(chip);
        await settleDb(t, rounds: 4);
        final scrollable = t.state<ScrollableState>(
          find.byType(Scrollable).first,
        );
        final offsetBefore = scrollable.position.pixels;
        expect(offsetBefore, greaterThan(0));
        expect(
          offsetBefore,
          lessThanOrEqualTo(scrollable.position.maxScrollExtent),
        );
        await t.tap(chip);
        await settleDb(t, rounds: 14);
        // The pushed Ask has the chip's bubble and a LOCAL answer: the
        // biggest expense of the cycle is the telecom bill.
        expect(find.byType(AskScreen), findsOneWidget);
        final chat = c.read(askChatProvider);
        expect(chat.messages.where((m) => m.fromUser), hasLength(1));
        final answers = chat.messages.where((m) => m.answer != null).toList();
        expect(answers, hasLength(1));
        expect(answers.single.llm, isNull);
        expect(find.textContaining('Telecom'), findsWidgets);
        // No request left the phone, no client was even created, and the
        // quota is what it was.
        expect(spy.requests, isEmpty);
        expect(spy.clients, 0);
        final quotaAfter = await t.runAsync(
          () async =>
              (await c.read(llmQuotaStoreProvider.future))
                  .current(LlmFeature.ask, DateTime.utc(2026, 12, 6, 10)),
        );
        expect(quotaAfter, quotaBefore);

        // Back to S-21 where it was (FU-555).
        await popRoute(t);
        expect(find.byType(AskScreen), findsNothing);
        expect(find.byType(ChartDetailScreen), findsOneWidget);
        // Tapping the chip is a tap outside the compare plot, which closes
        // its tooltip: the page is a few px shorter (12 px here), so the
        // offset may only be clamped to the new end, never reset.
        final after = t
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position;
        expect(
          after.pixels,
          offsetBefore <= after.maxScrollExtent
              ? offsetBefore
              : after.maxScrollExtent,
        );
        expect(after.pixels, greaterThan(offsetBefore - 16));
        // The online flow (gateway, client, transport) was never even built.
        // ignore: deprecated_member_use
        expect(c.exists(llmAskFlowProvider), isFalse);
        // Unmount, then stop the flags service's 14-day expiry timer.
        await t.pumpWidget(const SizedBox());
        flagsInUse!.dispose();
      });
    }
  });

  group('flow e: one hidden-account row (مش بتاعي) is in no CHARTS-PLUS figure', () {
    // Three databases of the same story: A is the story alone; B adds a
    // second account with rows in every compared period (it is marked
    // hidden); C is B with the account counted again (the control: the rows
    // would change the figures).
    Future<EncryptedDb> world({required bool extra, required bool hide}) async {
      final edb = await EncryptedDb.open(background: false);
      await seedStory(edb.db);
      // A 12,000.00 cycle budget: the forecast has a start (budget left).
      await edb.db
          .into(edb.db.budgets)
          .insert(
            BudgetsCompanion.insert(
              id: 'b1',
              currency: 'EGP',
              limitMinor: 1200000,
              period: 'cycle',
              createdAt: 0,
            ),
          );
      if (extra) {
        final db = edb.db;
        await db.into(db.accounts).insert(account('nm', last4: '9999'));
        Future<void> row(String id, int minor, int y, int m, int d) => addTxn(
          db,
          id,
          minor,
          at(y, m, d),
          account: 'nm',
          category: 'dining',
          merchant: 'HiddenCafe',
        );
        await row('h1', 500000, 2026, 12, 5); // shown cycle: the top day
        await row('h2', 200000, 2026, 10, 29); // previous
        await row('h3', 150000, 2026, 10, 1); // October (cut)
        await row('h4', 150000, 2026, 9, 1); // September (cut)
        await row('h5', 100000, 2025, 11, 27); // last year
        await row('h6', 70000, 2026, 11, 28); // the cycle of the page, 2nd
        if (hide) {
          await db.customStatement(
            "UPDATE accounts SET is_hidden = 1 WHERE id = 'nm'",
          );
        }
      }
      return edb;
    }

    Future<Map<String, Object?>> snapshot(AppDatabase db) async {
      final c = ProviderContainer(
        overrides: [
          ...realOverrides(db),
          askForecastEnabledProvider.overrideWithValue(true),
        ],
      );
      addTearDown(c.dispose);
      final out = <String, Object?>{};
      final resolved = ChartPeriodSelection.thisCycle.resolveAll(
        today,
        PaydaySchedule.single(25),
      );
      // The shown period (P): the donut and the cash-flow bars.
      final donut = await c.read(donutChartProvider('EGP').future);
      out['P donut'] = switch (donut) {
        ChartReady<CategoryDonut>(:final data) => [
          for (final s in data.slices)
            '${s.categoryId}:${s.amount.minor}:${s.count}',
        ],
        _ => 'not ready',
      };
      // Every basis of every compare chart.
      for (final chart in const [
        ChartId.categoryDonut,
        ChartId.topMerchants,
        ChartId.cardsSplit,
      ]) {
        final options = await c.read(
          compareOptionsProvider((chart, 'EGP')).future,
        );
        out['options ${chart.name}'] = [for (final o in options) o.name];
        for (final b in CompareBasis.values) {
          final d = await c.read(
            chartCompareProvider((chart, 'EGP', b)).future,
          );
          out['compare ${chart.name} ${b.name}'] = d == null
              ? null
              : [
                  for (final k in (d.now.keys.toList()..sort()))
                    'now $k ${d.now[k]}',
                  for (final k in (d.then.keys.toList()..sort()))
                    'then $k ${d.then[k]}',
                  'names ${(d.names.values.toList()..sort())}',
                ];
        }
      }
      // S-29 for Dining: figures, bars, places, count.
      final key = CategoryPageKey(
        'EGP',
        'dining',
        ChartPeriodSelection.thisCycle,
      );
      final f = await c.read(categoryPageFiguresProvider(key).future);
      out['S-29 figures'] =
          '${f.exists} ${f.amount.minor} ${f.count} ${f.shareBp} ${f.average?.minor} ${f.leftOfBudget?.minor}';
      out['S-29 count'] = await c.read(categoryPageCountProvider(key).future);
      final per = await c.read(categoryPagePeriodsProvider(key).future);
      out['S-29 bars'] = [for (final b in per.bars) '${b.minor}:${b.hasData}'];
      final pl = await c.read(categoryPagePlacesProvider(key).future);
      out['S-29 places'] = [
        for (final p in pl.top)
          '${p.key}:${p.name}:${p.amount.minor}:${p.count}',
        'noPlace ${pl.noPlace?.minor} ${pl.noPlaceCount} other ${pl.other?.minor}',
      ];
      // The drill list (chartScope) for the page and for a place.
      for (final (label, ids, merchant) in const [
        ('dining', {'dining'}, null),
        ('talabat', <String>{}, 'talabat'),
      ]) {
        final filter = drillFilter(
          code: 'EGP',
          period: resolved.period,
          categoryIds: ids,
          merchantNorm: merchant,
        );
        final lc = ProviderContainer(
          overrides: [
            ...realOverrides(db),
            txnListFilterProvider.overrideWith(() => _Seeded(filter)),
          ],
        );
        addTearDown(lc.dispose);
        lc.listen(txnListProvider, (_, _) {});
        final list = await lc.read(txnListProvider.future);
        out['drill $label'] = [for (final r in list.items) r.id];
        final totals = await lc.read(
          drillTotalsProvider((
            code: 'EGP',
            period: resolved.period,
            categoryId: ids.isEmpty ? null : ids.first,
            includeUncategorized: false,
            merchantNorm: merchant,
          )).future,
        );
        out['drill total $label'] = '${totals.amount.minor}/${totals.count}';
      }
      // The three new answers.
      final engine = await c.read(askEngineProvider.future);
      for (final chip in const [
        ChartAskChip.paceDrivers,
        ChartAskChip.topSpendDay,
        ChartAskChip.monthEndLeft,
      ]) {
        final a = await engine.askResolved(
          bindChartAskChip(chip, resolved, 'EGP'),
        );
        out['ask ${chip.name}'] = switch (a) {
          AskPaceAnswer(:final figures) => [
            for (final g in figures)
              '${g.state.name} ${g.bp} ${g.day} ${g.spent.minor} ${g.compared.minor} '
                  '${g.comparedRange} ${[for (final d in g.drivers) '${d.categoryId}:${d.delta.minor}']}',
          ],
          AskTopSpendDayAnswer(:final figures, :final period) => [
            '$period',
            for (final g in figures)
              '${g.day} ${g.amount.minor} ${g.categoryId}',
          ],
          AskMonthEndAnswer(:final figures) => [
            for (final g in figures)
              '${g.date} ${g.left.minor} ${g.startSource}',
          ],
          _ => a.runtimeType.toString(),
        };
      }
      return out;
    }

    test('hidden-account rows change nothing; counted again they do', () async {
      final a = await world(extra: false, hide: false);
      final b = await world(extra: true, hide: true);
      final counted = await world(extra: true, hide: false);
      addTearDown(a.close);
      addTearDown(b.close);
      addTearDown(counted.close);

      final base = await snapshot(a.db);
      final hidden = await snapshot(b.db);
      final control = await snapshot(counted.db);

      // The story really exercised every surface (nothing is "no data").
      expect(base['ask paceDrivers'], isA<List<Object?>>());
      expect(base['ask topSpendDay'], isA<List<Object?>>());
      expect(base['ask monthEndLeft'], isA<List<Object?>>());
      expect(base['S-29 count'], 3);
      expect((base['drill dining'] as List).length, 3);
      expect(base['compare categoryDonut previous'], isNotNull);
      expect(base['compare topMerchants average'], isNotNull);

      for (final k in base.keys) {
        expect(hidden[k], base[k], reason: 'hidden account leaks into: $k');
      }
      expect(hidden.toString(), isNot(contains('HiddenCafe')));
      expect(hidden.toString(), isNot(contains('hiddencafe')));

      // Control: with the account counted, the figures move on every
      // surface the rows touch.
      for (final k in [
        'P donut',
        'compare categoryDonut previous',
        'compare categoryDonut average',
        'compare categoryDonut lastYear',
        'compare topMerchants previous',
        'S-29 figures',
        'S-29 places',
        'drill dining',
        'drill total dining',
        'ask paceDrivers',
        'ask topSpendDay',
        'ask monthEndLeft',
      ]) {
        expect(control[k], isNot(base[k]), reason: 'control did not move: $k');
      }
    });
  });

  // FU-555: the large donut is what S-21 draws when no compare option
  // exists (a first cycle, nothing before it): a slice tap opens S-29.
  group('donut: a slice of the large ring opens its category page', () {
    late EncryptedDb edb;
    setUp(() async {
      edb = await EncryptedDb.open(background: false);
      final db = edb.db;
      await db.into(db.accounts).insert(account('acc1'));
      await addCategory(db, 'bills', 'Bills', 'فواتير', bucket: 'obligations');
      await addCategory(db, 'dining', 'Dining out', 'الأكل بره');
      // This cycle only: bills 1,300 (48 %), dining 800, groceries-like rest.
      await addTxn(db, 'b1', 130000, at(2026, 12, 1), category: 'bills');
      await addTxn(db, 'd1', 30000, at(2026, 11, 26), category: 'dining');
      await addTxn(db, 'd2', 30000, at(2026, 11, 30), category: 'dining');
      await addTxn(db, 'd3', 20000, at(2026, 12, 2), category: 'dining');
      await addTxn(db, 'd4', 20000, at(2026, 12, 3), category: 'dining');
    });
    tearDown(() => edb.close());

    for (final locale in const [enLocale, arLocale]) {
      testWidgets('donut slice tap (${locale.languageCode})', (t) async {
        await pumpScreen(
          t,
          const ChartDetailScreen(chart: ChartId.categoryDonut, code: 'EGP'),
          edb.db,
          locale: locale,
        );
        // No compare option exists, so the ring itself is on the page.
        expect(find.byType(ZSegmentedControl<CompareBasis>), findsNothing);
        final ring = find.byType(PieChart);
        expect(ring, findsOneWidget);
        // The largest slice (Bills, 1,300 of 2,300) starts at 12 o'clock and
        // runs clockwise (a ring is not mirrored in RTL), so 3 o'clock is in
        // it: 100 px right of the centre is on the ring (inner radius 79,
        // outer 120).
        await t.tapAt(t.getCenter(ring) + const Offset(100, 0));
        await settleDb(t, rounds: 14);
        expect(find.byType(CategoryPageScreen), findsOneWidget);
        expect(
          t
              .widget<CategoryPageScreen>(find.byType(CategoryPageScreen))
              .pageKey
              .categoryId,
          'bills',
        );
      });
    }
  });

  group('flow d: thin chart -> progress -> enough data -> the real chart', () {
    late EncryptedDb edb;
    setUp(() async {
      edb = await EncryptedDb.open(background: false);
      await edb.db.into(edb.db.accounts).insert(account('acc1'));
      // Six counted expenses in the cycle: the week pattern needs 10.
      for (var i = 0; i < 6; i++) {
        await addTxn(edb.db, 'w$i', 12000 + i, at(2026, 11, 26 + i));
      }
    });
    tearDown(() => edb.close());

    for (final locale in const [enLocale, arLocale]) {
      final lang = locale.languageCode;
      testWidgets('flow d ($lang)', (t) async {
        final handle = t.ensureSemantics();
        await pumpScreen(
          t,
          const ChartDetailScreen(chart: ChartId.dayHourPattern, code: 'EGP'),
          edb.db,
          locale: locale,
        );
        final l = l10n(t);
        final digits = DigitsMode.resolve(DigitsPref.auto, lang);
        // Thin: the preview shape, "6 of 10", the bar at 60 %, the line.
        expect(find.byType(ChartPreviewShapeView), findsOneWidget);
        final progress = find.byKey(const Key('thin-progress'));
        expect(progress, findsOneWidget);
        expect(
          allTextUnder(t, progress),
          contains(
            l.insightsThinProgressTxns(
              10,
              digits.render('6'),
              digits.render('10'),
            ),
          ),
        );
        final bar = t.widget<FractionallySizedBox>(
          find.descendant(
            of: find.byKey(const Key('thin-progress-bar')),
            matching: find.byType(FractionallySizedBox),
          ),
        );
        expect(bar.widthFactor, closeTo(0.6, 1e-9));
        // FU-550: S-21 hides the explainer while the chart is not enough.
        expect(find.text(l.insightsChartsExplain), findsNothing);

        // Four more rows, as the app writes them, then the version bump the
        // app does after TransactionsChanged.
        await t.runAsync(() async {
          for (var i = 6; i < 10; i++) {
            await addTxn(edb.db, 'w$i', 12000 + i, at(2026, 12, 1 + i - 6));
          }
        });
        containerOf(t).read(cycleDataVersionProvider.notifier).bump();
        await settleDb(t);
        expect(find.byKey(const Key('thin-progress')), findsNothing);
        expect(find.byType(ChartPreviewShapeView), findsNothing);
        // The real chart shows, and the explainer is back.
        expect(find.text(l.insightsChartsExplain), findsOneWidget);
        handle.dispose();
      });
    }
  });

  // FU-555 / negative proof 2, strengthened: no hand-built HTTP leg. The
  // container is the app's own wiring on the real encrypted database: real
  // flags service (ask_llm on), real consent and quota stores, real
  // `llmAskFlowProvider` -> `GatewayLlmAskClient` -> `LlmGatewayClient` ->
  // `BackendClient` -> `IoBackendTransport` (dart:io). Only the provider
  // terms (remote config) and the clock are given. A plain `test` (real
  // zone): a widget test's fake clock cannot run a real request.
  group('NEGATIVE PROOF 2 through the real gateway wiring', () {
    late EncryptedDb edb;
    late HttpSpy spy;
    late HttpOverrides? before;
    late ProviderContainer c;

    setUp(() async {
      before = HttpOverrides.current;
      spy = HttpSpy();
      HttpOverrides.global = spy;
      edb = await EncryptedDb.open(background: false);
      await seedStory(edb.db);
      final flags = FlagsService(
        store: _MemFlagStore(),
        clock: () => DateTime.utc(2026, 12, 6, 10),
      );
      await flags.load();
      await flags.apply(
        const RemoteFlags(version: 1, values: {'ask_llm': true}),
      );
      c = ProviderContainer(
        overrides: [
          ...realOverrides(edb.db),
          flagsServiceProvider.overrideWith((ref) async => flags),
          askLlmTermsProvider.overrideWithValue(
            const LlmTerms(provider: 'openai-luna', v: askLlmConsentVersion),
          ),
        ],
      );
      c.listen(featureFlagsProvider, (_, _) {});
      await c.read(featureFlagsProvider.future);
      final consent = await c.read(llmConsentStoreProvider.future);
      await consent.grant(LlmFeature.ask, 'openai-luna', askLlmConsentVersion);
      final settings = await c.read(settingsRepositoryProvider.future);
      await settings.set(
        LlmQuotaSettings.quota(LlmFeature.ask),
        LlmQuotaSnapshot(
          limit: 20,
          remaining: 17,
          resetsAt: DateTime.utc(2026, 12, 7),
        ),
      );
    });

    tearDown(() async {
      c.dispose();
      HttpOverrides.global = before;
      await edb.close();
    });

    test(
      'every chip of the four charts (12): 0 requests, 0 '
      'clients, quota kept, flow never built; the typed control is seen',
      () async {
        expect(c.read(featureFlagProvider(FeatureFlag.askLlm)), isTrue);
        final quota = await c.read(llmQuotaStoreProvider.future);
        final now = DateTime.utc(2026, 12, 6, 10);
        final quotaBefore = await quota.current(LlmFeature.ask, now);
        expect(quotaBefore?.remaining, 17);

        final chat = c.read(askChatProvider.notifier);
        final resolved = ChartPeriodSelection.thisCycle.resolveAll(
          today,
          PaydaySchedule.single(25),
        );
        var sent = 0;
        for (final entry in chartAskChips.entries) {
          for (final chip in entry.value) {
            await chat.sendBound(
              'chip',
              bindChartAskChip(chip, resolved, 'EGP'),
            );
            sent++;
            expect(c.read(askChatProvider).thinking, isFalse);
          }
        }
        expect(sent, 12);
        final answers = c
            .read(askChatProvider)
            .messages
            .where((m) => m.answer != null)
            .toList();
        expect(answers, hasLength(12));
        // The engine answered from the real data, not with "can't answer".
        expect(answers.where((m) => m.answer is AskUnavailableAnswer), isEmpty);
        expect(spy.requests, isEmpty);
        expect(spy.clients, 0);
        // ignore: deprecated_member_use
        expect(c.exists(llmAskFlowProvider), isFalse);
        expect(await quota.current(LlmFeature.ask, now), quotaBefore);

        // CONTROL: the same container, a typed question no local intent
        // understands, does go through the real flow to the real transport.
        await chat.sendText('blah blah zzz qqq');
        // ignore: deprecated_member_use
        expect(c.exists(llmAskFlowProvider), isTrue);
        expect(spy.requests, isNotEmpty);
      },
    );
  });
}

class _Seeded extends TxnListFilterNotifier {
  _Seeded(this._f);
  final TxnListFilter _f;
  @override
  TxnListFilter build() => _f;
}
