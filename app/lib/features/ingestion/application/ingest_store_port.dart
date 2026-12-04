// T-046: the database port of IngestRawMessages. Every method except
// [IngestStorePort.inWriteTransaction] is called inside the batch's write
// transaction (`BEGIN IMMEDIATE`), so all dedupe and merge reads see a
// state no other connection can change before the commit (design note §10).
// Implemented by data/drift_ingest_store.dart. Failures are code-only
// (DbWriteException, DbReadException).

import 'package:zaghlol_domain/zaghlol_domain.dart' show FxRateSource, Money;

import '../domain/ingest_records.dart';

abstract interface class IngestStorePort {
  /// Runs [body] in one write transaction; all or nothing.
  Future<T> inWriteTransaction<T>(Future<T> Function() body);

  /// Runs [body] in a savepoint of the current transaction. A throw rolls
  /// back only [body]'s writes and is rethrown; the outer transaction
  /// continues.
  Future<T> inSavepoint<T>(Future<T> Function() body);

  /// Step 0: ignore rules, capture senders, custom template senders and
  /// the settings ingest needs.
  Future<BatchContext> readContext();

  /// Base-only fallback of the Guard re-check (design note §9).
  Future<bool> isIgnored({
    required String institutionCode,
    required String? last4,
    required String channel,
  });

  Future<bool> hashExists(String bodyHash);

  /// False when a row with the same `body_hash` exists (race loser).
  Future<bool> insertRaw(RawInsert row);

  /// Same dedupe key, `occurred_at` in [fromMs, toMs]; soft-deleted rows
  /// included.
  Future<List<TxnCandidate>> crossChannelCandidates({
    required String dedupeKey,
    required int fromMs,
    required int toMs,
  });

  /// Live expense transactions of [institution] in [currency] with
  /// [status], `occurred_at` in [fromMs, toMs].
  Future<List<TxnCandidate>> statusCandidates({
    required String institution,
    required String currency,
    required String status,
    required int fromMs,
    required int toMs,
  });

  Future<void> insertTxn(TxnInsert row);

  /// T-309 (D-97): live or deleted expense/refund/fee rows of [institution]
  /// in [direction] whose original amount is exactly [originalCurrency] /
  /// [originalMinor] and whose amount is in another currency, `occurred_at`
  /// in [fromMs, toMs]. With [includeRateMissing] (FU-416) also the rows
  /// kept in exactly that amount, with no original, on an account in
  /// another currency and with an open `fxRateMissing` item
  /// ([TxnCandidate.fxRateMissing]).
  Future<List<TxnCandidate>> foreignTwinCandidates({
    required String institution,
    required String direction,
    required String originalCurrency,
    required int originalMinor,
    required int fromMs,
    required int toMs,
    bool includeRateMissing = false,
  });

  /// T-309: resolves the open `low_confidence` items of [txnId] whose
  /// payload reason is [reason], with [resolution]. Returns how many.
  Future<int> resolveOpenReviewsOf({
    required String txnId,
    required String reason,
    required String resolution,
    required int atMs,
  });

  /// T-309: the daily rate `1 [base] = result / 1e9 [quote]` from
  /// `fx_rates` (the direct row, else the inverse of the reverse row),
  /// when its `as_of` is at least [notBeforeMs]; null otherwise.
  Future<int?> dailyRateE9({
    required String base,
    required String quote,
    required int notBeforeMs,
  });

  /// T-309: inserts an already-resolved review item (an audit entry, never
  /// shown as a card).
  Future<void> insertResolvedReview({
    required String id,
    required String kind,
    required String resolution,
    required int atMs,
    String? rawMessageId,
    String? txnId,
    Map<String, Object?>? payload,
  });

  /// T-372 (D-100 1): the `account_currency_assumed` setting (`id → code`);
  /// empty when unset or unreadable.
  Future<Map<String, String>> assumedCurrencies();

  /// T-372: writes the `account_currency_assumed` setting (an empty map
  /// deletes the row).
  Future<void> writeAssumedCurrencies(
    Map<String, String> value, {
    required int atMs,
  });

  /// T-372: the currency of account [accountId] and whether the user owns
  /// it (see [AccountCurrencyFacts]); null when the account is gone.
  Future<AccountCurrencyFacts?> accountCurrencyFacts(String accountId);

  /// T-372: sets `accounts.default_currency` of [accountId].
  Future<void> setAccountCurrency(
    String accountId,
    String currency, {
    required int atMs,
  });

  /// T-372: the live expense and refund rows of [accountId], and since
  /// T-375 its income and transfer legs with their pair (at most a few
  /// thousand, oldest first; never fee or deleted rows).
  Future<List<RestoreCandidate>> restoreCandidates(String accountId);

  /// T-375 (D-101 2): sets `transfer_pairs.kind` of [pairId] (the pair
  /// stays linked).
  Future<void> setTransferPairKind(String pairId, String kind);

  /// T-377 (FU-471): the transfer pair [txnId] is a leg of, with its other
  /// leg (a deleted other leg reads as none), or null when it has none.
  Future<RestorePair?> transferPairOf(String txnId);

