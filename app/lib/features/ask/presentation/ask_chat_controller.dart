// T-111: session state of the Ask Zaghlol chat (S-50). Held in memory for the
// session only: nothing is persisted, logged or sent anywhere, and the
// question text lives only in the bubble (and in the retry request) until the
// chat is cleared (FR-CHAT-03, CLAUDE.md §2.6).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_parsing/zaghlol_parsing.dart';

import '../../../core/backend/backend_client.dart' show AbortSignal;
import '../../../core/flags/feature_flags.dart';
import '../../../core/flags/flags_providers.dart';
import '../application/llm_ask_flow.dart';
import '../data/ask_providers.dart';
import '../data/llm_ask_providers.dart';
import '../domain/llm_answer_models.dart';
import '../domain/ask_models.dart';
import '../domain/ask_request.dart';
import '../domain/chart_ask_binding.dart';

/// Longest question the field accepts (S-50 validation).
const int askMaxQuestionChars = 300;

/// One bubble. A user bubble has [text]; a Zaghlol bubble has [answer] (or
/// is [system], a one-line note such as "roast mode on").
final class AskMessage {
  const AskMessage._({
    required this.id,
    this.text,
    this.answer,
    this.system,
    this.retry,
    this.llm,
  });

  final int id;
  final String? text;
  final AskAnswer? answer;
  final AskSystemNote? system;

  /// How to ask again when [answer] is [AskUnavailableAnswer].
  final AskRequest? retry;

  /// T-346: an online-helper result shown as a bubble (clarification, error,
  /// paused, at limit, answer). Null for every other bubble.
  final AskLlmState? llm;

  bool get fromUser => text != null;

  @override
  String toString() => 'AskMessage(<redacted>)';
}

enum AskSystemNote { roastOn, roastOff }

/// Where an online-helper question is (the typing row's status line).
enum AskLlmPhase { none, sending, computing }

final class AskChatState {
  const AskChatState({
    this.messages = const [],
    this.thinking = false,
    this.roast = false,
    this.phase = AskLlmPhase.none,
    this.paused = false,
    this.stoppedCount = 0,
  });

  final List<AskMessage> messages;
  final bool thinking;
  final bool roast;
  final AskLlmPhase phase;

  /// The service said it is paused: the counter stays hidden.
  final bool paused;

  /// Bumped on each Stop; the screen shows the "stopped" snackbar.
  final int stoppedCount;

  AskChatState copyWith({
    List<AskMessage>? messages,
    bool? thinking,
    bool? roast,
    AskLlmPhase? phase,
    bool? paused,
    int? stoppedCount,
  }) => AskChatState(
    messages: messages ?? this.messages,
    thinking: thinking ?? this.thinking,
    roast: roast ?? this.roast,
    phase: phase ?? this.phase,
    paused: paused ?? this.paused,
    stoppedCount: stoppedCount ?? this.stoppedCount,
  );
}

final askChatProvider = NotifierProvider<AskChatController, AskChatState>(
  AskChatController.new,
  name: 'askChatProvider',
);

class AskChatController extends Notifier<AskChatState> {
  int _nextId = 0;
  int _seed = 0;
  final Set<RoastKind> _recentRoasts = {};
  AbortSignal? _signal;

  @override
  AskChatState build() => const AskChatState();

  /// True when [text] may be sent (1..300 characters after trimming).
  static bool isValid(String text) {
    final n = text.trim().length;
    return n >= 1 && n <= askMaxQuestionChars;
  }

  /// Sends a typed question. Returns false (and does nothing) when invalid
  /// or when an answer is still being worked out.
  Future<bool> sendText(String text) async {
    if (!isValid(text) || state.thinking) return false;
    final q = text.trim();
    await _run(q, AskTextRequest(q));
    return true;
  }

  /// Sends a tapped chip; [label] is the chip's text, shown as the user's
  /// bubble.
  Future<void> sendChip(AskChip chip, String label, {String? goalId}) async {
    if (state.thinking) return;
    await _run(label, AskChipRequest(chip, goalId: goalId));
  }

  /// T-417: a chip under a chart. [label] is only the user's bubble; the
  /// question is [binding] (intent, period, currency), answered on the phone
  /// by `AskEngine.askResolved`. There is no path from here to the online
  /// helper, its quota or its consent sheet (see [_answer]).
  Future<void> sendBound(String label, ChartAskBinding binding) async {
    if (state.thinking) return;
    await _run(label, AskBoundRequest(binding));
  }

  /// T-347: a chip that starts a known plan runs on the phone directly: no
  /// request, no quota (ask-llm-ux §1). The answer is an online-helper-shaped
  /// bubble that says nothing was sent ([AskLlmAnswered.sentText] is empty).
  Future<void> runLocalPlan(String label, Plan plan) async {
    if (state.thinking) return;
    state = state.copyWith(
      messages: [
        ...state.messages,
        AskMessage._(id: _nextId++, text: label),
      ],
      thinking: true,
    );
    LlmAnswer answer;
    try {
      final executor = await ref.read(planExecutorProvider.future);
      answer = await executor.execute(plan, const MaskMap({}));
    } on Exception {
      answer = const LlmFallbackAnswer(LlmFallbackReason.failed);
    }
    _add(
      AskMessage._(
        id: _nextId++,
        llm: AskLlmAnswered(
          answer: answer,
          sentText: '',
          counted: false,
          plan: plan,
        ),
      ),
    );
    state = state.copyWith(thinking: false);
  }

