// T-050: the transaction entity and its value types (pure Dart; no Flutter,
// no Drift). Amounts are [Money] (integer minor units + ISO currency); times
// are UTC instants plus the offset in force when the message was received
// (BR-TIME). Nothing here is ever logged.

import 'package:zaghlol_domain/zaghlol_domain.dart';

/// Where a transaction came from (FR-TXN-03). [code] is the stored value.
enum TxnSource {
  sms('sms'),
  notification('notification'),
  shortcut('shortcut'),
  applePay('apple_pay'),
  ocr('ocr'),
  pdf('pdf'),
  csv('csv'),
  voice('voice'),
  manual('manual'),
  share('share');

  const TxnSource(this.code);
  final String code;

  static TxnSource fromCode(String code) => values.firstWhere(
    (v) => v.code == code,
    orElse: () => throw TransactionsException(TransactionsException.corruptRow),
  );
}

/// The transaction type (FR-TXN-01 "type" filter).
enum TxnDirection {
  expense('expense'),
  income('income'),
  transferOut('transfer_out'),
  transferIn('transfer_in'),
  refund('refund'),
  fee('fee');

  const TxnDirection(this.code);
  final String code;

  static TxnDirection fromCode(String code) => values.firstWhere(
    (v) => v.code == code,
    orElse: () => throw TransactionsException(TransactionsException.corruptRow),
  );
}

enum TxnStatus {
  posted('posted'),
  pending('pending'),
  declined('declined'),
  reversed('reversed');

  const TxnStatus(this.code);
  final String code;

  static TxnStatus fromCode(String code) => values.firstWhere(
    (v) => v.code == code,
    orElse: () => throw TransactionsException(TransactionsException.corruptRow),
  );
}

/// T-309 (D-97): the `dedupe_key` of the fee row of purchase [purchaseId]:
/// the link between them, and why a second copy of the message adds no
/// second fee. Never a `d1|` key, so no fee message ever merges into it.
String fxFeeKeyOf(String purchaseId) => 'fxfee|$purchaseId';

/// Who chose the category.
enum CategorySource {
  user('user'),
  userRule('user_rule'),
  catalog('catalog'),
  heuristic('heuristic'),
  none('none'),

  /// T-356: an AI merchant suggestion (LLM-CATEGORISE, D-94). Whether the
  /// user confirmed it lives in `ai_merchant_suggestions`.
  ai('ai');

  const CategorySource(this.code);
  final String code;

  static CategorySource fromCode(String code) => values.firstWhere(
    (v) => v.code == code,
    orElse: () => throw TransactionsException(TransactionsException.corruptRow),
  );
}

/// A stored transaction (the columns screens need).
final class TransactionRecord {
  const TransactionRecord({
    required this.id,
    required this.accountId,
    required this.source,
    required this.direction,
    required this.status,
    required this.amount,
    required this.occurredAt,
    required this.occurredTzOffsetMin,
    required this.categorySource,
    required this.isUserVerified,
    required this.isInternal,
    required this.createdAt,
    required this.updatedAt,
    this.originalAmount,
    this.merchantRaw,
    this.merchantNorm,
    this.categoryId,
    this.note,
    this.counterpartyKind,
    this.counterpartyValue,
    this.transferPairId,
    this.deletedAt,
    this.amountEstimated = false,
    this.fxRateE9,
    this.fxRateSource,
  });

  final String id;
  final String accountId;
  final TxnSource source;
  final TxnDirection direction;
  final TxnStatus status;

  /// The billed amount in the account's currency (BR-FX-03).
  final Money amount;

  /// The foreign amount stated in the message, if any (FR-TXN-04).
  final Money? originalAmount;

  /// T-309 (D-97): [amount] was converted from [originalAmount] at the
  /// daily rate and the bank has not confirmed it yet. Every screen shows
  /// it with "≈" (never as an exact figure).
  final bool amountEstimated;

  /// T-309: `1 originalAmount.currency = fxRateE9 / 1e9 amount.currency`,
  /// when a conversion rate is known.
  final int? fxRateE9;

  /// T-309: who gave [fxRateE9] (bank, daily feed or the user).
  final FxRateSource? fxRateSource;

  /// UTC.
  final DateTime occurredAt;

  /// Minutes east of UTC when it happened; the user's local day derives
  /// from it.
  final int occurredTzOffsetMin;
  final String? merchantRaw;
  final String? merchantNorm;
  final String? categoryId;
  final CategorySource categorySource;
  final bool isUserVerified;
  final bool isInternal;
  final String? note;

  /// US-P04: the other party as stored (`ipa`, `phone`, `person`, ...), masks
  /// kept.
  final String? counterpartyKind;
  final String? counterpartyValue;

  /// T-285: the `transfer_pairs` id when this row is one leg of an exchange or
  /// an own-account transfer.
  final String? transferPairId;

  /// Set while the row is in the Undo window (UTC).
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isDeleted => deletedAt != null;
}

