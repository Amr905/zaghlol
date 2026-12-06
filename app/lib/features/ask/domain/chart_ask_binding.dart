// T-415 (CHARTS-PLUS §4.2): what a chart chip asks, as data. The periods are
// already resolved (`AskPeriod` cannot say a calendar month, a rolling or a
// custom range, §9 #3). `toString` is redacted: no id, code or date.

import 'package:zaghlol_parsing/zaghlol_parsing.dart';

import '../../insights/domain/chart_models.dart';

final class ChartAskBinding {
  const ChartAskBinding({
    required this.intent,
    required this.currencyCode,
    this.period,
    this.compareWith,
    this.categoryId,
  });

  final AskIntent intent;

  /// The chart's period; null reads as the current budget month.
  final ChartPeriod? period;

  /// Only `comparePeriods` reads it; null reads as the period before [period].
  final ChartPeriod? compareWith;

  final String currencyCode;

  /// Null in v1 (OOS-30).
  final String? categoryId;

  @override
  String toString() => 'ChartAskBinding(<redacted>)';
}