  /// Asks again without a new user bubble (the error state's retry).
  Future<void> retry(AskMessage failed) async {
    final req = failed.retry;
    if (req == null || state.thinking) return;
    state = state.copyWith(
      messages: [
        for (final m in state.messages)
          if (m.id != failed.id) m,
      ],
      thinking: true,
    );
    await _answer(req);
  }

  /// Stop while an online question is out (FR-LLM-52).
  void stop() => _signal?.abort();

  void setRoast(bool on) {
    if (on == state.roast) return;
    state = state.copyWith(
      roast: on,
      messages: [
        ...state.messages,
        AskMessage._(
          id: _nextId++,
          system: on ? AskSystemNote.roastOn : AskSystemNote.roastOff,
        ),
      ],
    );
  }

  void clear() {
    _recentRoasts.clear();
    state = AskChatState(roast: state.roast);
  }

  Future<void> _run(String bubble, AskRequest req) async {
    state = state.copyWith(
      messages: [
        ...state.messages,
        AskMessage._(id: _nextId++, text: bubble),
      ],
      thinking: true,
    );
    await _answer(req);
  }

  /// FR-CHAT-07: the one place that decides where a request goes. Only a
  /// typed question can reach [_answerOnline] (it takes an [AskTextRequest],
  /// so nothing else type-checks); chips and chart chips run on the phone.
  Future<void> _answer(AskRequest req) => switch (req) {
    AskTextRequest() when ref.read(featureFlagProvider(FeatureFlag.askLlm)) =>
      _answerOnline(req),
    AskTextRequest() ||
    AskChipRequest() ||
    AskBoundRequest() => _answerLocal(req),
  };

  /// The on-phone engine. No reference to the online flow, the quota or the
  /// consent sheet in here, on any path (error and "no data" included).
  Future<void> _answerLocal(AskRequest req) async {
    AskAnswer answer;
    try {
      final engine = await ref.read(askEngineProvider.future);
      final seed = _seed++;
      final recent = {..._recentRoasts};
      answer = switch (req) {
        AskTextRequest(:final question) => await engine.ask(
          question,
          roastSeed: seed,
          recentRoasts: recent,
        ),
        AskChipRequest(:final chip, :final goalId) => await engine.askChip(
          chip,
          goalId: goalId,
          roastSeed: seed,
          recentRoasts: recent,
        ),
        AskBoundRequest(:final binding) => await engine.askResolved(binding),
      };
    } catch (_) {
      // Object, not only Exception: an Error must not leave `thinking` stuck.
      answer = const AskUnavailableAnswer();
    }
    if (answer is AskRoastAnswer) _recentRoasts.add(answer.fact.kind);
    state = state.copyWith(
      thinking: false,
      messages: [
        ...state.messages,
        AskMessage._(
          id: _nextId++,
          answer: answer,
          retry: answer is AskUnavailableAnswer ? req : null,
        ),
      ],
    );
  }

  void _add(AskMessage m, {AskLlmPhase? phase, bool? paused}) {
    state = state.copyWith(
      messages: [...state.messages, m],
      phase: phase,
      paused: paused,
    );
  }

  Future<void> _answerOnline(AskTextRequest req) async {
    final signal = AbortSignal();
    _signal = signal;
    state = state.copyWith(phase: AskLlmPhase.sending);
    var gotState = false;
    try {
      final flow = await ref.read(llmAskFlowProvider.future);
      await for (final s in flow.ask(req.question, stop: signal)) {
        gotState = true;
        _apply(s, req);
      }
    } on Exception {
      _add(
        AskMessage._(
          id: _nextId++,
          answer: const AskUnavailableAnswer(),
          retry: req,
        ),
      );
    }
    if (!gotState && signal.aborted) {
      state = state.copyWith(stoppedCount: state.stoppedCount + 1);
    }
    _signal = null;
    state = state.copyWith(thinking: false, phase: AskLlmPhase.none);
    ref.invalidate(askQuotaSnapshotProvider);
  }

  void _apply(AskLlmState s, AskTextRequest req) {
    switch (s) {
      case AskLlmSending():
        state = state.copyWith(phase: AskLlmPhase.sending);
      case AskLlmComputing():
        state = state.copyWith(phase: AskLlmPhase.computing);
      case AskLlmLocal(:final answer):
        if (answer is AskRoastAnswer) _recentRoasts.add(answer.fact.kind);
        _add(
          AskMessage._(
            id: _nextId++,
            answer: answer,
            retry: answer is AskUnavailableAnswer ? req : null,
          ),
        );
      case AskLlmTooLong():
        break; // The field blocks at 300; nothing to show.
      case AskLlmStopped():
        state = state.copyWith(stoppedCount: state.stoppedCount + 1);
      case AskLlmPaused():
        _add(AskMessage._(id: _nextId++, llm: s), paused: true);
      case AskLlmFailed():
        _add(
          AskMessage._(
            id: _nextId++,
            llm: s,
            retry: s.failure == AskLlmFailure.slowDown ? null : req,
          ),
          paused: false,
        );
      case AskLlmClarify():
        // [retry] keeps the question so the bubble can name a card's last 4.
        _add(AskMessage._(id: _nextId++, llm: s, retry: req), paused: false);
      case AskLlmConsentDeclined() ||
          AskLlmQuotaOut() ||
          AskLlmOffline() ||
          AskLlmAnswered():
        _add(AskMessage._(id: _nextId++, llm: s), paused: false);
    }
  }
}