/// List filters (FR-TXN-01). Empty sets mean "any". The period is the
/// half-open UTC range [from, to). Soft-deleted rows are never listed.
final class TransactionFilter {
  const TransactionFilter({
    this.from,
    this.to,
    this.accountIds = const {},
    this.categoryIds = const {},
    this.includeUncategorized = false,
    this.directions = const {},
    this.sources = const {},
    this.currencies = const {},
    this.statuses = const {},
    this.merchantNorm,
    this.chartScope = false,
    this.fromDay,
    this.toDay,
  });

  final DateTime? from;
  final DateTime? to;
  final Set<String> accountIds;
  final Set<String> categoryIds;

  /// Also (or only, when [categoryIds] is empty) rows with no category.
  final bool includeUncategorized;
  final Set<TxnDirection> directions;
  final Set<TxnSource> sources;

  /// ISO 4217 codes; one currency is never mixed into another (D-28).
  final Set<Currency> currencies;
  final Set<TxnStatus> statuses;

  /// T-189: only rows of this normalized merchant (chart drill-down).
  final String? merchantNorm;

  /// T-412 (D-111): list only what a chart counts (drill-only; the
  /// Transactions tab never sets it). Overrides [directions] and [statuses].
  final bool chartScope;

  /// With [chartScope]: inclusive local-day bounds (epoch days) that replace
  /// the UTC [from]/[to] range.
  final int? fromDay;
  final int? toDay;
}

/// A page request. [limit] is capped by the repository (500).
final class PageRequest {
  const PageRequest({this.limit = 50, this.offset = 0, this.after});
  final int limit;
  final int offset;

  /// Keyset paging (FU-131): only rows strictly after this one in list
  /// order (newest first, then id). Rows added or removed while paging
  /// then neither shift nor repeat the following pages. Used with
  /// [offset] 0.
  final PageCursor? after;
}

/// The position of a row in list order: its UTC time and id.
final class PageCursor {
  const PageCursor(this.occurredAt, this.id);

  PageCursor.of(TransactionRecord r) : this(r.occurredAt, r.id);

  final DateTime occurredAt;
  final String id;
}

/// A new transaction entered by the user (FR-TXN-02). It is stored as
/// user-verified, source `manual`, with `category_source = user` when a
/// category is given.
final class NewTransaction {
  const NewTransaction({
    required this.accountId,
    required this.direction,
    required this.amount,
    required this.occurredAt,
    required this.occurredTzOffsetMin,
    this.categoryId,
    this.merchant,
    this.note,
    this.originalAmount,
    this.source = TxnSource.manual,
  });

  final String accountId;
  final TxnDirection direction;
  final Money amount;
  final Money? originalAmount;
  final DateTime occurredAt;
  final int occurredTzOffsetMin;
  final String? categoryId;
  final String? merchant;
  final String? note;
  final TxnSource source;
}

/// Wraps a nullable value so an edit can say "set to null" (a null field
/// means "leave unchanged").
final class Maybe<T> {
  const Maybe(this.value);
  final T value;
}

/// A partial edit (FR-TXN-02). Any edit marks the row user-verified; a
/// category change sets `category_source = user`.
final class TransactionEdit {
  const TransactionEdit({
    this.accountId,
    this.direction,
    this.status,
    this.amount,
    this.occurredAt,
    this.occurredTzOffsetMin,
    this.categoryId,
    this.merchant,
    this.note,
    this.fx,
  });

  final String? accountId;
  final TxnDirection? direction;
  final TxnStatus? status;
  final Money? amount;
  final DateTime? occurredAt;
  final int? occurredTzOffsetMin;
  final Maybe<String?>? categoryId;
  final Maybe<String?>? merchant;
  final Maybe<String?>? note;

  /// T-309 (D-97): the user's own conversion of a row with a foreign
  /// original amount. Wins over [amount].
  final FxCorrection? fx;
}

/// T-309: «عندي المبلغ بالجنيه» (the billed amount the user typed) or
/// «غيّر السعر» (a rate the user typed). Either way the amount becomes
/// exact, with rate source `user`.
sealed class FxCorrection {
  const FxCorrection();
}

/// The billed amount, in the row's (account) currency. For a row kept in
/// the purchase's currency because no rate was known (`fxRateMissing`), the
/// billed amount is in the account's currency and the stored amount becomes
/// the original.
final class FxBilledAmount extends FxCorrection {
  const FxBilledAmount(this.billed);
  final Money billed;
}

/// A rate: 1 original = [rateE9] / 1e9 of the row's currency.
final class FxUserRate extends FxCorrection {
  const FxUserRate(this.rateE9);
  final int rateE9;
}

/// A failure of the repository itself (not the database). Constant code
/// only; never carries row data.
///
/// `TXN_NOT_FOUND`: no such live row (missing, purged or soft-deleted).
/// `TXN_NOT_DELETED`: restore of a row that is not soft-deleted.
/// `TXN_INVALID`: the input failed a pre-check (see the code's doc in the
/// repository). `TXN_CORRUPT_ROW`: a stored value is not a known code.
final class TransactionsException extends SafeException {
  TransactionsException(super.code);

  static const String notFound = 'TXN_NOT_FOUND';
  static const String notDeleted = 'TXN_NOT_DELETED';
  static const String invalid = 'TXN_INVALID';
  static const String corruptRow = 'TXN_CORRUPT_ROW';
}
