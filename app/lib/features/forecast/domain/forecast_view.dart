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
