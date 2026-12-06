// T-417 (FR-CHAT-07, BR-CHT-11/12, tech spec section 4.4): chart chips are
// answered on the phone and have no path to the online helper.
//
// AC -> test map (docs/04-tasks/tasks/T-417.md)
//  A-84 table / availability     group 'chip table and availability'
//  NEGATIVE PROOF 1              group 'NEGATIVE PROOF 1 ...' (this file)
//  NEGATIVE PROOF 2              chart_ask_row_test.dart 'NEGATIVE PROOF 2 ...'
//  NEGATIVE PROOF 3 and FU-530   chart_chip_flow_privacy_test.dart
//  typed question after consent  chart_ask_row_test.dart (pushed S-50)
//  two screens, one consent host chart_ask_row_test.dart 'two AskScreens ...'
//  redaction                     group 'redaction'

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/backend/backend_client.dart' show AbortSignal;
import 'package:zaghlol/core/flags/feature_flags.dart';
import 'package:zaghlol/core/flags/flags_providers.dart';
import 'package:zaghlol/features/ask/application/ask_engine.dart';
import 'package:zaghlol/features/ask/application/llm_ask_flow.dart';
import 'package:zaghlol/features/ask/data/ask_providers.dart';
import 'package:zaghlol/features/ask/data/llm_ask_providers.dart';
import 'package:zaghlol/features/ask/domain/ask_models.dart';
import 'package:zaghlol/features/ask/domain/ask_request.dart';
import 'package:zaghlol/features/ask/domain/chart_ask_binding.dart';
import 'package:zaghlol/features/ask/domain/chart_ask_chips.dart';
import 'package:zaghlol/features/ask/presentation/ask_chat_controller.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol/features/insights/domain/chart_period_selection.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';
import 'package:zaghlol_parsing/zaghlol_parsing.dart';

final _today = CivilDate(2026, 12, 6);
final _schedule = PaydaySchedule.single(25);

/// One resolved period per preset: every period kind the chart can show.
Map<String, ResolvedChartPeriod> allPeriods() => {
  for (final p in ChartPreset.values)
    if (p != ChartPreset.custom)
      p.name: ChartPeriodSelection(p).resolveAll(_today, _schedule),
  'lastCycleStepped': const ChartPeriodSelection(
    ChartPreset.thisMonth,
    offset: 3,
  ).resolveAll(_today, _schedule),
  'custom': ChartPeriodSelection.custom(
    CivilDate(2026, 9, 3),
    CivilDate(2026, 10, 17),
  ).resolveAll(_today, _schedule),
};

enum _Mode { answer, noData, throws }

class _Engine implements AskEngine {
  _Engine(this.mode);
  final _Mode mode;
  final List<ChartAskBinding> bound = [];

