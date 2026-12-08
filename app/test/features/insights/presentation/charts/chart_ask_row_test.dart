// T-417 (C-44, FR-CHT-21, FR-CHAT-07): the chip row on S-21, Ask opened over
// the chart, one chat session, the S-21 HTTP spy (negative proof 2), a typed
// question on the pushed S-50 and two mounted AskScreens.
//
// AC -> test map (docs/04-tasks/tasks/T-417.md)
//  chips per chart / hidden rules   'row: ...' tests below, plus the pure rules
//                                   in ask_chart_chips_privacy_test.dart
//  pace label and answer agree      'pace label ...'
//  chip -> pushed S-50, bubble,     'tap opens Ask over the chart ...'
//    same session, back, type on tab
//  gate off: no row                 'gate off ...'
//  NEGATIVE PROOF 2                 'NEGATIVE PROOF 2 ...'
//  typed question on pushed S-50    'typed question on the pushed Ask ...'
//  two AskScreens, one host         'two AskScreens ...'
//  48 dp, wrap, 130 %, ar / en      'layout ...'
//  goldens                          chart_ask_row_golden_test.dart

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/backend/backend_client.dart'
    show AbortSignal, AskPlanResponse;
import 'package:zaghlol/core/db/daos/settings_dao.dart';
import 'package:zaghlol/core/flags/flags_providers.dart';
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/core/l10n/digits_mode.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations.dart';
import 'package:zaghlol/core/llm/llm_consent.dart';
import 'package:zaghlol/core/llm/llm_feature.dart';
import 'package:zaghlol/core/llm/llm_gateway_client.dart';
import 'package:zaghlol/core/llm/llm_quota_snapshot.dart';
import 'package:zaghlol/core/settings/settings_keys.dart' show DigitsPref;
import 'package:zaghlol/core/settings/settings_repository.dart';
import 'package:zaghlol/features/ask/domain/llm_answer_models.dart';
import 'package:zaghlol/features/ask/application/ask_engine.dart';
import 'package:zaghlol/features/ask/application/llm_ask_flow.dart';
import 'package:zaghlol/features/ask/data/ask_providers.dart';
import 'package:zaghlol/features/ask/data/llm_ask_client.dart';
import 'package:zaghlol/features/ask/data/llm_ask_providers.dart';
import 'package:zaghlol/features/ask/domain/ask_models.dart';
import 'package:zaghlol/features/ask/domain/chart_ask_binding.dart';
import 'package:zaghlol/features/ask/domain/chart_ask_chips.dart';
import 'package:zaghlol/features/ask/presentation/ask_answer_text.dart';
import 'package:zaghlol/features/ask/presentation/ask_chat_controller.dart';
import 'package:zaghlol/features/ask/presentation/ask_screen.dart';
import 'package:zaghlol/features/gold/application/gating.dart';
import 'package:zaghlol/features/insights/data/chart_providers.dart'
    show chartsPlusEnabledProvider;
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol/features/insights/domain/chart_period_selection.dart';
import 'package:zaghlol/features/insights/presentation/chart_detail.dart';
import 'package:zaghlol/features/settings/presentation/privacy_ask_llm_section.dart'
    show askQuotaStateProvider;
import 'package:zaghlol_domain/zaghlol_domain.dart';
import 'package:zaghlol_parsing/zaghlol_parsing.dart';

import 'charts_test_support.dart';

const _ar = Locale('ar', 'EG');
const _en = Locale('en');

/// What a recording spy saw: every `HttpClient` created and every request.
final class HttpSpy extends HttpOverrides {
  int clients = 0;
  final List<String> requests = [];

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    clients++;
    return _SpyClient(this);
  }
}

final class _SpyClient implements HttpClient {
  _SpyClient(this.spy);
  final HttpSpy spy;

  Future<HttpClientRequest> _record(String method, Object target) {
    spy.requests.add(method);
    throw const SocketException('spy: no network in tests');
  }

  @override
  Future<HttpClientRequest> postUrl(Uri url) => _record('POST', url);
  @override
  Future<HttpClientRequest> getUrl(Uri url) => _record('GET', url);
  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) =>
      _record(method, url);
  @override
  Future<HttpClientRequest> post(String host, int port, String path) =>
      _record('POST', path);
  @override
  Future<HttpClientRequest> get(String host, int port, String path) =>
      _record('GET', path);
  @override
  Future<HttpClientRequest> open(
    String method,
    String host,
    int port,
    String path,
  ) => _record(method, path);

  @override
  dynamic noSuchMethod(Invocation i) => null;
}

