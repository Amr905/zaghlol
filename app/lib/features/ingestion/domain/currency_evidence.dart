// T-372 (D-100 1): the currency of a card or account from what its messages
// say (design note in docs/04-tasks/tasks/T-372.md). Pure Dart: no Flutter,
// no Drift, no I/O. Nothing here logs (amounts and last-4 are financial
// data).

import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../transactions/domain/transaction.dart';

/// How much one message says about its account's currency.
enum EvidenceStrength {
  /// An amount with no original pair (not a purchase foreign to the bank).
  weak,

  /// A balance, an available or credit limit, or the billed amount of a
  /// purchase that states its original in another currency.
  strong,
}

/// One message's word on its account's currency.
final class CurrencyEvidence {
  const CurrencyEvidence(this.currency, this.strength, this.atMs);

  final Currency currency;
  final EvidenceStrength strength;

  /// When the message's event happened (UTC ms); the newest strong one wins.
  final int atMs;

  bool get isStrong => strength == EvidenceStrength.strong;
}

/// Purchases and refunds: the directions whose amount may be in a currency
/// other than the card's (D-97).
const Set<TxnDirection> kFxDirections = {
  TxnDirection.expense,
  TxnDirection.refund,
};

/// What one message says about its account's currency, or null when it says
/// nothing. [home] is the institution's home currency (null: unknown).
/// [direction] is null for a balance-only message.
///
/// - A [balance] or [available] (limit) is strong: an account states its
///   balance and limit in its own currency. Two figures in different
///   currencies: the balance's (it is the one recorded).
/// - The billed [amount] of a purchase or refund that states an [original]
///   in another currency is strong: the bank says what it charged the card
///   in.
/// - Any other [amount] is weak, except a purchase or refund foreign to
///   [home] with no original: that is the ambiguous case itself (a USD
///   subscription on an EGP card), never evidence.
CurrencyEvidence? currencyEvidenceOf({
  required Currency? home,
  required TxnDirection? direction,
  required Money? amount,
  required Money? original,
  required Money? balance,
  required Money? available,
  required int atMs,
}) {
  final stated = balance ?? available;
  if (stated != null) {
    return CurrencyEvidence(stated.currency, EvidenceStrength.strong, atMs);
  }
  if (amount == null || direction == null) return null;
  final fx = kFxDirections.contains(direction);
  if (fx && original != null && original.currency != amount.currency) {
    return CurrencyEvidence(amount.currency, EvidenceStrength.strong, atMs);
  }
  if (fx && original == null && home != null && amount.currency != home) {
    return null;
  }
  return CurrencyEvidence(amount.currency, EvidenceStrength.weak, atMs);
}

/// True when a purchase or refund on an account first seen through it does
/// not say the account's currency: no original pair and an amount foreign
/// to [home], with no balance or limit beside it.
bool isForeignOnly({
  required Currency? home,
  required TxnDirection direction,
  required Money amount,
  required Money? original,
  required Money? balance,
  required Money? available,
}) =>
    home != null &&
    kFxDirections.contains(direction) &&
    original == null &&
    balance == null &&
    available == null &&
    amount.currency != home;

/// The currency of a new account and whether the app only assumed it.
typedef NewAccountCurrency = ({Currency currency, bool assumed});

/// D-100 (1): the currency of an account first seen through a foreign-only
/// purchase, from [evidence] (other messages of the same account): the
/// newest strong evidence (not assumed); else weak evidence when it all
/// names one currency (assumed); else [home] (assumed).
NewAccountCurrency newAccountCurrencyOf(
  Currency home,
  Iterable<CurrencyEvidence> evidence,
) {
  CurrencyEvidence? strong;
  final weak = <Currency>{};
  for (final e in evidence) {
    if (e.isStrong) {
      if (strong == null || e.atMs > strong.atMs) strong = e;
    } else {
      weak.add(e.currency);
    }
  }
  if (strong != null) return (currency: strong.currency, assumed: false);
  if (weak.length == 1) return (currency: weak.single, assumed: true);
  return (currency: home, assumed: true);
}

/// What a correction does to one stored purchase or refund of an account
/// whose currency changes to [to] (see [restorePlanOf]).
sealed class RestorePlan {
  const RestorePlan();
}

/// Leave the row as it is.
final class RestoreKeep extends RestorePlan {
  const RestoreKeep({this.askRate = false, this.resolveAsk = false});

