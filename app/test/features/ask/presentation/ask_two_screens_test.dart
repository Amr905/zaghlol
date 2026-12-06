// T-417 (tech spec 4.5, "Two AskScreens mounted"): the Zaghlol tab's S-50 and
// the one pushed over a chart are alive together. Each attaches to and
// detaches from `askConsentHostProvider` on its own; one chat session; a
// typed question on the pushed screen still reaches the (fake) online flow
// and asks consent over that screen, then the tab works again after the pop.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/flags/flags_providers.dart';
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/core/llm/llm_consent.dart';
import 'package:zaghlol/core/llm/llm_gateway_client.dart';
import 'package:zaghlol/core/llm/llm_quota_snapshot.dart';
import 'package:zaghlol/features/ask/application/ask_engine.dart';
import 'package:zaghlol/features/ask/application/llm_ask_flow.dart';
import 'package:zaghlol/features/ask/data/ask_providers.dart';
import 'package:zaghlol/features/ask/data/llm_ask_providers.dart';
import 'package:zaghlol/features/ask/domain/ask_models.dart';
import 'package:zaghlol/features/ask/domain/chart_ask_binding.dart';
import 'package:zaghlol/features/ask/presentation/ask_chat_controller.dart';
import 'package:zaghlol/features/ask/presentation/ask_route.dart';
import 'package:zaghlol/features/ask/presentation/ask_screen.dart';
import 'package:zaghlol/features/ask/presentation/consent_sheet.dart';
import 'package:zaghlol/features/ask/presentation/llm_ask_ui.dart';
import 'package:zaghlol/features/settings/presentation/privacy_ask_llm_section.dart'
    show askQuotaStateProvider;
import 'package:zaghlol_parsing/zaghlol_parsing.dart';

import '../../settings/settings_harness.dart';
import 'ask_screen_test.dart' show FakeEngine, FixedToday;
import 'llm_ask_states_test.dart' show FakeFlow;

import 'package:zaghlol/features/budget/application/budget_providers.dart';

const _terms = AskConsentTerms(
  providerId: 'prov-a',
  version: 1,
  providerName: 'Prov A',
  quotaPerMonth: 5,
);

class _Engine implements AskEngine {
  @override
  Future<AskAnswer> askResolved(ChartAskBinding b) async =>
      AskNoDataAnswer(b.intent, AskNoDataReason.noTransactions);

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  late SettingsHarness h;
  setUp(() => h = SettingsHarness());
  tearDown(() => h.db.close());
  setUpAll(initDateFormatting);

