// T-346: the presentation seams of the online helper on S-50.
//
// Assembly seams (the Lead wires these in the app root, T-348):
//   1. `consentPrompterProvider.overrideWith(
//        (ref) => ref.watch(sheetConsentPrompterProvider))`
//      so the flow shows the consent sheet (T-345) over S-50;
//   2. `askConsentTermsProvider` (consent_sheet.dart) from remote config and
//      the tier, or the sheet cannot be allowed;
//   3. `llmAnswerViewBuilderProvider` -> the real answer views once the
//      template filler (T-344) and the views (T-347) land. Until then the
//      default shows the app's own fallback text and never a number.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/z_tokens.dart';
import '../../mascot/presentation/zaghlol_avatar.dart';
import '../application/llm_ask_flow.dart';
import '../domain/llm_answer_models.dart';
import 'consent_sheet.dart';
import 'sent_text_parser.dart';

/// Draws the body of one online-helper answer. T-347 supplies the real views.
typedef LlmAnswerViewBuilder = Widget Function(
  BuildContext context,
  AskLlmAnswered answered,
);

/// SEAM (T-344/T-347): the default is plain text and carries no figure.
final llmAnswerViewBuilderProvider = Provider<LlmAnswerViewBuilder>(
  (ref) =>
      (context, answered) => Text(
        AppLocalizations.of(context).chatFallbackText,
        style: ZType.body,
      ),
  name: 'llmAnswerViewBuilderProvider',
);

/// The pose of the avatar for [a] (ux table): `proud` for what-ifs and for
/// "nothing to trim", `professor` for investment, `tourGuide` otherwise.
ZaghlolMoment llmAnswerMood(LlmAnswer a) => switch (a) {
  LlmWhatIfAnswer() || LlmWhatIfSaveAnswer() => ZaghlolMoment.proud,
  LlmSuggestAnswer(:final perCurrency) =>
    perCurrency.every((c) => c.suggestions.isEmpty)
        ? ZaghlolMoment.proud
        : ZaghlolMoment.tourGuide,
  LlmInvestAnswer() => ZaghlolMoment.professor,
  _ => ZaghlolMoment.tourGuide,
};

/// The mounted S-50 screens register here so the consent sheet (asked by the
/// flow, which has no context) opens over the chat. Not state: nothing
/// rebuilds from it.
///
/// T-417: two screens can be mounted at once (the Zaghlol tab and the one
/// pushed over a chart). Each attaches in `initState` and detaches in
/// `dispose`; neither takes the other's place. The sheet opens over the most
/// recently attached screen that is mounted, visible (tickers on) and on a
/// current route; with none visible it declines.
final class AskConsentHost {
  final List<({Object owner, BuildContext context, WidgetRef ref})> _screens =
      [];

  void attach(Object owner, BuildContext context, WidgetRef ref) {
    detach(owner);
    _screens.add((owner: owner, context: context, ref: ref));
  }

  void detach(Object owner) =>
      _screens.removeWhere((s) => identical(s.owner, owner));

  /// Number of attached screens (tests).
  int get attachedCount => _screens.length;

  /// Only a VISIBLE screen hosts the sheet: the tab shell keeps inactive
  /// branches mounted but offstage with tickers off, and a route under another
  /// is not current. None visible: null, so the request is declined.
  ({BuildContext context, WidgetRef ref})? get _target {
    for (final s in _screens.reversed) {
      if (!s.context.mounted) continue;
      if (!TickerMode.valuesOf(s.context).enabled) continue;
      if (!(ModalRoute.of(s.context)?.isCurrent ?? true)) continue;
      return (context: s.context, ref: s.ref);
    }
    return null;
  }

  BuildContext? get context => _target?.context;
  WidgetRef? get ref => _target?.ref;
}

final askConsentHostProvider = Provider<AskConsentHost>(
  (ref) => AskConsentHost(),
  name: 'askConsentHostProvider',
);

/// The flow's [ConsentPrompter] backed by the T-345 sheet. Declines when no
/// S-50 is on screen.
final class SheetConsentPrompter implements ConsentPrompter {
  SheetConsentPrompter(this._host);
  final AskConsentHost _host;

  @override
  Future<bool> prompt(ConsentPrompt request) async {
    final context = _host.context;
    final ref = _host.ref;
    if (context == null || ref == null || !context.mounted) return false;
    return AskConsentFlow.prompt(
      context,
      ref,
      preview: parseSentText(request.sentText),
      expect: request.terms,
    );
  }
}

final sheetConsentPrompterProvider = Provider<ConsentPrompter>(
  (ref) => SheetConsentPrompter(ref.watch(askConsentHostProvider)),
  name: 'sheetConsentPrompterProvider',
);
