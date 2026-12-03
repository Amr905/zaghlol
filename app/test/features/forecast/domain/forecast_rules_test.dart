// T-388: the pure rules of the forecast read model.

import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/features/forecast/domain/forecast_rules.dart';
import 'package:zaghlol/features/forecast/domain/gate.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

void main() {
  final egp = Currency.of('EGP');
  const day = 86400000;
  const now = 1000 * day;

  group('freshBalanceStart', () {
    test('sums fresh balances', () {
      final m = freshBalanceStart(
        [
          const ForecastBalance(minor: 1000, asOfUtcMs: now),
          const ForecastBalance(minor: -250, asOfUtcMs: now - 7 * day),
        ],
        egp,
        now,
      );
      expect(m?.minor, 750);
    });

    test('older than 7 days is stale: null', () {
      expect(
        freshBalanceStart(
          [const ForecastBalance(minor: 1, asOfUtcMs: now - 7 * day - 1)],
          egp,
          now,
        ),
        isNull,
      );
    });

    test('one unknown balance makes the whole start unknown', () {
      expect(
        freshBalanceStart(
          [
            const ForecastBalance(minor: 1000, asOfUtcMs: now),
            const ForecastBalance(),
          ],
          egp,
          now,
        ),
        isNull,
      );
    });

    test('no account at all is null', () {
      expect(freshBalanceStart(const [], egp, now), isNull);
    });
  });

  group('everydayFloor', () {
    test('floors, never negative, zero without days', () {
      expect(everydayFloor(1000, 3), 333);
      expect(everydayFloor(-500, 3), 0);
      expect(everydayFloor(0, 3), 0);
      expect(everydayFloor(1000, 0), 0);
    });
  });

  group('forecastLastDay', () {
    final today = CivilDate(2026, 11, 10);
    test('the period end', () {
      expect(
        forecastLastDay(today, CivilDate(2026, 11, 24)),
        CivilDate(2026, 11, 24),
      );
    });
    test('capped at 35 days', () {
      expect(
        forecastLastDay(today, CivilDate(2027, 3, 1)),
        today.plusDays(maxForecastDays - 1),
      );
    });
    test('a period ending before today gives one day', () {
      expect(forecastLastDay(today, CivilDate(2026, 11, 1)), today);
    });
    test('the last day of the period is today', () {
      expect(forecastLastDay(today, today), today);
    });
  });

  test('the local switch is on (ADR-028)', () {
    expect(ForecastGate.enabled, isTrue);
  });
}