  /// The row stays in a currency foreign to both the account and the bank:
  /// an `fxRateMissing` item asks for the billed amount (never silent).
  final bool askRate;

  /// The row is in the account's currency now: its open `fxRateMissing`
  /// item is answered.
  final bool resolveAsk;
}

/// The original is the account's currency now: stored as it, exact, FX
/// fields cleared.
final class RestoreNative extends RestorePlan {
  const RestoreNative(this.amount);
  final Money amount;
}

/// Convert [foreign] into the account's currency at the daily rate (an
/// estimate), or keep [foreign] with an item when there is no rate.
final class RestoreConvert extends RestorePlan {
  const RestoreConvert(this.foreign);
  final Money foreign;
}

/// The facts of one stored row a correction looks at.
final class RestoreRow {
  const RestoreRow({
    required this.amount,
    required this.original,
    required this.estimated,
    required this.rateSource,
    required this.locked,
    this.userTyped = false,
    this.exchangeLeg = false,
  });

  final Money amount;
  final Money? original;
  final bool estimated;
  final FxRateSource? rateSource;

  /// With offset links or split participants, or in a transfer pair whose
  /// leg can't change here: its amount or currency stays.
  final bool locked;

  /// T-375 (FU-457): the user entered the row (manual, voice): its amount
  /// is the user's word. A category or note edit alone is not this.
  final bool userTyped;

  /// T-375: a leg of an exchange inside the account itself (both amounts
  /// stated on purpose): kept, no item.
  final bool exchangeLeg;
}

/// D-100 (1), the T-309 rules applied again after the account's currency
/// became [to]. [home] is the institution's home currency. Used for
/// purchases and refunds (T-372) and, since T-375 (D-101 2), for income
/// and transfer legs too.
/// - A daily-rate estimate is re-stored from its original: native when the
///   original is in [to], else converted again.
/// - A row in a currency foreign to [home] and to [to] is converted; one
///   whose amount the user typed only gets the item.
/// - A row in [to] is native (an open item is answered).
/// - Bank or user exact rows and home-currency rows stay (D-97 exception).
/// - An exchange leg inside the account stays, silently.
RestorePlan restorePlanOf(
  RestoreRow row, {
  required Currency to,
  Currency? home,
}) {
  final original = row.original;
  final foreignToBoth =
      row.amount.currency != to && row.amount.currency != home;
  if (row.exchangeLeg) return const RestoreKeep();
  if (row.locked) return RestoreKeep(askRate: foreignToBoth);
  if (row.estimated &&
      row.rateSource == FxRateSource.daily &&
      original != null &&
      original.currency != row.amount.currency) {
    if (original.currency == to) return RestoreNative(original);
    if (row.amount.currency == to) return const RestoreKeep();
    return RestoreConvert(original);
  }
  if (original != null || row.rateSource != null) {
    // An exact bank or user amount: the bank's or the user's word.
    return RestoreKeep(askRate: foreignToBoth);
  }
  if (row.amount.currency == to) return const RestoreKeep(resolveAsk: true);
  if (!foreignToBoth) return const RestoreKeep();
  if (row.userTyped) return const RestoreKeep(askRate: true);
  return RestoreConvert(row.amount);
}

/// `transfer_pairs.kind` codes [pairKindAfterRestore] reads and returns
/// (the same strings as the pair table; kept here so this file stays free
/// of the database layer).
abstract final class RestorePairKind {
  static const String manual = 'manual';
  static const String fxConversion = 'fx_conversion';
  static const String crossCurrency = 'cross_currency';
}

/// T-375 (D-101 2, D-28/D-29): the kind of a transfer pair after its leg
/// on the corrected card was re-stored in [leg]'s currency, or null when it
/// stays [kind]. [other] is the other leg's currency (null: one-sided, or
/// the other leg is deleted). Two currencies make a cross-currency
/// transfer; one currency again turns a `cross_currency` pair (only ever
/// made by the user) into `manual`. An `fx_conversion` pair is never
/// re-stored, so never changed here.
String? pairKindAfterRestore(
  String kind, {
  required Currency leg,
  required Currency? other,
}) {
  if (other == null || kind == RestorePairKind.fxConversion) return null;
  if (other != leg) {
    return kind == RestorePairKind.crossCurrency
        ? null
        : RestorePairKind.crossCurrency;
  }
  return kind == RestorePairKind.crossCurrency ? RestorePairKind.manual : null;
}
