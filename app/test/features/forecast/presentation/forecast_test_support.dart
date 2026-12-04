// T-389: synthetic data and provider overrides for the S-26 tests.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:zaghlol/features/forecast/data/forecast_providers.dart';
import 'package:zaghlol/features/forecast/domain/forecast_view.dart';
import 'package:zaghlol/features/insights/presentation/charts/charts_providers.dart';
import 'package:zaghlol/features/insights/presentation/v2/overview_providers.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

final fEgp = Currency.of('EGP');
final fUsd = Currency.of('USD');
Money egpM(int major) => Money(fEgp, major * 100);

final today = CivilDate(2026, 11, 17);

/// A week to payday with a tight Saturday (valU + internet), one overdue due
/// stuck on day 0 and a certificate payout.
ForecastView sampleView({
  bool low = true,
  ForecastStartSource source = ForecastStartSource.balances,
  EverydaySource everyday = EverydaySource.lastThreePeriods,
  bool overdue = true,
}) {
  final result = buildForecast(
    start: egpM(2700),
    today: today,
    lastDay: CivilDate(2026, 11, 23),
    dues: [
      ForecastItem(
        id: 'due:netflix:2026-11-19',
        date: CivilDate(2026, 11, 19),
        amount: egpM(200),
        label: 'Netflix',
      ),
      ForecastItem(
        id: 'due:valu:2026-11-21',
        date: CivilDate(2026, 11, 21),
        amount: egpM(1250),
        label: 'valU',
      ),
      ForecastItem(
        id: 'due:net:2026-11-21',
        date: CivilDate(2026, 11, 21),
        amount: egpM(420),
        label: 'Internet bill',
        estimated: true,
      ),
      if (overdue)
        ForecastItem(
          id: 'due:gym:2026-11-03',
          date: today,
          amount: egpM(300),
          label: 'Gym',
          originalDate: CivilDate(2026, 11, 3),
        ),
    ],
    incomes: [
      ForecastItem(
        id: 'cert:c1:2026-11-22',
        date: CivilDate(2026, 11, 22),
        amount: egpM(3375),
        label: 'Certificate payout',
      ),
    ],
    setAside: egpM(0),
    everydayPerDay: egpM(100),
    warnBelow: low ? egpM(1000) : egpM(0),
  );
  return ForecastView(
    result: result,
    start: egpM(2700),
    startSource: source,
    everydayPerDay: egpM(100),
    everydaySource: everyday,
    setAside: egpM(0),
    warnBelow: low ? egpM(1000) : egpM(0),
    today: today,
    lastDay: CivilDate(2026, 11, 23),
  );
}

List<Override> forecastOverrides(
  ForecastOutcome? outcome, {
  Object? error,
  bool loading = false,
  List<Currency>? currencies,
}) => [
  overviewCurrencyProvider.overrideWith((ref) async => 'EGP'),
  chartsCurrenciesProvider.overrideWith((ref) async => currencies ?? [fEgp]),
  forecastWarnBelowProvider.overrideWith((ref, code) => Stream.value(0)),
  forecastProvider.overrideWith((ref, key) async {
    if (loading) {
      await Future<void>.delayed(const Duration(days: 1));
    }
    if (error != null) throw error;
    return outcome ?? ForecastReady(sampleView());
  }),
];
