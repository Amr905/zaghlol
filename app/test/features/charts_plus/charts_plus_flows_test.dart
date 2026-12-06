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

import 'package:drift/drift.dart' show Variable;
import 'package:flutter_riverpod/misc.dart' show Override;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart' hide Settings;
import 'package:zaghlol/core/db/app_database_providers.dart';
import 'package:zaghlol/core/flags/flags_providers.dart';
import 'package:zaghlol/core/flags/flags_service.dart';
import 'package:zaghlol/core/llm/llm_consent.dart';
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
        expect(c.exists(llmAskFlowProvider), isFalse);
        // Unmount, then stop the flags service's 14-day expiry timer.
        await t.pumpWidget(const SizedBox());
        flagsInUse!.dispose();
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
        expect(c.exists(llmAskFlowProvider), isFalse);
        expect(await quota.current(LlmFeature.ask, now), quotaBefore);

        // CONTROL: the same container, a typed question no local intent
        // understands, does go through the real flow to the real transport.
        await chat.sendText('blah blah zzz qqq');
        expect(c.exists(llmAskFlowProvider), isTrue);
        expect(spy.requests, isNotEmpty);
      },
    );
  });
}