  @override
  Future<AskAnswer> askResolved(ChartAskBinding b) async {
    bound.add(b);
    return switch (mode) {
      _Mode.answer => const AskUnavailableAnswer(),
      _Mode.noData => const AskNoDataAnswer(
        AskIntent.paceDrivers,
        AskNoDataReason.noTransactions,
      ),
      _Mode.throws => throw const FormatException('boom'),
    };
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// The online flow: any call fails the test.
class _FailingFlow implements LlmAskFlow {
  int calls = 0;
  @override
  Stream<AskLlmState> ask(String question, {AbortSignal? stop}) {
    calls++;
    fail('a chart chip reached LlmAskFlow.ask');
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Declining implements ConsentPrompter {
  int prompts = 0;
  @override
  Future<bool> prompt(ConsentPrompt request) async {
    prompts++;
    return true;
  }
}

void main() {
  group('chip table and availability', () {
    final periods = allPeriods();

    test('A-84: chips per chart, in order; no other chart has any', () {
      expect(chartAskChips.keys.toSet(), {
        ChartId.burnCurve,
        ChartId.categoryDonut,
        ChartId.topMerchants,
        ChartId.cashFlow,
      });
      expect(chartAskChips[ChartId.burnCurve], [
        ChartAskChip.paceDrivers,
        ChartAskChip.monthEndLeft,
        ChartAskChip.topSpendDay,
      ]);
      expect(chartAskChips[ChartId.categoryDonut], [
        ChartAskChip.topMerchants,
        ChartAskChip.compare,
        ChartAskChip.biggestExpense,
      ]);
      expect(chartAskChips[ChartId.topMerchants], [
        ChartAskChip.biggestExpense,
        ChartAskChip.compare,
        ChartAskChip.topSpendDay,
      ]);
      expect(chartAskChips[ChartId.cashFlow], [
        ChartAskChip.savings,
        ChartAskChip.compare,
        ChartAskChip.monthEndLeft,
      ]);
    });

    test('current cycle: every chip of the row is shown', () {
      final r = periods['thisCycle']!;
      expect(r.isCurrentCycle, isTrue);
      for (final e in chartAskChips.entries) {
        expect(
          availableChartAskChips(e.key, r, forecastEnabled: true),
          e.value,
        );
      }
    });

    test('pace and month end hide for every other period (BR-CHT-12)', () {
      for (final e in periods.entries) {
        if (e.key == 'thisCycle') continue;
        for (final chart in chartAskChips.keys) {
          final shown = availableChartAskChips(
            chart,
            e.value,
            forecastEnabled: true,
          );
          expect(
            shown,
            isNot(contains(ChartAskChip.paceDrivers)),
            reason: e.key,
          );
          expect(
            shown,
            isNot(contains(ChartAskChip.monthEndLeft)),
            reason: e.key,
          );
        }
      }
      // Burn rate on last cycle keeps one chip; the others keep their rows.
      expect(
        availableChartAskChips(
          ChartId.burnCurve,
          periods['lastCycle']!,
          forecastEnabled: true,
        ),
        [ChartAskChip.topSpendDay],
      );
    });

    test(
      'month end needs the forecast switch; the others keep their place',
      () {
        final r = periods['thisCycle']!;
        expect(
          availableChartAskChips(ChartId.burnCurve, r, forecastEnabled: false),
          [ChartAskChip.paceDrivers, ChartAskChip.topSpendDay],
        );
        expect(
          availableChartAskChips(ChartId.cashFlow, r, forecastEnabled: false),
          [ChartAskChip.savings, ChartAskChip.compare],
        );
      },
    );

    test('a row is never empty-but-present: 0 chips is an empty list', () {
      // Cash flow on a rolling range keeps savings and compare; nothing is
      // left only if every chip hides, which no row of A-84 does.
      for (final e in periods.entries) {
        for (final chart in chartAskChips.keys) {
          expect(
            availableChartAskChips(chart, e.value, forecastEnabled: false),
            isNotEmpty,
            reason: '${chart.name} ${e.key}',
          );
        }
      }
    });

    test('binding: period and comparison come from the resolved period', () {
      final r = periods['lastMonth']!;
      final cmp = bindChartAskChip(ChartAskChip.compare, r, 'USD');
      expect(cmp.intent, AskIntent.comparePeriods);
      expect(cmp.period, r.period);
      expect(cmp.compareWith, r.previous);
      expect(cmp.currencyCode, 'USD');
      expect(cmp.categoryId, isNull);
      final end = bindChartAskChip(ChartAskChip.monthEndLeft, r, 'EGP');
      expect(end.intent, AskIntent.monthEndLeft);
      expect(end.period, isNull);
      final day = bindChartAskChip(ChartAskChip.topSpendDay, r, 'EGP');
      expect(day.intent, AskIntent.topSpendDay);
      expect(day.period, r.period);
      expect(day.compareWith, isNull);
    });
  });

  group('redaction', () {
    test('requests and bindings print no label, amount or id', () {
      final r = allPeriods()['thisMonth']!;
      final b = bindChartAskChip(ChartAskChip.compare, r, 'EGP');
      for (final s in [
        b.toString(),
        AskBoundRequest(b).toString(),
        const AskTextRequest('secret question 4242').toString(),
        const AskChipRequest(AskChip.goalLeft, goalId: 'goal-77').toString(),
      ]) {
        expect(s, contains('<redacted>'));
        for (final leak in ['secret', '4242', 'goal-77', 'EGP', '2026']) {
          expect(s, isNot(contains(leak)));
        }
      }
    });
  });

  // NEGATIVE PROOF 1 (tech spec 4.4 #1): the online helper is on, consent was
  // given, and the flow is a fake that fails the test when asked. Every chip of
  // every chart for every period kind, whether the engine answers, has no data
  // or throws, never touches the flow, the quota snapshot or the consent sheet.
  group('NEGATIVE PROOF 1: chart chips never reach the online flow', () {
    for (final mode in _Mode.values) {
      test('engine ${mode.name}: every chip x every period kind', () async {
        final flow = _FailingFlow();
        final prompter = _Declining();
        final engine = _Engine(mode);
        var flowBuilds = 0;
        var quotaBuilds = 0;
        final container = ProviderContainer(
          overrides: <Override>[
            featureFlagProvider.overrideWith((ref, f) => true),
            askEngineProvider.overrideWith((ref) async => engine),
            llmAskFlowProvider.overrideWith((ref) async {
              flowBuilds++;
              return flow;
            }),
            askQuotaSnapshotProvider.overrideWith((ref) async {
              quotaBuilds++;
              return null;
            }),
            consentPrompterProvider.overrideWithValue(prompter),
          ],
        );
        addTearDown(container.dispose);
        // The counter is on screen in the real app: keep it alive so an
        // invalidate would show as a second build.
        final sub = container.listen(askQuotaSnapshotProvider, (_, _) {});
        addTearDown(sub.close);
        await container.read(askQuotaSnapshotProvider.future);
        expect(quotaBuilds, 1);
        expect(container.read(featureFlagProvider(FeatureFlag.askLlm)), isTrue);

        final chat = container.read(askChatProvider.notifier);
        var sent = 0;
        for (final p in allPeriods().values) {
          for (final entry in chartAskChips.entries) {
            for (final chip in entry.value) {
              await chat.sendBound('chip', bindChartAskChip(chip, p, 'EGP'));
              sent++;
              expect(container.read(askChatProvider).thinking, isFalse);
            }
          }
        }
        expect(sent, greaterThan(100));
        expect(engine.bound.length, sent);
        expect(flow.calls, 0);
        expect(flowBuilds, 0, reason: 'the flow provider was never read');
        expect(quotaBuilds, 1, reason: 'the quota was never invalidated');
        expect(prompter.prompts, 0);
        // Every chip left a user bubble and one answer bubble.
        expect(container.read(askChatProvider).messages.length, sent * 2);
      });
    }

    test(
      'control: a typed question does reach the flow with the flag on',
      () async {
        final calls = <String>[];
        final container = ProviderContainer(
          overrides: <Override>[
            featureFlagProvider.overrideWith((ref, f) => true),
            askEngineProvider.overrideWith(
              (ref) async => _Engine(_Mode.answer),
            ),
            llmAskFlowProvider.overrideWith(
              (ref) async => _RecordingFlow(calls),
            ),
            askQuotaSnapshotProvider.overrideWith((ref) async => null),
          ],
        );
        addTearDown(container.dispose);
        await container.read(askChatProvider.notifier).sendText('hello there');
        expect(calls, ['hello there']);
      },
    );

    test('a bound retry stays local', () async {
      final flow = _FailingFlow();
      final engine = _Engine(_Mode.throws);
      final container = ProviderContainer(
        overrides: <Override>[
          featureFlagProvider.overrideWith((ref, f) => true),
          askEngineProvider.overrideWith((ref) async => engine),
          llmAskFlowProvider.overrideWith((ref) async => flow),
          askQuotaSnapshotProvider.overrideWith((ref) async => null),
        ],
      );
      addTearDown(container.dispose);
      final chat = container.read(askChatProvider.notifier);
      await chat.sendBound(
        'chip',
        bindChartAskChip(
          ChartAskChip.topSpendDay,
          allPeriods()['thisMonth']!,
          'EGP',
        ),
      );
      final failed = container.read(askChatProvider).messages.last;
      expect(failed.answer, isA<AskUnavailableAnswer>());
      expect(failed.retry, isA<AskBoundRequest>());
      await chat.retry(failed);
      expect(engine.bound.length, 2);
      expect(flow.calls, 0);
    });

    test('chips are ignored while an answer is being worked out', () async {
      final container = ProviderContainer(
        overrides: <Override>[
          featureFlagProvider.overrideWith((ref, f) => false),
          askEngineProvider.overrideWith((ref) async => _Engine(_Mode.answer)),
        ],
      );
      addTearDown(container.dispose);
      final chat = container.read(askChatProvider.notifier);
      final b = bindChartAskChip(
        ChartAskChip.topSpendDay,
        allPeriods()['thisMonth']!,
        'EGP',
      );
      final first = chat.sendBound('one', b);
      await chat.sendBound('two', b); // thinking: dropped
      await first;
      expect(
        container
            .read(askChatProvider)
            .messages
            .where((m) => m.fromUser)
            .length,
        1,
      );
    });
  });
}

class _RecordingFlow implements LlmAskFlow {
  _RecordingFlow(this.asked);
  final List<String> asked;
  @override
  Stream<AskLlmState> ask(String question, {AbortSignal? stop}) {
    asked.add(question);
    return Stream.value(const AskLlmOffline());
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}
