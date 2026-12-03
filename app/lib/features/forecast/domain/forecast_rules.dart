// T-388: the small pure rules of the forecast read model (FR-FCST-05,
// BR-FCST-02). Integer minor units; no double. Nothing here logs.

import 'package:zaghlol_domain/zaghlol_domain.dart';

/// A reported balance older than this many days is stale (A-72).
const int forecastBalanceMaxAgeDays = 7;

/// Full periods the everyday average needs (BR-FCST-02).
const int forecastEverydayPeriods = 3;

/// One reported balance of a counted account, in the forecast's currency.
final class ForecastBalance {
  const ForecastBalance({this.minor, this.asOfUtcMs});

  /// Null: the account has no (known) balance in this currency.
  final int? minor;
  final int? asOfUtcMs;
}

/// The sum of [balances] when every one is known and at most
/// [forecastBalanceMaxAgeDays] old at [nowUtcMs]; otherwise null (the caller
/// falls back to the budget left). No balance at all is null too.
Money? freshBalanceStart(
  Iterable<ForecastBalance> balances,
  Currency currency,
  int nowUtcMs,
) {
  const maxAgeMs = forecastBalanceMaxAgeDays * 86400000;
  var sum = Money.zero(currency);
  var any = false;
  for (final b in balances) {
    final minor = b.minor;
    final asOf = b.asOfUtcMs;
    if (minor == null || asOf == null) return null;
    if (nowUtcMs - asOf > maxAgeMs) return null;
    sum += Money.fromStorage(minor, currency.code);
    any = true;
  }
  return any ? sum : null;
}

/// floor([totalMinor] / [days]), never below zero; zero without days.
int everydayFloor(int totalMinor, int days) {
  if (days <= 0 || totalMinor <= 0) return 0;
  return totalMinor ~/ days;
}

/// The horizon's last day: the period's end, at least [today], at most
/// `maxForecastDays` days from it.
CivilDate forecastLastDay(CivilDate today, CivilDate periodEnd) {
  final cap = today.plusDays(maxForecastDays - 1);
  if (periodEnd < today) return today;
  return periodEnd > cap ? cap : periodEnd;
}
