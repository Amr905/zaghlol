// T-417 (CHARTS-PLUS §4.1, A-84, BR-CHT-11/12): which question chips sit under
// which chart, when each is shown, and the binding each one asks with. Pure
// Dart: the labels come from the l10n layer, the answers from
// `AskEngine.askResolved`. A chip never carries question text.

import 'package:zaghlol_parsing/zaghlol_parsing.dart' show AskIntent;

import '../../insights/domain/chart_models.dart';
import '../../insights/domain/chart_period_selection.dart';
import 'chart_ask_binding.dart';

enum ChartAskChip {
  paceDrivers,
  monthEndLeft,
  topSpendDay,
  topMerchants,
  compare,
  biggestExpense,
  savings,
}

/// A-84, in this order. Other charts have no chips in v1 (OOS-30).
const Map<ChartId, List<ChartAskChip>> chartAskChips = {
  ChartId.burnCurve: [
    ChartAskChip.paceDrivers,
    ChartAskChip.monthEndLeft,
    ChartAskChip.topSpendDay,
  ],
  ChartId.categoryDonut: [
    ChartAskChip.topMerchants,
    ChartAskChip.compare,
    ChartAskChip.biggestExpense,
  ],
  ChartId.topMerchants: [
    ChartAskChip.biggestExpense,
    ChartAskChip.compare,
    ChartAskChip.topSpendDay,
  ],
  ChartId.cashFlow: [
    ChartAskChip.savings,
    ChartAskChip.compare,
    ChartAskChip.monthEndLeft,
  ],
};

/// The local intent a chip is bound to.
AskIntent chartAskIntent(ChartAskChip chip) => switch (chip) {
  ChartAskChip.paceDrivers => AskIntent.paceDrivers,
  ChartAskChip.monthEndLeft => AskIntent.monthEndLeft,
  ChartAskChip.topSpendDay => AskIntent.topSpendDay,
  ChartAskChip.topMerchants => AskIntent.topMerchants,
  ChartAskChip.compare => AskIntent.comparePeriods,
  ChartAskChip.biggestExpense => AskIntent.biggestExpense,
  ChartAskChip.savings => AskIntent.savings,
};

/// BR-CHT-12: these two answer only about the current budget month.
bool _currentMonthOnly(ChartAskChip chip) =>
    chip == ChartAskChip.paceDrivers || chip == ChartAskChip.monthEndLeft;

/// The chips to show under [chart] for the resolved period [r]: the chart's
/// row of A-84 minus the chips that cannot answer here (current month only
/// for pace and month end; month end also needs the forecast switch). Empty
/// when none is left: the row is then absent. The caller also requires the
/// chart to be ready.
List<ChartAskChip> availableChartAskChips(
  ChartId chart,
  ResolvedChartPeriod r, {
  required bool forecastEnabled,
}) => [
  for (final chip in chartAskChips[chart] ?? const <ChartAskChip>[])
    if (!_currentMonthOnly(chip) || r.isCurrentCycle)
      if (chip != ChartAskChip.monthEndLeft || forecastEnabled) chip,
];

/// What [chip] asks for a chart showing [r] in currency [code].
ChartAskBinding bindChartAskChip(
  ChartAskChip chip,
  ResolvedChartPeriod r,
  String code,
) => ChartAskBinding(
  intent: chartAskIntent(chip),
  currencyCode: code,
  // Month end has no period slot; the others follow the chart's period (pace
  // is fixed to the current cycle, which is the period when it is shown).
  period: chip == ChartAskChip.monthEndLeft ? null : r.period,
  compareWith: chip == ChartAskChip.compare ? r.previous : null,
);
