// T-309 (D-97): the integer FX billing math. Synthetic amounts only.

import 'package:test/test.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

void main() {
  final egp = Currency.of('EGP');
  final usd = Currency.of('USD');
  final kwd = Currency.of('KWD');
  final jpy = Currency.of('JPY');
  const r50 = 50000000000; // 50.00

  group('convertAtRate', () {
    test('USD 31.00 at 50.00 is EGP 1,550.00 exactly', () {
      expect(convertAtRate(Money(usd, 3100), egp, r50), Money(egp, 155000));
    });

    test('rounds half up to the target exponent', () {
      // 0.01 USD at 49.505 = 0.49505 EGP → 0.50 (half up).
      expect(convertAtRate(Money(usd, 1), egp, 49505000000), Money(egp, 50));
      // 0.01 USD at 49.5049 → 0.495049 → 0.50; at 49.4 → 0.494 → 0.49.
      expect(convertAtRate(Money(usd, 1), egp, 49400000000), Money(egp, 49));
    });

    test('keeps each exponent: KWD (3) → EGP (2), USD → JPY (0)', () {
      // 1.250 KWD at 160.123 EGP = 200.15375 → 200.15.
      expect(
        convertAtRate(Money(kwd, 1250), egp, 160123000000),
        Money(egp, 20015),
      );
      // 10.00 USD at 150.5 JPY = 1505 JPY.
      expect(
        convertAtRate(Money(usd, 1000), jpy, 150500000000),
        Money(jpy, 1505),
      );
    });

    test('no result for a bad rate, zero, same currency or overflow', () {
      expect(convertAtRate(Money(usd, 3100), egp, 0), isNull);
      expect(convertAtRate(Money(usd, 3100), egp, -1), isNull);
      expect(convertAtRate(Money(usd, 0), egp, r50), isNull);
      expect(convertAtRate(Money(egp, 3100), egp, r50), isNull);
      expect(convertAtRate(Money(usd, 1), egp, 1), isNull); // rounds to 0
      expect(convertAtRate(Money(usd, Money.maxMinor), egp, r50), isNull);
    });
  });

  group('impliedRateE9', () {
    test('the bank rate of USD 31.00 / EGP 1,550.00 is 50.00', () {
      expect(impliedRateE9(Money(usd, 3100), Money(egp, 155000)), r50);
    });

    test('a non-terminating ratio rounds half up at 1e-9', () {
      // 1,000.00 EGP / 3.00 USD = 333.333333333...
      expect(impliedRateE9(Money(usd, 300), Money(egp, 100000)), 333333333333);
    });

    test('converting back at the implied rate gives the billed amount', () {
      final o = Money(usd, 1999);
      final b = Money(egp, 98753);
      final r = impliedRateE9(o, b)!;
      expect(convertAtRate(o, egp, r), b);
    });

    test('null for zero, same currency', () {
      expect(impliedRateE9(Money(usd, 0), Money(egp, 1)), isNull);
      expect(impliedRateE9(Money(egp, 10), Money(egp, 1)), isNull);
    });
  });

  test('inverseRateE9', () {
    expect(inverseRateE9(r50), 20000000); // 0.02
    expect(inverseRateE9(0), isNull);
  });

  group('parseRateE9 / rateE9Text', () {
    test('reads plain decimals up to 9 places', () {
      expect(parseRateE9('50'), r50);
      expect(parseRateE9('49.5'), 49500000000);
      expect(parseRateE9(' 0.000000001 '), 1);
    });

    test('refuses zero, junk, commas and more than 9 decimals', () {
      for (final s in [
        '0',
        '0.0',
        '',
        'abc',
        '1,5',
        '-3',
        '1.0000000001',
        '.5',
      ]) {
        expect(parseRateE9(s), isNull, reason: s);
      }
    });

    test('formats with 2 decimals, more only when needed', () {
      expect(rateE9Text(r50), '50.00');
      expect(rateE9Text(49567000000), '49.567');
      expect(rateE9Text(333333333333), '333.333333333');
      expect(rateE9Text(50322580645, maxDecimals: 2), '50.32');
      expect(rateE9Text(49995000000, maxDecimals: 2), '50.00');
      expect(rateE9Text(150500000000, minDecimals: 0, maxDecimals: 0), '151');
    });
  });

  test('FxRateSource codes round-trip', () {
    for (final s in FxRateSource.values) {
      expect(FxRateSource.tryCode(s.code), s);
    }
    expect(FxRateSource.tryCode(null), isNull);
    expect(FxRateSource.tryCode('x'), isNull);
  });
}
