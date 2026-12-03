// T-046: the values the ingest use case reads from and writes to the store
// port. Pure Dart; the data layer maps them to rows. Financial data: every
// toString prints a kind or an id only.

import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../transactions/domain/transaction.dart';

/// A stored transaction considered for a merge (dedupe 2, pending/settled).
final class TxnCandidate {
  const TxnCandidate({
    required this.id,
    required this.accountId,
    required this.source,
    required this.status,
    required this.direction,
    required this.amount,
    required this.occurredAtMs,
    required this.tzOffsetMin,
    required this.isUserVerified,
    required this.isDeleted,
    required this.categorySource,
    this.accountLast4,
    this.accountInstitution,
    this.rawReceivedAtMs,
    this.originalAmount,
    this.merchantRaw,
    this.merchantNorm,
    this.counterpartyKind,
    this.counterpartyValue,
    this.referenceNo,
    this.balanceAfterMinor,
    this.parseConfidencePermille,
    this.amountEstimated = false,
    this.fxRateE9,
    this.fxRateSource,
    this.accountCurrency,
    this.fxRateMissing = false,
    this.copyRxMs,
  });

  final String id;

  /// T-372 (FU-417): `received_at` of the newest raw message merged into
  /// this row as a copy from another source or as the bank's confirmation
  /// (foreign-twin candidates only); a copy of THAT message on another
  /// channel is the same purchase.
  final int? copyRxMs;
  final String accountId;

  /// T-309 (FU-416): the account's `default_currency`, when the query
  /// reads it (foreign-twin candidates only).
  final String? accountCurrency;

  /// T-309 (FU-416): a purchase kept in its own currency on an account in
  /// another one because no rate was known (no original, an open
  /// `fxRateMissing` item); a copy with the bank's amount converts it.
  final bool fxRateMissing;

  /// T-309: the amount is a daily-rate estimate (≈) awaiting the bank.
  final bool amountEstimated;

  /// T-309: `transactions.fx_rate_e9`.
  final int? fxRateE9;

  /// T-309: `transactions.fx_rate_source` (null: none).
  final FxRateSource? fxRateSource;

  /// The last-4 of the transaction's account (transactions have none).
  final String? accountLast4;
  final String? accountInstitution;

  /// `transactions.source` code.
  final String source;
  final TxnStatus status;
  final TxnDirection direction;
  final Money amount;
  final Money? originalAmount;
  final int occurredAtMs;
  final int tzOffsetMin;

  /// `received_at` of the transaction's own raw message, if any.
  final int? rawReceivedAtMs;
  final bool isUserVerified;
  final bool isDeleted;
  final CategorySource categorySource;
  final String? merchantRaw;
  final String? merchantNorm;
  final String? counterpartyKind;
  final String? counterpartyValue;
  final String? referenceNo;
  final int? balanceAfterMinor;
  final int? parseConfidencePermille;

  @override
  String toString() => 'TxnCandidate($id)';
}

/// T-372 (D-100 1): a stored row of an account whose currency is being
/// corrected: a purchase or refund, and since T-375 (D-101 2) an income or
/// transfer leg too.
final class RestoreCandidate {
  const RestoreCandidate({
    required this.id,
    required this.amount,
    required this.occurredAtMs,
    required this.tzOffsetMin,
    required this.estimated,
    required this.userVerified,
    required this.locked,
    required this.hasOpenRateItem,
    this.original,
    this.rateE9,
    this.rateSource,
    this.userTyped = false,
    this.pair,
  });

  final String id;
  final Money amount;
  final Money? original;
  final int occurredAtMs;
  final int tzOffsetMin;
  final bool estimated;
  final int? rateE9;
  final FxRateSource? rateSource;
  final bool userVerified;

  /// T-375 (FU-457): the user entered the row (`source` manual or voice).
  final bool userTyped;

  /// With offset links or split participants.
  final bool locked;

  /// An open `fxRateMissing` item exists on the row.
  final bool hasOpenRateItem;

  /// T-375: the transfer pair the row is a leg of, or null.
  final RestorePair? pair;

  @override
  String toString() => 'RestoreCandidate($id)';
}

/// T-375 (D-101 2): the transfer pair of a [RestoreCandidate] and its other
/// leg (null fields: one-sided, or the other leg is deleted).
final class RestorePair {
  const RestorePair({
    required this.id,
    required this.kind,
    this.otherId,
    this.otherAccountId,
    this.otherCurrency,
    this.otherOccurredAtMs,
    this.otherTzOffsetMin,
  });

  final String id;

  /// `transfer_pairs.kind`.
  final String kind;
  final String? otherId;
  final String? otherAccountId;
  final Currency? otherCurrency;
  final int? otherOccurredAtMs;
  final int? otherTzOffsetMin;

