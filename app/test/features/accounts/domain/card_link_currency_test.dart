// T-310 (D-98): a card links only to an account of its own currency; a
// multi-currency account takes any. Synthetic data.

import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/features/accounts/domain/account.dart';
import 'package:zaghlol/features/accounts/domain/card_link.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

final _t = DateTime.utc(2026, 11, 1);

Account a(String id, AccountKind kind, String cur, {String? inst = 'nbe'}) =>
    Account(
      id: id,
      kind: kind,
      label: id,
      defaultCurrency: Currency.of(cur),
      isHidden: false,
      isDefaultCash: false,
      createdAt: _t,
      updatedAt: _t,
      institutionCode: inst,
    );

void main() {
  final egpCard = a('card', AccountKind.debit, 'EGP');
  final usdCard = a('usdcard', AccountKind.debit, 'USD');

  test('linkCurrencyMismatch: same currency fine, other currency refused', () {
    expect(
      linkCurrencyMismatch(egpCard, a('x', AccountKind.account, 'EGP')),
      isFalse,
    );
    expect(
      linkCurrencyMismatch(egpCard, a('x', AccountKind.account, 'USD')),
      isTrue,
    );
    expect(
      linkCurrencyMismatch(usdCard, a('w', AccountKind.wallet, 'EGP')),
      isTrue,
    );
  });

  test('a multi-currency account takes a card of any currency', () {
    final wise = a('wise', AccountKind.multiCurrency, 'EGP');
    expect(linkCurrencyMismatch(usdCard, wise), isFalse);
    expect(linkCurrencyMismatch(egpCard, wise), isFalse);
  });

  test('orderLinkTargets flags a mismatch, sorts it last and never '
      'suggests it', () {
    final got = orderLinkTargets(
      card: egpCard,
      accounts: [
        a('usd-same-bank', AccountKind.account, 'USD'),
        a('egp-other-bank', AccountKind.account, 'EGP', inst: 'cib'),
      ],
    );
    expect(
      [for (final t in got) t.account.id],
      ['egp-other-bank', 'usd-same-bank'],
    );
    expect(got.last.currencyMismatch, isTrue);
    expect(got.last.sameBank, isTrue);
    expect(got.last.isSuggestion, isFalse);
    expect(got.first.currencyMismatch, isFalse);
  });
}