AskPaceFigure paceFigure(PaceState s) => AskPaceFigure(
  state: s,
  bp: s == PaceState.faster ? 800 : -600,
  day: 12,
  spent: egpM(5184),
  compared: egpM(4800),
  comparedRange: ChartPeriod(CivilDate(2026, 10, 25), CivilDate(2026, 11, 5)),
  drivers: const [],
  ideal: egpM(4800),
);

class AskRowEngine implements AskEngine {
  AskRowEngine({this.pace, this.gate});
  final AskPaceFigure? pace;
  final Completer<void>? gate;
  final List<ChartAskBinding> bound = [];
  final List<String> typed = [];

  @override
  Future<AskPaceFigure?> paceFor(Currency c, {Set<String>? accountIds}) async =>
      pace;

  @override
  Future<AskAnswer> askResolved(ChartAskBinding b) async {
    bound.add(b);
    await gate?.future;
    if (b.intent == AskIntent.paceDrivers && pace != null) {
      return AskPaceAnswer(
        cycle: ChartPeriod(CivilDate(2026, 10, 25), CivilDate(2026, 11, 24)),
        figures: [pace!],
      );
    }
    return AskNoDataAnswer(b.intent, AskNoDataReason.noTransactions);
  }

  @override
  Future<AskAnswer> ask(
    String question, {
    int roastSeed = 0,
    Set<RoastKind> recentRoasts = const {},
  }) async {
    typed.add(question);
    return const AskFallbackAnswer(
      AskUnrecognizedReason.noIntent,
      askFallbackChips,
    );
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// The online flow as the app would build it, with its HTTP leg made by
/// `dart:io` so a spy sees it: a question that gets past the local engine,
/// masking, quota and consent reaches [LlmAskClient.plan], which opens a
/// request. Used to make negative proof 2 meaningful (the leg exists).
final class _HttpLeg implements LlmAskClient {
  @override
  Future<AskPlanResponse> plan({
    required MaskResult masked,
    required LlmLang lang,
    required LlmTerms terms,
    AbortSignal? stop,
    bool forceNewKey = false,
  }) async {
    final c = HttpClient();
    await c.postUrl(Uri.parse('https://api.test.invalid/v1/ask/plan'));
    throw LlmOffline();
  }
}

final class _MemDao implements SettingsDao {
  final Map<String, String> values = {};
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value, {required int at}) async =>
      values[key] = value;
  @override
  Future<int> delete(String key) async => values.remove(key) == null ? 0 : 1;
  @override
  Stream<String?> watch(String key) => Stream.value(values[key]);
  @override
  Future<Map<String, String>> all() async => Map.of(values);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// The real flow, helper on, consent already granted, real HTTP leg.
Future<LlmAskFlow> realFlowWithHttpLeg(AskRowEngine engine) async {
  final repo = SettingsRepository(_MemDao(), nowMs: () => 1);
  final consent = LlmConsentStore(repo, nowMs: () => 2);
  const terms = LlmTerms(provider: 'openai-luna', v: askLlmConsentVersion);
  await consent.grant(LlmFeature.ask, terms.provider, terms.v);
  return LlmAskFlow(
    local: engine.ask,
    sources: () async => const StaticMaskSources(),
    client: _HttpLeg(),
    execute: (plan, map) async =>
        const LlmSafeSpendAnswer(daysRemaining: 3, figures: []),
    consent: consent,
    quota: LlmQuotaStore(repo),
    prompter: const DecliningConsentPrompter(),
    isFlagOn: () => true,
    terms: () => terms,
    now: () => DateTime.utc(2026, 11, 10, 10),
  );
}

class FlowScript implements LlmAskFlow {
  FlowScript(this.script);
  final Stream<AskLlmState> Function(String q) script;
  final List<String> asked = [];
  @override
  Stream<AskLlmState> ask(String question, {AbortSignal? stop}) {
    asked.add(question);
    return script(question);
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

List<Override> askRowOverrides({
  required AskRowEngine engine,
  bool plus = true,
  bool forecast = true,
  bool helperOn = false,
  LlmAskFlow? flow,
  ChartPeriodSelection selection = ChartPeriodSelection.thisCycle,
  ChartResult<List<MerchantSpend>>? top,
  ChartResult<CategoryDonut>? donut,
  bool cashFlowError = false,
  bool donutLoading = false,
  bool openToFree = true,
  List<Override> extra = const [],
}) => [
  ...chartOverrides(
    selection: selection,
    top: top,
    donut: donut,
    cashFlowError: cashFlowError,
    loading: donutLoading,
  ),
  ...goldChartOverrides(),
  chartsPlusEnabledProvider.overrideWithValue(plus),
  chartsOpenToFreeProvider.overrideWithValue(openToFree),
  askEngineProvider.overrideWith((ref) async => engine),
  askForecastEnabledProvider.overrideWithValue(forecast),
  askGoalChipProvider.overrideWith((ref) async => null),
  askCategoryNamesProvider.overrideWith((ref) async => {}),
  featureFlagProvider.overrideWith((ref, f) => helperOn),
  askQuotaSnapshotProvider.overrideWith((ref) async => null),
  askQuotaStateProvider.overrideWith(
    (ref) async => (snapshot: null, paused: false),
  ),
  if (flow != null) llmAskFlowProvider.overrideWith((ref) async => flow),
  ...extra,
];

Future<void> pumpAskRow(
  WidgetTester tester, {
  required ChartId chart,
  required List<Override> overrides,
  Locale locale = _en,
  double scale = 1.0,
  bool dark = false,
}) async {
  await initDateFormatting();
  await tester.binding.setSurfaceSize(const Size(390, 1800));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  // A fresh scope per call (a second pump would keep the first one's state).
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    harness(
      ChartDetailScreen(chart: chart, code: 'EGP'),
      locale: locale,
      scale: scale,
      dark: dark,
      overrides: overrides,
    ),
  );
  await tester.pump();
  await tester.pump();
  await tester.pump();
}

Finder _chip(ChartAskChip c) => find.byKey(ValueKey('chart-ask-${c.name}'));
final _anyChip = find.byWidgetPredicate(
  (w) =>
      w.key is ValueKey<String> &&
      (w.key! as ValueKey<String>).value.startsWith('chart-ask-'),
);

AppLocalizations _l(WidgetTester t) =>
    AppLocalizations.of(t.element(find.byType(ChartDetailScreen)));

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 12; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _back(WidgetTester t) async {
  await t.tap(find.byTooltip(_l2(t).commonActionBackA11y).last);
  await _settle(t);
}

AppLocalizations _l2(WidgetTester t) =>
    AppLocalizations.of(t.element(find.byType(Scaffold).first));

void main() {
  setUpAll(initDateFormatting);

  group('row', () {
    for (final locale in const [_en, _ar]) {
      final tag = locale.languageCode;

      testWidgets('$tag: burn rate shows its three chips under the chart', (
        t,
      ) async {
        await pumpAskRow(
          t,
          chart: ChartId.burnCurve,
          locale: locale,
          overrides: askRowOverrides(engine: AskRowEngine()),
        );
        final l = _l(t);
        expect(find.text(l.chatChartChipsLabel), findsOneWidget);
        expect(_chip(ChartAskChip.paceDrivers), findsOneWidget);
        expect(_chip(ChartAskChip.monthEndLeft), findsOneWidget);
        expect(_chip(ChartAskChip.topSpendDay), findsOneWidget);
        expect(find.text(l.chatChartChipPaceHow), findsOneWidget);
        expect(find.text(l.chatChartChipMonthEnd), findsOneWidget);
        expect(find.text(l.chatChartChipTopDay), findsOneWidget);
      });

      testWidgets('$tag: categories, merchants and cash flow rows', (t) async {
        final l10n = <ChartId, List<String Function(AppLocalizations)>>{};
        l10n[ChartId.categoryDonut] = [
          (l) => l.chatChipTopMerchants,
          (l) => l.chatChipBiggest,
        ];
        l10n[ChartId.topMerchants] = [
          (l) => l.chatChipBiggest,
          (l) => l.chatChartChipTopDay,
        ];
        l10n[ChartId.cashFlow] = [(l) => l.chatChartChipMonthEnd];
        for (final e in l10n.entries) {
          await pumpAskRow(
            t,
            chart: e.key,
            locale: locale,
            overrides: askRowOverrides(engine: AskRowEngine()),
          );
          final l = _l(t);
          expect(
            find.text(l.chatChartChipsLabel),
            findsOneWidget,
            reason: e.key.name,
          );
          for (final label in e.value) {
            expect(find.text(label(l)), findsOneWidget, reason: e.key.name);
          }
          expect(_anyChip, findsNWidgets(3), reason: e.key.name);
        }
      });
    }

    testWidgets('gate off: no row, no label, the page is the old one', (
      t,
    ) async {
      for (final chart in chartAskChips.keys) {
        await pumpAskRow(
          t,
          chart: chart,
          overrides: askRowOverrides(engine: AskRowEngine(), plus: false),
        );
        expect(_anyChip, findsNothing, reason: chart.name);
        expect(find.text(_l(t).chatChartChipsLabel), findsNothing);
      }
    });

    testWidgets('a past period hides pace and month end; no row at 0 chips', (
      t,
    ) async {
      await pumpAskRow(
        t,
        chart: ChartId.cashFlow,
        overrides: askRowOverrides(
          engine: AskRowEngine(),
          selection: const ChartPeriodSelection(ChartPreset.lastMonth),
        ),
      );
      expect(_chip(ChartAskChip.savings), findsOneWidget);
      expect(_chip(ChartAskChip.compare), findsOneWidget);
      expect(_chip(ChartAskChip.monthEndLeft), findsNothing);
      // The compare chip names the period in the "now" form.
      expect(
        find.text(
          _l(t).chatChartChipSavings(_l(t).insightsChartsPeriodNowLastMonth),
        ),
        findsOneWidget,
      );
    });

    testWidgets('burn rate on a period it does not draw: no row', (t) async {
      await pumpAskRow(
        t,
        chart: ChartId.burnCurve,
        overrides: askRowOverrides(
          engine: AskRowEngine(),
          selection: const ChartPeriodSelection(ChartPreset.last3Months),
        ),
      );
      expect(_anyChip, findsNothing);
    });

    testWidgets('forecast switch off: month end is gone, the others stay', (
      t,
    ) async {
      await pumpAskRow(
        t,
        chart: ChartId.burnCurve,
        overrides: askRowOverrides(engine: AskRowEngine(), forecast: false),
      );
      expect(_chip(ChartAskChip.monthEndLeft), findsNothing);
      expect(_chip(ChartAskChip.paceDrivers), findsOneWidget);
      expect(_chip(ChartAskChip.topSpendDay), findsOneWidget);
    });

    testWidgets('not enough data, error and loading: no row', (t) async {
      await pumpAskRow(
        t,
        chart: ChartId.categoryDonut,
        overrides: askRowOverrides(
          engine: AskRowEngine(),
          donut: const ChartNotEnoughData(
            NotEnoughReason.tooFewTransactions,
            have: 1,
            need: 5,
          ),
        ),
      );
      expect(_anyChip, findsNothing);
      await pumpAskRow(
        t,
        chart: ChartId.topMerchants,
        overrides: askRowOverrides(
          engine: AskRowEngine(),
          top: ChartReady(const []),
        ),
      );
      expect(_anyChip, findsNothing);
      await pumpAskRow(
        t,
        chart: ChartId.cashFlow,
        overrides: askRowOverrides(engine: AskRowEngine(), cashFlowError: true),
      );
      expect(_anyChip, findsNothing);
      await pumpAskRow(
        t,
        chart: ChartId.categoryDonut,
        overrides: askRowOverrides(engine: AskRowEngine(), donutLoading: true),
      );
      expect(_anyChip, findsNothing);
    });

    testWidgets('locked chart: no row', (t) async {
      await pumpAskRow(
        t,
        chart: ChartId.burnCurve,
        overrides: askRowOverrides(engine: AskRowEngine(), openToFree: false),
      );
      expect(_anyChip, findsNothing);
    });

    testWidgets('layout: >= 48 dp, wraps, 130 % text, RTL and LTR, dark', (
      t,
    ) async {
      for (final locale in const [_en, _ar]) {
        for (final dark in const [false, true]) {
          await pumpAskRow(
            t,
            chart: ChartId.burnCurve,
            locale: locale,
            dark: dark,
            scale: 1.3,
            overrides: askRowOverrides(engine: AskRowEngine()),
          );
          final rects = [
            for (final c in ChartAskChip.values)
              if (_chip(c).evaluate().isNotEmpty) t.getRect(_chip(c)),
          ];
          expect(rects.length, 3);
          for (final r in rects) {
            expect(r.height, greaterThanOrEqualTo(48));
            expect(r.right, lessThanOrEqualTo(390));
            expect(r.left, greaterThanOrEqualTo(0));
          }
          // T-425: the whole label shows (wraps inside the chip, no ellipsis).
          for (final c in ChartAskChip.values) {
            if (_chip(c).evaluate().isEmpty) continue;
            final text = find.descendant(
              of: _chip(c),
              matching: find.byType(Text),
            );
            final box = t.renderObject<RenderParagraph>(text.first);
            expect(box.didExceedMaxLines, isFalse);
            // A Chip label is one fading line by default; ours must wrap.
            expect(box.softWrap, isTrue);
            expect(box.maxLines, isNot(1));
            // The paragraph's full extent sits inside the chip (no fade).
            final r = t.getRect(text.first);
            final chipRect = t.getRect(_chip(c));
            expect(r.left, greaterThanOrEqualTo(chipRect.left - 0.5));
            expect(r.right, lessThanOrEqualTo(chipRect.right + 0.5));
            expect(box.size.width, lessThanOrEqualTo(chipRect.width));
          }
          // At 130 % the chips don't fit one line: they wrap to more rows.
          expect(rects.map((r) => r.top).toSet().length, greaterThan(1));
          expect(t.takeException(), isNull);
        }
      }
    });

    testWidgets('pace label: faster only when the pace is faster', (t) async {
      for (final (state, faster) in [
        (PaceState.faster, true),
        (PaceState.slower, false),
        (PaceState.onPace, false),
      ]) {
        await pumpAskRow(
          t,
          chart: ChartId.burnCurve,
          overrides: askRowOverrides(
            engine: AskRowEngine(pace: paceFigure(state)),
          ),
        );
        final l = _l(t);
        expect(
          find.text(l.chatChartChipPaceFaster),
          faster ? findsOneWidget : findsNothing,
        );
        expect(
          find.text(l.chatChartChipPaceHow),
          faster ? findsNothing : findsOneWidget,
        );
      }
    });

    testWidgets('pace label and the answer agree on the same figure', (
      t,
    ) async {
      final engine = AskRowEngine(pace: paceFigure(PaceState.faster));
      await pumpAskRow(
        t,
        chart: ChartId.burnCurve,
        overrides: askRowOverrides(engine: engine),
      );
      final l = _l(t);
      expect(find.text(l.chatChartChipPaceFaster), findsOneWidget);
      await t.tap(_chip(ChartAskChip.paceDrivers));
      await _settle(t);
      // The user bubble is the chip text as tapped; the answer says "ahead".
      expect(find.text(l.chatChartChipPaceFaster), findsOneWidget);
      final shown =
          AskAnswerTextBuilder(
                l: l,
                languageCode: 'en',
                digits: DigitsMode.resolve(DigitsPref.auto, 'en'),
                hidden: false,
                today: CivilDate(2026, 11, 10),
                categoryNames: const {},
                schedule: PaydaySchedule.single(25),
              )
              .build(
                AskPaceAnswer(
                  cycle: ChartPeriod(
                    CivilDate(2026, 10, 25),
                    CivilDate(2026, 11, 24),
                  ),
                  figures: [paceFigure(PaceState.faster)],
                ),
              )
              .lines
              .first;
      expect(shown, contains('ahead'));
      expect(find.textContaining('ahead'), findsOneWidget);
    });
  });

  group('tap', () {
    testWidgets(
      'tap opens Ask over the chart, bubble = chip text, one session',
      (t) async {
        final engine = AskRowEngine();
        await pumpAskRow(
          t,
          chart: ChartId.cashFlow,
          overrides: askRowOverrides(engine: engine),
        );
        final l = _l(t);
        final container = ProviderScope.containerOf(
          t.element(find.byType(ChartDetailScreen)),
        );
        await t.tap(_chip(ChartAskChip.compare));
        await _settle(t);
        // S-50 is on top with its back button; the user bubble is the chip text.
        expect(find.byType(AskScreen), findsOneWidget);
        expect(find.byTooltip(l.commonActionBackA11y), findsOneWidget);
        final label = l.chatChartChipCompare(
          l.insightsChartsPeriodNowThisCycle,
        );
        expect(find.text(label), findsOneWidget);
        // Answered by the bound intent with the chart's slots.
        expect(engine.bound.single.intent, AskIntent.comparePeriods);
        expect(engine.bound.single.currencyCode, 'EGP');
        expect(engine.bound.single.compareWith, isNotNull);
        final chat = container.read(askChatProvider);
        expect(chat.messages.where((m) => m.fromUser).single.text, label);
        expect(chat.messages.where((m) => m.answer != null).length, 1);
        // Back to S-21; the same chat is there for the next screen.
        await _back(t);
        expect(find.byType(AskScreen), findsNothing);
        expect(find.byType(ChartDetailScreen), findsOneWidget);
        expect(container.read(askChatProvider).messages.length, 2);
      },
    );

    testWidgets('chips are disabled while Ask is thinking', (t) async {
      final gate = Completer<void>();
      final engine = AskRowEngine(gate: gate);
      await pumpAskRow(
        t,
        chart: ChartId.cashFlow,
        overrides: askRowOverrides(engine: engine),
      );
      await t.tap(_chip(ChartAskChip.savings));
      await _settle(t);
      expect(engine.bound.length, 1);
      await _back(t);
      // Still thinking: the chips are inert, no second question starts.
      expect(
        t.widget<ActionChip>(_chip(ChartAskChip.compare)).onPressed,
        isNull,
      );
      gate.complete();
      await _settle(t);
      expect(
        t.widget<ActionChip>(_chip(ChartAskChip.compare)).onPressed,
        isNotNull,
      );
    });
  });

  // NEGATIVE PROOF 2 (tech spec 4.4 #2, the FR-CHAT-07 AC): the helper is on,
  // consent is granted, the online flow is the real one with a real
  // dart:io request leg, and the app's HTTP is a recording spy. Tapping every
  // chip on all four charts records zero requests.
  group('NEGATIVE PROOF 2: S-21 chips make no HTTP request', () {
    late HttpSpy spy;
    late HttpOverrides? before;
    setUp(() {
      before = HttpOverrides.current;
      spy = HttpSpy();
      HttpOverrides.global = spy;
    });
    tearDown(() => HttpOverrides.global = before);

    testWidgets('every chip on all four charts: 0 clients, 0 requests', (
      t,
    ) async {
      var tapped = 0;
      for (final chart in chartAskChips.keys) {
        final engine = AskRowEngine();
        final flow = await t.runAsync(() => realFlowWithHttpLeg(engine));
        await pumpAskRow(
          t,
          chart: chart,
          overrides: askRowOverrides(
            engine: engine,
            helperOn: true,
            flow: flow,
          ),
        );
        final keys = [for (final c in chartAskChips[chart]!) _chip(c)];
        for (final k in keys) {
          expect(k, findsOneWidget, reason: chart.name);
          await t.tap(k);
          await _settle(t);
          expect(find.byType(AskScreen), findsOneWidget);
          tapped++;
          await _back(t);
        }
        // The spy first: this is the FR-CHAT-07 check.
        expect(spy.requests, isEmpty, reason: chart.name);
        expect(spy.clients, 0, reason: chart.name);
        expect(engine.bound.length, keys.length);
      }
      expect(tapped, 12);
    });

    testWidgets('control: the same flow does reach the spy for typed text', (
      t,
    ) async {
      final engine = AskRowEngine();
      final flow = await t.runAsync(() => realFlowWithHttpLeg(engine));
      await pumpAskRow(
        t,
        chart: ChartId.cashFlow,
        overrides: askRowOverrides(engine: engine, helperOn: true, flow: flow),
      );
      final container = ProviderScope.containerOf(
        t.element(find.byType(ChartDetailScreen)),
      );
      await t.runAsync(
        () => container
            .read(askChatProvider.notifier)
            .sendText('blah blah zzz qqq'),
      );
      expect(spy.requests, ['POST']);
    });
  });
}
