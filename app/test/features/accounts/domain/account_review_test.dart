// T-311 (D-99): the pure rules of the account review. All data synthetic.

import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/settings/settings_keys.dart';
import 'package:zaghlol/features/accounts/domain/account.dart';
import 'package:zaghlol/features/accounts/domain/account_review.dart';
import 'package:zaghlol/features/accounts/domain/card_link.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

final _egp = Currency.of('EGP');
final _usd = Currency.of('USD');
final _after = DateTime.utc(2026, 12, 1);

Account acc(
  String id, {
  AccountKind kind = AccountKind.debit,
  Currency? currency,
  DateTime? created,
  bool hidden = false,
  bool merged = false,
  bool defaultCash = false,
  String inst = 'cib',
  Money? limit,
  String? linkedTo,
}) => Account(
  id: id,
  kind: kind,
  label: 'Card $id',
  defaultCurrency: currency ?? _egp,
  isHidden: hidden,
  isDefaultCash: defaultCash,
  createdAt: created ?? _after,
  updatedAt: created ?? _after,
  institutionCode: inst,
  last4: '1234',
  mergedIntoId: merged ? 'x' : null,
  creditLimit: limit,
  linkedAccountId: linkedTo,
);

void main() {
  group('pendingReview', () {
    test('keeps new live accounts and cards, oldest first', () {
      final r = pendingReview([acc('a'), acc('b')], const {});
      expect([for (final a in r) a.id], ['a', 'b']);
    });

    test('leaves out reviewed, hidden, merged and cash accounts', () {
      final r = pendingReview(
        [
          acc('done'),
          acc('hid', hidden: true),
          acc('mer', merged: true),
          acc('cash', kind: AccountKind.cash),
          acc('dc', defaultCash: true),
          acc('keep'),
        ],
        {'done'},
      );
      expect([for (final a in r) a.id], ['keep']);
    });

    test('existing accounts are pending once; a new one later adds one', () {
      expect(
        [
          for (final a in pendingReview([
            acc('a', created: DateTime.utc(2026, 1, 1)),
          ], {}))
            a.id,
        ],
        ['a'],
      );
      final before = pendingReview([acc('a')], {'a'});
      expect(before, isEmpty);
      final later = pendingReview([acc('a'), acc('n')], {'a'});
      expect([for (final a in later) a.id], ['n']);
      expect(pendingReview([acc('a'), acc('n')], {'a', 'n'}), isEmpty);
    });
  });

  group('reviewFactsOf', () {
    test('counts, newest date and foreign purchase currencies', () {
      final f = reviewFactsOf(
        txnCount: 3,
        billing: _egp,
        recent: [
          (at: DateTime.utc(2026, 11, 2), billed: _egp, original: null),
          (at: DateTime.utc(2026, 11, 9), billed: _egp, original: _usd),
          (at: DateTime.utc(2026, 11, 5), billed: _egp, original: _egp),
        ],
      );
      expect(f.txnCount, 3);
      expect(f.lastAt, DateTime.utc(2026, 11, 9));
      expect(f.foreignCodes, {'USD'});
      expect(f.hasForeign, isTrue);
    });

    test('no transactions: nothing foreign, no date', () {
      final f = reviewFactsOf(txnCount: 0, billing: _egp, recent: const []);
      expect(f.hasForeign, isFalse);
      expect(f.lastAt, isNull);
    });
  });

  group('suggestedLink', () {
    final card = acc('c');
    test('same bank and same currency is suggested', () {
      final t = orderLinkTargets(
        card: card,
        accounts: [
          acc('other', kind: AccountKind.account, inst: 'nbe'),
          acc('mine', kind: AccountKind.account),
        ],
      );
      expect(suggestedLink(t, _egp)?.account.id, 'mine');
    });

    test('same bank in another currency is not suggested', () {
      final t = orderLinkTargets(
        card: card,
        accounts: [acc('usd', kind: AccountKind.account, currency: _usd)],
      );
      expect(suggestedLink(t, _egp), isNull);
    });
  });

  test('currency can be re-labelled only without limit and links', () {
    expect(canRelabelCurrency(acc('a'), holdsLinkedCards: false), isTrue);
    expect(canRelabelCurrency(acc('a'), holdsLinkedCards: true), isFalse);
    expect(
      canRelabelCurrency(acc('a', linkedTo: 'z'), holdsLinkedCards: false),
      isFalse,
    );
    expect(
      canRelabelCurrency(
        acc('a', kind: AccountKind.credit, limit: Money(_egp, 100000)),
        holdsLinkedCards: false,
      ),
      isFalse,
    );
  });

  group('account_review_done setting codec', () {
    final k = Settings.accountReviewDone;
    test('round-trips ids with dashes and colons', () {
      final v = {'0a1b2c3d-1111-4222-8333-444455556666', 'inst:cib'};
      expect(k.parse(k.format(v)), v);
    });
    test('empty and unreadable text read as no ids', () {
      expect(k.parse(''), isEmpty);
      expect(k.parse('bad id!'), isEmpty);
    });
  });

  group('T-312 default name', () {
    Account acc({String label = 'x', String inst = 'nbe', String? last4}) =>
        Account(
          id: 'a',
          kind: AccountKind.debit,
          label: label,
          defaultCurrency: Currency.of('EGP'),
          isHidden: false,
          isDefaultCash: false,
          createdAt: DateTime.utc(2026, 12, 1),
          updatedAt: DateTime.utc(2026, 12, 1),
          institutionCode: inst,
          last4: last4,
        );
    const nbe = (
      nameEn: 'National Bank of Egypt',
      nameAr: 'البنك الأهلي المصري',
    );

    test('registry label becomes the English short name + masked last 4', () {
      expect(
        defaultAccountName(acc(label: nbe.nameAr, last4: '4321'), nbe),
        'NBE ••4321',
      );
      expect(
        defaultAccountName(acc(label: nbe.nameEn, last4: '0912'), nbe),
        'NBE ••0912',
      );
      expect(
        defaultAccountName(acc(label: 'CIB', inst: 'cib', last4: '1111'), (
          nameEn: 'CIB',
          nameAr: 'البنك التجاري الدولي',
        )),
        'CIB ••1111',
      );
    });

    test('combined and long names are shortened to fit 30', () {
      expect(englishShortName('kfh', 'KFH / AUB'), 'KFH');
      final cut = defaultAccountName(
        acc(label: 'A' * 40, inst: 'c', last4: '1234'),
        (nameEn: 'A' * 40, nameAr: 'x'),
      );
      expect(cut.runes.length, lessThanOrEqualTo(30));
      expect(cut.endsWith(' ••1234'), isTrue);
    });

    test('no last 4: the short name alone; a renamed label is kept', () {
      expect(defaultAccountName(acc(label: nbe.nameAr), nbe), 'NBE');
      expect(
        defaultAccountName(acc(label: 'My salary', last4: '4321'), nbe),
        'My salary',
      );
    });

    test('an unknown institution keeps its label', () {
      expect(
        defaultAccountName(acc(label: 'Whatever', last4: '1'), null),
        'Whatever',
      );
    });
  });
}
