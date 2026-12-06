// T-417 (CHARTS-PLUS §4.4): what the chat asks, as a closed type. Only a typed
// question ([AskTextRequest]) can ever reach the online helper; a tapped chip
// ([AskChipRequest]) and a chart chip ([AskBoundRequest]) are answered by the
// on-phone engine. The controller switches on this type exhaustively, so a new
// kind of request cannot be added without deciding where it goes.

import 'package:zaghlol_parsing/zaghlol_parsing.dart' show AskChip;

import 'chart_ask_binding.dart';

sealed class AskRequest {
  const AskRequest();

  /// Never prints the question, a label, an amount or an id.
  @override
  String toString() => '$runtimeType(<redacted>)';
}

/// A typed question: the only request the online flow may see.
final class AskTextRequest extends AskRequest {
  const AskTextRequest(this.question);
  final String question;
}

/// One of Ask's own chips (T-398: [goalId] is the goal a goal chip names).
final class AskChipRequest extends AskRequest {
  const AskChipRequest(this.chip, {this.goalId});
  final AskChip chip;
  final String? goalId;
}

/// A chip under a chart: a resolved intent and slots, no question text.
final class AskBoundRequest extends AskRequest {
  const AskBoundRequest(this.binding);
  final ChartAskBinding binding;
}
