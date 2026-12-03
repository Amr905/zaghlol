// QA round 3 (2026-12-03): the worked examples of ask-llm.md §3.2-3.4a,
// checked from the SRS text (not from the code). Synthetic prices.

import 'package:test/test.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

final _egp = Currency.of('EGP');
final _usd = Currency.of('USD');
Money _e(String s) => Money.parse(s, _egp);

void main() {
  test('§3.2: dining avg 3,200 over 3 periods, cut 50 % for 12 months '
      '= EGP 19,200.00', () {
    final r = whatIfCut(
      spendPerFullPeriod: [_e('3000.00'), _e('3200.00'), _e('3400.00')],
      mode: const WhatIfPercent(50),
      months: 12,
    ) as WhatIfCutResult;
    expect(r.base, _e('3200.00'));
    expect(r.monthlySaving, _e('1600.00'));
    expect(r.total, _e('19200.00'));
    expect(r.basisPeriods, 3);
  });

  test('§3.2: only the last 3 full periods are averaged', () {
    final r = whatIfCut(
      spendPerFullPeriod: [
        _e('9999.00'),
        _e('3000.00'),
        _e('3200.00'),
        _e('3400.00'),
      ],
      mode: const WhatIfPercent(100),
      months: 1,
    ) as WhatIfCutResult;
    expect(r.base, _e('3200.00'));
  });

  test('§3.2: an amount cut above the base is capped to the base', () {
    final r = whatIfCut(
      spendPerFullPeriod: [_e('500.00')],
      mode: WhatIfAmount(_e('800.00')),
      months: 2,
    ) as WhatIfCutResult;
    expect(r.monthlySaving, _e('500.00'));
    expect(r.capped, isTrue);
    expect(r.basisPeriods, 1);
  });

  test('EC-23: no full period -> not enough data, never a number', () {
    expect(
      whatIfCut(
        spendPerFullPeriod: const [],
        mode: const WhatIfPercent(10),
        months: 12,
      ),
      isA<NotEnoughData>(),
    );
  });

  test('§3.2 PL-WHATIF-SAVE: 750 x 24 months, no interest', () {
    expect(whatIfSave(amount: _e('750.00'), months: 24), _e('18000.00'));
  });

  group('§3.4a bands (G = 0.25 g of 21K)', () {
    final gold = GoldQuote(
      karat: 21,
      pricePerGram: _e('4000.00'), // G = 1,000.00
      asOf: DateTime.utc(2026, 12, 3),
    );
    final t = InvestThresholds.defaults();
    test('S <= 0 -> nothing saved', () {
      expect(investBand(_e('0.00'), gold, t), InvestBand.nothingSaved);
      expect(investBand(_e('-5.00'), gold, t), InvestBand.nothingSaved);
    });
    test('0 < S <= 100 -> small (no instruments)', () {
      expect(investBand(_e('100.00'), gold, t), InvestBand.small);
    });
    test('100 < S < G -> stocks in general', () {
      expect(investBand(_e('100.01'), gold, t), InvestBand.stocks);
      expect(investBand(_e('999.99'), gold, t), InvestBand.stocks);
    });
    test('S >= G -> gold', () {
      expect(investBand(_e('1000.00'), gold, t), InvestBand.gold);
    });
    test('no 21K price -> neither stocks nor gold line', () {
      expect(investBand(_e('500.00'), null, t), InvestBand.goldUnknown);
    });
    test('non-EGP S is never compared against EGP bands', () {
      expect(
        investBand(Money.parse('50.00', _usd), gold, t),
        isNot(InvestBand.small),
      );
    });
  });
}
