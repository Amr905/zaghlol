// QA round 3 (2026-12-03): PL-SUGGEST never suggests cutting an essential
// category (ask-llm.md 3.3, Q-25: rent, bills, groceries, health, education,
// fees, debt, work transport). Written from the SRS; category ids are the
// seeded catalogue's (app/assets/catalog/catalog_seed.json.gz), where rent is
// part of `housing` ("Housing, Rent & Home") and there is no `rent` id.
//
// BUG-024 (fixed in the QA batch of 3 Dec): the default essential set held
// codes the catalogue does not have.

import 'package:test/test.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

final _egp = Currency.of('EGP');
Money _e(String s) => Money.parse(s, _egp);

/// Strictly rising and the last period 50 % above the 3-period average:
/// both S1 and S3 fire for a non-essential category.
CategorySpend _rising(String id, String name) => CategorySpend(
  id: id,
  name: name,
  periods: [_e('4000.00'), _e('6000.00'), _e('11000.00')],
);

void main() {
  test('rent (sys:housing in the catalogue) is never suggested for a cut', () {
    final out = suggestSavings(
      inputs: [
        SuggestInputs(
          currency: _egp,
          categories: [_rising('sys:housing', 'Housing, Rent & Home')],
        ),
      ],
    );
    expect(
      out.single.suggestions.map((s) => s.categoryId),
      isNot(contains('sys:housing')),
    );
  });

  test('control: a non-essential category (sys:dining) is suggested', () {
    final out = suggestSavings(
      inputs: [
        SuggestInputs(
          currency: _egp,
          categories: [_rising('sys:dining', 'Dining')],
        ),
      ],
    );
    expect(
      out.single.suggestions.map((s) => s.categoryId),
      contains('sys:dining'),
    );
  });

  test('every seeded essential (needs/obligations except transport) is '
      'protected', () {
    // Catalogue codes in the needs/obligations buckets that the Q-25 list
    // names: groceries, bills, housing (rent), health, education, debt, fees.
    for (final code in const [
      'groceries',
      'bills',
      'housing',
      'health',
      'education',
      'debt',
      'fees',
    ]) {
      final out = suggestSavings(
        inputs: [
          SuggestInputs(
            currency: _egp,
            categories: [_rising('sys:$code', code)],
          ),
        ],
      );
      expect(
        out.single.suggestions,
        isEmpty,
        reason: 'sys:$code was suggested',
      );
    }
  });
}