  @override
  String toString() => 'RestorePair($id)';
}

/// T-372: whether the user owns an account's currency (never corrected):
/// reviewed in T-311, a credit limit, linked or holding linked cards, or
/// merged away.
final class AccountCurrencyFacts {
  const AccountCurrencyFacts({
    required this.currency,
    required this.userOwned,
    this.institutionCode,
  });

  /// `accounts.default_currency`.
  final String currency;
  final String? institutionCode;
  final bool userOwned;

  @override
  String toString() => 'AccountCurrencyFacts';
}

/// A raw_messages row to insert.
final class RawInsert {
  const RawInsert({
    required this.id,
    required this.channel,
    required this.sender,
    required this.body,
    required this.bodyHash,
    required this.receivedAtMs,
    required this.parseStatus,
    required this.registryVersion,
    required this.createdAtMs,
    this.institutionCode,
    this.simSlot,
    this.templateId,
    this.templateVersion,
  });

  final String id;
  final String channel;
  final String sender;
  final String? institutionCode;

  /// Sensitive: only ever bound as a parameter.
  final String body;
  final String bodyHash;
  final int receivedAtMs;
  final int? simSlot;

  /// `parsed`, `review` or `reparse_pending`.
  final String parseStatus;
  final String? templateId;
  final int? templateVersion;
  final int registryVersion;
  final int createdAtMs;

  @override
  String toString() => 'RawInsert($parseStatus)';
}

/// A transactions row to insert.
final class TxnInsert {
  const TxnInsert({
    required this.id,
    required this.accountId,
    required this.rawMessageId,
    required this.source,
    required this.direction,
    required this.status,
    required this.amount,
    required this.occurredAtMs,
    required this.tzOffsetMin,
    required this.categorySource,
    required this.isUserVerified,
    required this.createdAtMs,
    this.originalAmount,
    this.merchantRaw,
    this.merchantNorm,
    this.catalogMerchantId,
    this.counterpartyKind,
    this.counterpartyValue,
    this.categoryId,
    this.referenceNo,
    this.balanceAfterMinor,
    this.templateId,
    this.parseConfidencePermille,
    this.dedupeKey,
    this.amountEstimated = false,
    this.fxRateE9,
    this.fxRateSource,
    this.feeType,
  });

  final String id;
  final String accountId;
  final String rawMessageId;

  /// T-309 (D-97): see `transactions.amount_estimated` / `fx_rate_*`.
  final bool amountEstimated;
  final int? fxRateE9;
  final FxRateSource? fxRateSource;
  final TxnSource source;
  final TxnDirection direction;
  final TxnStatus status;
  final Money amount;
  final Money? originalAmount;
  final int occurredAtMs;
  final int tzOffsetMin;
  final String? merchantRaw;
  final String? merchantNorm;
  final int? catalogMerchantId;
  final String? counterpartyKind;
  final String? counterpartyValue;
  final String? categoryId;
  final CategorySource categorySource;
  final bool isUserVerified;
  final String? referenceNo;
  final int? balanceAfterMinor;
  final String? templateId;
  final int? parseConfidencePermille;
  final String? dedupeKey;

  /// `FeeTypeCode` of a `fee` row (T-390); null for every other direction.
  final String? feeType;
  final int createdAtMs;

  @override
  String toString() => 'TxnInsert($id)';
}

/// The fields a merge writes. A null field is left unchanged: a merge only
/// fills or replaces, it never clears a value.
final class TxnPatch {
  const TxnPatch({
    this.accountId,
    this.status,
    this.amount,
    this.originalAmount,
    this.merchantRaw,
    this.merchantNorm,
    this.counterpartyKind,
    this.counterpartyValue,
    this.referenceNo,
    this.balanceAfterMinor,
    this.parseConfidencePermille,
    this.categoryId,
    this.categorySource,
    this.catalogMerchantId,
    this.dedupeKey,
    this.confirmFx,
  });

  /// T-309: the bank's amount replaced an estimate: `amount_estimated` = 0,
  /// `fx_rate_source` = bank and this rate (with [amount]).
  final int? confirmFx;

  final String? accountId;
  final TxnStatus? status;
  final Money? amount;
  final Money? originalAmount;
  final String? merchantRaw;
  final String? merchantNorm;
  final String? counterpartyKind;
  final String? counterpartyValue;
  final String? referenceNo;
  final int? balanceAfterMinor;
  final int? parseConfidencePermille;
  final String? categoryId;
  final CategorySource? categorySource;
  final int? catalogMerchantId;
  final String? dedupeKey;