  /// T-372: writes every FX column of [txnId] as given (null clears): the
  /// amount and currency, the original, `amount_estimated`, the rate and
  /// its source. Returns rows changed.
  Future<int> restoreFx(
    String txnId, {
    required Money amount,
    required Money? original,
    required bool estimated,
    required int? rateE9,
    required FxRateSource? rateSource,
    required int atMs,
  });

  /// T-372: the largest offset-link total of [txnId] (as the expense or as
  /// the source); an amount below it would break `trg_txn_offset_bu`.
  Future<int> offsetLinkedMinor(String txnId);

  /// T-372 (batch-100): the sum of `split_participants.share_minor` of
  /// [txnId] (in its currency), or `null` when it has no participants.
  Future<int?> splitSharesMinor(String txnId);

  /// T-309: whether a live category [id] exists.
  Future<bool> categoryExists(String id);

  /// T-272: pairs the two legs of one conversion message as an
  /// `fx_conversion` transfer pair and marks both internal. Both legs must
  /// be live and unpaired (they were inserted in this savepoint); otherwise
  /// it throws and the message's savepoint rolls back.
  Future<void> insertExchangePair({
    required String id,
    required String outTxnId,
    required String inTxnId,
    required int createdAtMs,
  });

  /// T-281 (FU-364): the in leg of the complete exchange pair
  /// (`fx_conversion` / `cross_currency`) whose out leg is [outTxnId], when
  /// both legs are live; null otherwise.
  Future<String?> exchangeInLegOf(String outTxnId);

  /// T-286 (FU-383): records that the raw message [rawMessageId], whose
  /// transaction source is [source], was merged into [txnId] (the out leg
  /// for an exchange): an already-resolved `crossChannelCopy` review item,
  /// never shown to the user.
  Future<void> recordCrossChannelCopy({
    required String id,
    required String rawMessageId,
    required String txnId,
    required String source,
    required int atMs,
    String? statusClass,
  });

  /// T-286: whether [txnId] already has a merged copy from a message of
  /// transaction source [source] (see [recordCrossChannelCopy]).
  ///
  /// FU-389: when [statusClass] is given, only a mark recorded with the same
  /// status class (`pending` / `posted`) or with none (older rows) counts.
  Future<bool> hasCrossChannelCopy(
    String txnId,
    String source, {
    String? statusClass,
  });

  /// Applies [patch] to [txnId] and sets `updated_at`. Returns rows changed.
  /// T-272: the facts for the unexplained-rise check of [accountId] in
  /// [currency] before a balance dated [asOfMs] is recorded; null when the
  /// account is not a live asset account or has no older reported balance
  /// in that currency (nothing to compare with). [lookbackMs]: how far back
  /// another currency's income counts.
  Future<BalanceJumpFacts?> balanceJumpFacts({
    required String accountId,
    required String currency,
    required int asOfMs,
    required int lookbackMs,
  });

  Future<int> updateTxn(String txnId, TxnPatch patch, {required int atMs});

  Future<void> insertReview({
    required String id,
    required String kind,
    required int createdAtMs,
    String? rawMessageId,
    String? txnId,
    Map<String, Object?>? payload,
  });

  /// T-076: raw messages with `id > afterId` that a re-parse may improve:
  /// `review` or `parsed` rows stamped with a registry older than
  /// [registryVersion], and every `reparse_pending` row. Background
  /// channels only (a user-confirmed share/paste/OCR text is never parsed
  /// again behind the user's back). Ordered by id, at most [limit].
  Future<List<StoredRaw>> rawsToReparse({
    required int registryVersion,
    required String afterId,
    required int limit,
  });

  /// T-076: see [PromoteRaw]. False when the row is no longer in
  /// `fromStatus` (the user or another engine got there first).
  Future<bool> promoteRaw(PromoteRaw row);

  /// T-076: the transaction whose `raw_message_id` is [rawId], if any.
  Future<ReparseTarget?> txnOfRaw(String rawId);

  /// T-390: the first live non-fee transaction of [rawId] (the parent of a
  /// fee stated inside its amount), if any.
  Future<String?> parentTxnIdOfRaw(String rawId);

  /// T-390: the fee note of [txnId] (a fee stated inside its amount, BR-FEE-02):
  /// one per transaction, replaced when written again.
  Future<void> upsertFeeNote({
    required String txnId,
    required Money fee,
    required String feeType,
  });

  /// T-391 (FU-506, m-12): [upsertFeeNote] for a re-parse, but never over
  /// the user's choice: nothing is written when [txnId] already has a note
  /// (the user may have retyped it) or is verified by the user (they may have
  /// removed the note). Returns whether a note was written.
  Future<bool> upsertFeeNoteUnlessUserOwned({
    required String txnId,
    required Money fee,
    required String feeType,
  });

  /// T-390: gives the live, unverified `fee` rows of [rawId] whose type is
  /// still `other` (or unset) [feeType]. Returns the rows changed.
  Future<int> retypeFeeRows(String rawId, String feeType, {required int atMs});

  /// T-250: ids of the transactions stored from [rawId] that may be offered
  /// for removal now that the message reads as a card due notice: live,
  /// machine-made spending the user never touched (not verified, no user
  /// category, note, split, transfer pair or offset link) and never offered
  /// before (no `oldDueNotice` review item in any state). Ordered by id.
  Future<List<String>> oldDueOfferTxns(String rawId);
}
