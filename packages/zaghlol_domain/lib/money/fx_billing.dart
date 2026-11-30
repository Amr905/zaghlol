// T-309 (D-97): a purchase in another currency on a card or account in its
// own currency is counted in the account's currency. Pure Dart, integers
// only (BigInt for the products), nothing here logs.
//
// One rate convention, the same as `fx_rates`: `1 original = rateE9 / 1e9
// account currency`, both in major units. The rate implied by a bank's two
// amounts is `impliedRateE9(original, billed)` (transfers/transfer_matching). Each currency keeps its own ISO
// exponent (EGP 2, KWD 3, JPY 0).

import 'currency.dart';
import 'money.dart';
import 'rounding.dart';

/// Where a stored conversion rate came from (`transactions.fx_rate_source`).
enum FxRateSource {
  /// The bank stated both amounts; the rate is their ratio (exact).
  bank('bank'),

  /// Today's daily rate from the price feed; the amount is an estimate (≈)
  /// until the bank confirms it.
  daily('daily'),

  /// The user typed the billed amount or the rate (exact).
  user('user');

  const FxRateSource(this.code);

  /// The stored value.
  final String code;

  /// The source for a stored code, or null for NULL / an unknown code.
  static FxRateSource? tryCode(String? code) {
    for (final s in values) {
      if (s.code == code) return s;
    }
    return null;
  }
}

/// Largest storable rate (the `fx_rate_e9` CHECK bound).
const int maxFxRateE9 = Money.maxMinor;

final BigInt _e9 = BigInt.from(1000000000);

BigInt _pow10(int n) {
  var v = BigInt.one;
  for (var i = 0; i < n; i++) {
    v *= BigInt.from(10);
  }
  return v;
}

/// [original] converted to [target] at [rateE9], rounded half up (away from
/// zero) to [target]'s exponent. Null when the rate is not positive, the
/// currencies are the same, the original is not positive, or the result is
/// zero or out of the [Money] range (never a guess).
Money? convertAtRate(Money original, Currency target, int rateE9) {
  if (rateE9 <= 0 || rateE9 > maxFxRateE9) return null;
  if (original.currency == target || !original.isPositive) return null;
  final numerator =
      BigInt.from(original.minor) *
      BigInt.from(rateE9) *
      _pow10(target.exponent);
  final den = _pow10(original.currency.exponent) * _e9;
  final q = roundDiv(numerator, den, MoneyRounding.halfAwayFromZero);
  if (q <= BigInt.zero || q > BigInt.from(Money.maxMinor)) return null;
  return Money(target, q.toInt());
}

/// The inverse of a rate (`1 / (rateE9 / 1e9)`, as e9), rounded half up.
/// Null for a non-positive input or a result out of range.
int? inverseRateE9(int rateE9) {
  if (rateE9 <= 0) return null;
  final q = roundDiv(
    _e9 * _e9,
    BigInt.from(rateE9),
    MoneyRounding.halfAwayFromZero,
  );
  if (q <= BigInt.zero || q > BigInt.from(maxFxRateE9)) return null;
  return q.toInt();
}

final RegExp _rateText = RegExp(r'^([0-9]{1,9})(?:\.([0-9]{1,9}))?$');

/// A rate typed by the user, already digit-normalised (ASCII digits and
/// `.`), as e9. Null for anything else, zero, or more than 9 decimals.
int? parseRateE9(String text) {
  final m = _rateText.firstMatch(text.trim());
  if (m == null) return null;
  final whole = int.parse(m[1]!);
  final frac = (m[2] ?? '').padRight(9, '0');
  final v = whole * 1000000000 + int.parse(frac);
  return v <= 0 || v > maxFxRateE9 ? null : v;
}

/// A rate as plain ASCII text: at least [minDecimals] decimals, more only
/// when the rate needs them (trailing zeros past [minDecimals] dropped), at
/// most [maxDecimals] (rounded half up). `50000000000` → `50.00`;
/// `49567000000` → `49.567`; with `maxDecimals: 2`, `50322580645` → `50.32`.
String rateE9Text(int rateE9, {int minDecimals = 2, int maxDecimals = 9}) {
  final cut = maxDecimals.clamp(0, 9);
  var v = rateE9;
  if (cut < 9) {
    final step = _pow10(9 - cut).toInt();
    v =
        roundDiv(
          BigInt.from(rateE9),
          BigInt.from(step),
          MoneyRounding.halfAwayFromZero,
        ).toInt() *
        step;
  }
  final whole = v ~/ 1000000000;
  var frac = (v % 1000000000).toString().padLeft(9, '0').substring(0, cut);
  final keep = minDecimals.clamp(0, cut);
  while (frac.length > keep && frac.endsWith('0')) {
    frac = frac.substring(0, frac.length - 1);
  }
  return frac.isEmpty ? '$whole' : '$whole.$frac';
}