  testWidgets('two AskScreens: the host follows the screen on top; a typed '
      'question on the pushed one still reaches the flow after consent', (
    tester,
  ) async {
    final consent = LlmConsentStore(h.repo, nowMs: () => 1234);
    late FakeFlow flow;
    late AskConsentHost host;
    final answers = <bool>[];
    flow = FakeFlow((q, _) async* {
      // What the real flow does when no consent is stored: ask the sheet the
      // host holds (opened over whichever screen it names).
      final ok = await SheetConsentPrompter(host).prompt(
        const ConsentPrompt(
          sentText: 'how much is zzz',
          terms: LlmTerms(provider: 'prov-a', v: 1),
        ),
      );
      answers.add(ok);
      yield ok ? const AskLlmOffline() : const AskLlmConsentDeclined();
    });
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      h.app(
        const AskScreen(),
        overrides: [
          askEngineProvider.overrideWith((ref) async => _Engine()),
          askGoalChipProvider.overrideWith((ref) async => null),
          askCategoryNamesProvider.overrideWith((ref) async => {}),
          todayProvider.overrideWith(FixedToday.new),
          featureFlagProvider.overrideWith((ref, f) => true),
          llmAskFlowProvider.overrideWith((ref) async => flow),
          askQuotaSnapshotProvider.overrideWith((ref) async => null),
          askQuotaStateProvider.overrideWith(
            (ref) async => (snapshot: null, paused: false),
          ),
          askConsentTermsProvider.overrideWithValue(_terms),
          llmConsentStoreProvider.overrideWith((ref) async => consent),
          llmQuotaStoreProvider.overrideWith(
            (ref) async => LlmQuotaStore(h.repo),
          ),
        ],
      ),
    );
    await tester.pump();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(AskScreen)),
    );
    host = container.read(askConsentHostProvider);
    final tab = tester.element(find.byType(AskScreen));
    expect(host.attachedCount, 1);
    expect(host.context, tab);

    // A chart chip opens the pushed screen on top of the tab.
    unawaited(
      openAskFromChart(
        tab,
        ChartAskBinding(intent: AskIntent.topSpendDay, currencyCode: 'EGP'),
        'chart question',
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(host.attachedCount, 2, reason: 'both screens are mounted');
    final pushed = tester.element(find.byType(AskScreen)); // the visible one
    expect(pushed, isNot(tab));
    expect(host.context, pushed, reason: 'the pushed screen is the target');
    expect(find.text('chart question'), findsOneWidget);
    // Rebuilding the tab (new bubble) does not take the host back.
    expect(container.read(askChatProvider).messages.length, 2);
    expect(host.context, pushed);

    // A typed question on the pushed screen reaches the flow; the consent
    // sheet opens over the pushed screen; Allow answers it.
    await tester.enterText(find.byType(TextField), 'how much is zzz');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('ask-send')));
    await tester.pump();
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(flow.asked, ['how much is zzz']);
    expect(find.byKey(const ValueKey('consent-allow')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('consent-allow')));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    // The grant is written to the database (real asynchrony).
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(answers, [true]);

    // Back: the pushed screen detaches, the tab keeps (and has) the host.
    await tester.tap(
      find.byType(BackButton).evaluate().isNotEmpty
          ? find.byType(BackButton)
          : find.byIcon(Icons.chevron_left),
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(host.attachedCount, 1);
    expect(host.context, tab);
    expect(find.byType(AskScreen), findsOneWidget);
    // Same session on the tab.
    expect(find.text('chart question'), findsOneWidget);
    expect(find.text('how much is zzz'), findsOneWidget);

    // Typing on the tab works after the round trip, consent over the tab.
    await tester.enterText(find.byType(TextField), 'second zzz');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('ask-send')));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(flow.asked, ['how much is zzz', 'second zzz']);
    expect(find.byKey(const ValueKey('consent-allow')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('consent-not-now')));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(answers, [true, false]);
    // Let the database's own timers run out before the tree goes away.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('m-3: a double tap pushes one Ask screen', (tester) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      h.app(
        const AskScreen(),
        overrides: [
          askEngineProvider.overrideWith((ref) async => _Engine()),
          askGoalChipProvider.overrideWith((ref) async => null),
          askCategoryNamesProvider.overrideWith((ref) async => {}),
          todayProvider.overrideWith(FixedToday.new),
        ],
      ),
    );
    await tester.pump();
    final tab = tester.element(find.byType(AskScreen));
    final b = ChartAskBinding(
      intent: AskIntent.topSpendDay,
      currencyCode: 'EGP',
    );
    unawaited(openAskFromChart(tab, b, 'q'));
    unawaited(openAskFromChart(tab, b, 'q'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final host = ProviderScope.containerOf(
      tester.element(find.byType(AskScreen)),
    ).read(askConsentHostProvider);
    expect(host.attachedCount, 2, reason: 'tab + ONE pushed screen');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('the tab alone: attach on mount, detach on dispose', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final overrides = [
      askEngineProvider.overrideWith(
        (ref) async => FakeEngine((_, _) async => const AskUnavailableAnswer()),
      ),
      askGoalChipProvider.overrideWith((ref) async => null),
      askCategoryNamesProvider.overrideWith((ref) async => {}),
      todayProvider.overrideWith(FixedToday.new),
    ];
    await tester.pumpWidget(h.app(const AskScreen(), overrides: overrides));
    await tester.pump();
    final host = ProviderScope.containerOf(
      tester.element(find.byType(AskScreen)),
    ).read(askConsentHostProvider);
    expect(host.attachedCount, 1);
    await tester.pumpWidget(const SizedBox());
    expect(host.attachedCount, 0);
    expect(host.context, isNull);
  });
}
