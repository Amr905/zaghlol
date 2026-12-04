// T-388 (D-103): what the forecast screen reads. Pure Dart, integer minor
// units of ONE currency. Nothing here logs.

import 'package:zaghlol_domain/zaghlol_domain.dart';

/// Where the starting amount came from (FR-FCST-05): the screen always says
/// which one it used.
enum ForecastStartSource {
  /// The fresh known balances of the counted accounts.
  balances,

  /// The period's budget left (balances unknown or older than 7 days).
  budgetLeft,
}

/// Where the everyday figure came from (BR-FCST-02).
enum EverydaySource {
  /// Average of the last 3 full periods.
  lastThreePeriods,

  /// Fewer than 3 full periods: the current period's pace.
  currentPace,
}

/// The forecast of one currency, its start and its inputs.
final class ForecastView {
  const ForecastView({
    required this.result,
    required this.start,
    required this.startSource,
    required this.everydayPerDay,
    required this.everydaySource,
    required this.setAside,
    required this.warnBelow,
    required this.today,
    required this.lastDay,
  });

  final ForecastResult result;
  final Money start;
  final ForecastStartSource startSource;
  final Money everydayPerDay;
  final EverydaySource everydaySource;
  final Money setAside;
  final Money warnBelow;
  final CivilDate today;
  final CivilDate lastDay;
}

/// Why there is no forecast to show (T-405). The screen picks the empty state
/// from it.
enum ForecastEmptyReason {
  /// The forecast is switched off (remote flag).
  disabled,

  /// No fresh balance and no budget in this currency: nothing to start from.
  noStart,

  /// A start exists, but no due, no expected income and no everyday spend
  /// fall in the horizon: there is nothing to project.
  nothingComing,
}

/// What the forecast read returns: a [ForecastReady] view or a
/// [ForecastEmpty] with the reason.
sealed class ForecastOutcome {
  const ForecastOutcome();
}

final class ForecastReady extends ForecastOutcome {
  const ForecastReady(this.view);
  final ForecastView view;
}

final class ForecastEmpty extends ForecastOutcome {
  const ForecastEmpty(this.reason);
  final ForecastEmptyReason reason;
}