  bool get isEmpty =>
      accountId == null &&
      status == null &&
      amount == null &&
      originalAmount == null &&
      merchantRaw == null &&
      merchantNorm == null &&
      counterpartyKind == null &&
      counterpartyValue == null &&
      referenceNo == null &&
      balanceAfterMinor == null &&
      parseConfidencePermille == null &&
      categoryId == null &&
      categorySource == null &&
      catalogMerchantId == null &&
      dedupeKey == null &&
      confirmFx == null;

  @override
  String toString() => 'TxnPatch';
}

/// One `ignore_rules` row.
final class IgnoreRuleState {
  const IgnoreRuleState(this.institutionCode, this.last4, this.channel);
  final String institutionCode;
  final String? last4;
  final String channel;

  @override
  String toString() => 'IgnoreRuleState(<redacted>)';
}

/// One `capture_senders` row.
final class CaptureSenderState {
  const CaptureSenderState({
    required this.sender,
    required this.channel,
    required this.confirmedCount,
    required this.alwaysCapture,
  });

  final String sender;
  final String channel;
  final int confirmedCount;
  final bool alwaysCapture;

  @override
  String toString() => 'CaptureSenderState(<redacted>)';
}

/// Everything step 0 reads once per batch, inside the write transaction.
final class BatchContext {
  const BatchContext({
    required this.ignoreRules,
    required this.captureSenders,
    required this.customTemplateSenders,
    this.paydayDay,
    this.paydayEras,
    this.language,
  });

  final List<IgnoreRuleState> ignoreRules;
  final List<CaptureSenderState> captureSenders;

  /// `(sender, channel)` of the user's custom templates.
  final List<(String, String)> customTemplateSenders;

  /// `settings.payday_day` as stored (null: unset).
  final String? paydayDay;

  /// `settings.payday_eras` as stored (null: unset; T-051).
  final String? paydayEras;

  /// `settings.language` as stored (null: unset).
  final String? language;

  @override
  String toString() => 'BatchContext';
}

/// A stored raw message the re-parse job looks at (T-076). The body is
/// sensitive: it is never logged and never put in an error.
final class StoredRaw {
  const StoredRaw({
    required this.id,
    required this.channel,
    required this.sender,
    required this.body,
    required this.receivedAtMs,
    required this.parseStatus,
    required this.registryVersion,
    this.simSlot,
    this.templateId,
    this.templateVersion,
  });

  final String id;
  final String channel;
  final String? sender;
  final String body;
  final int receivedAtMs;
  final int? simSlot;

  /// `parsed`, `review` or `reparse_pending` (the only ones selected).
  final String parseStatus;
  final String? templateId;
  final int? templateVersion;
  final int registryVersion;

  @override
  String toString() => 'StoredRaw($parseStatus)';
}

/// Moves a raw row to [toStatus] and stamps the registry and template that
/// parsed it, only while it is still in [fromStatus] (T-076). When a
/// `review` row becomes `parsed`, its open review items are resolved in the
/// same write.
final class PromoteRaw {
  const PromoteRaw({
    required this.id,
    required this.fromStatus,
    required this.toStatus,
    required this.registryVersion,
    required this.atMs,
    this.institutionCode,
    this.templateId,
    this.templateVersion,
  });

  final String id;
  final String fromStatus;
  final String toStatus;
  final int registryVersion;
  final int atMs;
  final String? institutionCode;
  final String? templateId;
  final int? templateVersion;

  @override
  String toString() => 'PromoteRaw($fromStatus->$toStatus)';
}

/// The transaction a parsed raw message produced (T-076), and whether it is
/// part of a transfer pair or marked internal.
final class ReparseTarget {
  const ReparseTarget(this.candidate, {required this.linked});
  final TxnCandidate candidate;
  final bool linked;
}

/// T-272: what the "did you exchange money?" check needs about an asset
/// account's balance in one currency, read before a newer balance is
/// recorded. Minor units of that currency.
final class BalanceJumpFacts {
  const BalanceJumpFacts({
    required this.previousMinor,
    required this.countedEffectMinor,
    required this.foreignCredit,
    this.egpPerUnitE9,
  });

  /// FU-366: the last known rate, 1 unit of the currency = value / 1e9 EGP,
  /// or null when none is stored. Sizes the threshold only.
  final int? egpPerUnitE9;

  /// The last reported balance (older than the new one).
  final int previousMinor;

  /// The signed cash effect of the posted, live transactions of the
  /// account's ledger in that currency after the last report, up to the
  /// new one (internal legs included: they move real money).
  final int countedEffectMinor;

  /// True when another currency had income or an incoming transfer (not
  /// internal) within the lookback.
  final bool foreignCredit;

  @override
  String toString() => 'BalanceJumpFacts(..)';
}
