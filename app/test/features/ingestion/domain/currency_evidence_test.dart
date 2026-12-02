// T-372 (D-100 1): the pure rules of a card's currency from evidence and of
// re-storing its rows after a correction. Amounts are synthetic.

import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/settings/settings_keys.dart';
import 'package:zaghlol/features/ingestion/domain/currency_evidence.dart';
import 'package:zaghlol/features/transactions/domain/transaction.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

final Currency egp = Currency.of('EGP');
final Currency usd = Currency.of('USD');
final Currency eur = Currency.of('EUR');

Money m(Currency c, int minor) => Money(c, minor);

void main() {
  group('currencyEvidenceOf', () {
    CurrencyEvidence? of({
      TxnDirection? direction = TxnDirection.expense,
      Money? amount,
      Money? original,
      Money? balance,
      Money? available,
      Currency? home,
    }) => currencyEvidenceOf(
      home: home ?? egp,
      direction: direction,
      amount: amount,
      original: original,
      balance: balance,
      available: available,
      atMs: 7,
    );

    test('a balance or a limit is strong, in its own currency', () {
      final b = of(amount: m(usd, 100), balance: m(egp, 5));
      expect(b!.currency, egp);
      expect(b.isStrong, isTrue);
      expect(b.atMs, 7);
      final a = of(direction: null, available: m(usd, 5));
      expect(a!.currency, usd);
      expect(a.isStrong, isTrue);
      // Both: the balance's (the one recorded).
      expect(of(balance: m(usd, 1), available: m(egp, 1))!.currency, usd);
    });

    test('the billed amount beside an original in another currency is '
        'strong', () {
      final e = of(amount: m(egp, 155000), original: m(usd, 3100));
      expect(e!.currency, egp);
      expect(e.isStrong, isTrue);
    });

    test('a foreign-only purchase or refund says nothing', () {
      expect(of(amount: m(usd, 3100)), isNull);
      expect(of(direction: TxnDirection.refund, amount: m(usd, 3100)), isNull);
    });

    test('a home-currency purchase and any other direction are weak', () {
      final p = of(amount: m(egp, 100));
      expect(p!.currency, egp);
      expect(p.isStrong, isFalse);
      final i = of(direction: TxnDirection.transferIn, amount: m(usd, 50000));
      expect(i!.currency, usd);
      expect(i.isStrong, isFalse);
    });

    test('nothing stated: null; zero and negative balances still count', () {
      expect(of(direction: null), isNull);
      expect(of(amount: null), isNull);
      expect(of(direction: null, balance: m(egp, 0))!.currency, egp);
      expect(of(direction: null, balance: m(usd, -500))!.currency, usd);
    });

    test('an unknown home: a plain amount is weak evidence', () {
      final e = currencyEvidenceOf(
        home: null,
        direction: TxnDirection.expense,
        amount: m(usd, 1),
        original: null,
        balance: null,
        available: null,
        atMs: 0,
      );
      expect(e!.currency, usd);
      expect(e.isStrong, isFalse);
    });
  });

  test('isForeignOnly', () {
    bool f(
      Money amount, {
      Money? original,
      Money? balance,
      Money? available,
      TxnDirection direction = TxnDirection.expense,
      Currency? home,
    }) => isForeignOnly(
      home: home ?? egp,
      direction: direction,
      amount: amount,
      original: original,
      balance: balance,
      available: available,
    );
    expect(f(m(usd, 1)), isTrue);
    expect(f(m(usd, 1), direction: TxnDirection.refund), isTrue);
    expect(f(m(egp, 1)), isFalse);
    expect(f(m(usd, 1), original: m(eur, 1)), isFalse);
    expect(f(m(usd, 1), balance: m(usd, 1)), isFalse);
    expect(f(m(usd, 1), available: m(egp, 1)), isFalse);
    expect(f(m(usd, 1), direction: TxnDirection.transferIn), isFalse);
    expect(
      isForeignOnly(
        home: null,
        direction: TxnDirection.expense,
        amount: m(usd, 1),
        original: null,
        balance: null,
        available: null,
      ),
      isFalse,
    );
  });

  group('newAccountCurrencyOf', () {
    CurrencyEvidence strong(Currency c, int at) =>
        CurrencyEvidence(c, EvidenceStrength.strong, at);
    CurrencyEvidence weak(Currency c) =>
        CurrencyEvidence(c, EvidenceStrength.weak, 0);

    test('no evidence: home, assumed', () {
      expect(newAccountCurrencyOf(egp, const []), (
        currency: egp,
        assumed: true,
      ));
    });

    test('the newest strong evidence wins, not assumed; beats weak', () {
      expect(
        newAccountCurrencyOf(egp, [
          weak(usd),
          strong(usd, 1),
          strong(eur, 9),
          strong(egp, 5),
        ]),
        (currency: eur, assumed: false),
      );
    });

    test('weak evidence in one currency: that one, assumed; mixed: home', () {
      expect(newAccountCurrencyOf(egp, [weak(usd), weak(usd)]), (
        currency: usd,
        assumed: true,
      ));
      expect(newAccountCurrencyOf(egp, [weak(usd), weak(eur)]), (
        currency: egp,
        assumed: true,
      ));
    });
  });

  group('restorePlanOf', () {
    RestoreRow row(
      Money amount, {
      Money? original,
      bool estimated = false,
      FxRateSource? source,
      bool typed = false,
      bool locked = false,
      bool exchange = false,
    }) => RestoreRow(
      amount: amount,
      original: original,
      estimated: estimated,
      rateSource: source,
      locked: locked,
      userTyped: typed,
      exchangeLeg: exchange,
    );

    test('a daily estimate whose original is the new currency is native', () {
      final p = restorePlanOf(
        row(
          m(egp, 155000),
          original: m(usd, 3100),
          estimated: true,
          source: FxRateSource.daily,
        ),
        to: usd,
        home: egp,
      );
      expect(p, isA<RestoreNative>());
      expect((p as RestoreNative).amount, m(usd, 3100));
    });

    test('a daily estimate is converted again from its original into a third '
        'currency', () {
      final p = restorePlanOf(
        row(
          m(egp, 155000),
          original: m(usd, 3100),
          estimated: true,
          source: FxRateSource.daily,
        ),
        to: eur,
        home: egp,
      );
      expect((p as RestoreConvert).foreign, m(usd, 3100));
    });

    test('a plain foreign row is converted (categorised or not, FU-457); a '
        'user-typed one only asked', () {
      expect(
        (restorePlanOf(
          row(m(usd, 3100)),
          to: egp,
          home: egp,
        ) as RestoreConvert).foreign,
        m(usd, 3100),
      );
      final v = restorePlanOf(
        row(m(usd, 3100), typed: true),
        to: egp,
        home: egp,
      );
      expect((v as RestoreKeep).askRate, isTrue);
    });

    test('a row in the new currency is native; its item is answered', () {
      final p = restorePlanOf(row(m(usd, 3100)), to: usd, home: egp);
      expect((p as RestoreKeep).resolveAsk, isTrue);
    });

    test('home-currency rows, bank/user exact rows and locked rows stay', () {
      final home = restorePlanOf(row(m(egp, 20000)), to: usd, home: egp);
      expect((home as RestoreKeep).askRate, isFalse);
      final bank = restorePlanOf(
        row(m(egp, 155000), original: m(usd, 3100), source: FxRateSource.bank),
        to: usd,
        home: egp,
      );
      expect((bank as RestoreKeep).askRate, isFalse);
      final user = restorePlanOf(
        row(m(eur, 100), original: m(usd, 3100), source: FxRateSource.user),
        to: usd,
        home: egp,
      );
      // Left foreign to both the card and the bank: asked, never silent.
      expect((user as RestoreKeep).askRate, isTrue);
      final locked = restorePlanOf(
        row(m(usd, 3100), locked: true),
        to: egp,
        home: egp,
      );
      expect((locked as RestoreKeep).askRate, isTrue);
    });
  });

  group('T-375: exchange legs and pair kinds', () {
    test('an exchange leg inside the account is kept, with no item', () {
      final p = restorePlanOf(
        RestoreRow(
          amount: m(usd, 10000),
          original: null,
          estimated: false,
          rateSource: null,
          locked: false,
          exchangeLeg: true,
        ),
        to: egp,
        home: egp,
      );
      expect((p as RestoreKeep).askRate, isFalse);
      expect(p.resolveAsk, isFalse);
    });

    test('legs in two currencies: cross_currency; one currency again: a '
        'cross_currency pair becomes manual; one-sided: unchanged', () {
      expect(
        pairKindAfterRestore('auto', leg: egp, other: usd),
        'cross_currency',
      );
      expect(
        pairKindAfterRestore('card_settlement', leg: egp, other: usd),
        'cross_currency',
      );
      expect(
        pairKindAfterRestore('cross_currency', leg: egp, other: usd),
        isNull,
      );
      expect(
        pairKindAfterRestore('cross_currency', leg: egp, other: egp),
        'manual',
      );
      expect(pairKindAfterRestore('auto', leg: egp, other: egp), isNull);
      expect(pairKindAfterRestore('auto', leg: egp, other: null), isNull);
      expect(
        pairKindAfterRestore('fx_conversion', leg: egp, other: usd),
        isNull,
      );
    });
  });

  group('AccountCurrencyAssumedCodec', () {
    test('round trip with ids holding , = % and Arabic', () {
      final v = {'inst:بنك,=%': 'EGP', 'id00001': 'USD'};
      final text = Settings.accountCurrencyAssumed.format(v);
      expect(Settings.accountCurrencyAssumed.parse(text), v);
    });

    test('bad text reads as empty (nothing assumed)', () {
      for (final bad in ['x', 'a=usd', '=EGP', 'a=EGPP', 'a=EG']) {
        expect(Settings.accountCurrencyAssumed.parse(bad), isEmpty);
      }
      expect(Settings.accountCurrencyAssumed.parse(null), isEmpty);
      expect(Settings.accountCurrencyAssumed.parse(''), isEmpty);
    });

    test('more than the cap reads as empty', () {
      final text = [
        for (var i = 0; i <= AccountCurrencyAssumedCodec.maxEntries; i++)
          'a$i=EGP',
      ].join(',');
      expect(Settings.accountCurrencyAssumed.parse(text), isEmpty);
    });
  });
}
