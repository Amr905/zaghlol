// T-019: the review queue (database-schema §2.7). Items cascade away with
// their raw message or transaction. Resolving is conditional on the item
// still being open, so two engines (or a double tap) resolve it once.
// Payloads are JSON objects of ids and suggested fields, never message text.
// Writes go through guardWrite; nothing here logs.

import 'dart:convert';

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../db_errors.dart';
import 'write_errors.dart';

/// `review_items.kind` values.
abstract final class ReviewKind {
  static const String unrecognized = 'unrecognized';
  static const String lowConfidence = 'low_confidence';
  static const String newSender = 'new_sender';
  static const String needsCategory = 'needs_category';
  static const String transferAmbiguous = 'transfer_ambiguous';
  static const String reimbursementSuggestion = 'reimbursement_suggestion';
  static const String subscriptionSuggestion = 'subscription_suggestion';
  static const String fxPairSuggestion = 'fx_pair_suggestion';
  static const String paydaySuggestion = 'payday_suggestion';
}

/// `payload.reason` values that give an existing [ReviewKind] its own card.
abstract final class ReviewReason {
  /// T-250: a `low_confidence` item on a transaction that was saved from a
  /// message re-parse now reads as a card due notice (D-83). The user picks
  /// Remove or Keep; nothing is removed without that tap.
  static const String oldDueNotice = 'oldDueNotice';

  /// T-272: a `low_confidence` item with no transaction: an asset
  /// account's reported balance rose by more than the ledger explains while
  /// another currency had income lately. The user may record the exchange
  /// (prefilled) or say no; nothing is created without that tap. Payload:
  /// `accountId`, `amount` (the rise, `Money.toJson`), `asOfMs`.
  static const String exchangeBalanceJump = 'exchangeBalanceJump';

  /// T-286 (FU-383): not a card. A `low_confidence` item written already
  /// resolved (resolution [crossChannelCopyResolution]) when ingest
  /// merges a message into a stored transaction from another channel: it
  /// links the merged raw message to that transaction (the out leg for an
  /// exchange). Payload: `source` (the merged message's
  /// `transactions.source` code). Ingest reads it so a second message from
  /// the same source is never merged into the same transaction.
  static const String crossChannelCopy = 'crossChannelCopy';

  /// The `resolution` of a [crossChannelCopy] item.
  static const String crossChannelCopyResolution = 'cross_channel_copy';

  /// T-309 (D-97): an open `low_confidence` item on a purchase in another
  /// currency than its account when no daily rate was known: the amount was
  /// kept in the purchase's currency and the user is asked for the billed
  /// amount («ما عرفناش السعر، اكتب المبلغ بالجنيه»). Payload: `currency`
  /// (the account's).
  static const String fxRateMissing = 'fxRateMissing';

  /// The `resolution` of a [fxRateMissing] item when the bank's billed
  /// amount arrived in a later copy of the purchase (FU-416).
  static const String fxRateMissingBankResolution = 'fx_bank_amount';

  /// The `resolution` of a [fxRateMissing] item when the user typed the
  /// amount in the account's currency (FU-418).
  static const String fxRateMissingUserResolution = 'fx_user_amount';

  /// T-309: not a card. An already-resolved `low_confidence` item (resolution
  /// [fxEstimateConfirmedResolution]) written when the bank's billed amount
  /// replaced a daily-rate estimate: the audit of the old estimate. Payload:
  /// `estimatedAmount` (`Money.toJson`), `rateE9`, `rateSource`.
  static const String fxEstimateConfirmed = 'fxEstimateConfirmed';

  /// The `resolution` of a [fxEstimateConfirmed] item.
  static const String fxEstimateConfirmedResolution = 'fx_bank_confirmed';

  /// The `resolution` of a [fxRateMissing] item when the account's currency
  /// was corrected to the row's own currency (T-372).
  static const String fxRateMissingAccountResolution = 'fx_account_currency';

  /// T-372 (D-100 1): not a card. An already-resolved `low_confidence` item
  /// (resolution [accountCurrencyCorrectedResolution]) written when a
  /// message showed that an account's assumed currency was wrong and
  /// ingestion corrected it. Payload: `accountId`, `from`, `to` (codes).
  static const String accountCurrencyCorrected = 'accountCurrencyCorrected';

  /// The `resolution` of an [accountCurrencyCorrected] item.
  static const String accountCurrencyCorrectedResolution =
      'account_currency_corrected';

  /// T-372: not a card. An already-resolved `low_confidence` item
  /// (resolution [fxRestoredResolution]) on a row re-stored after its
  /// account's currency was corrected: the audit of the old values. Payload:
  /// `previousAmount`, `previousOriginal`, `rateE9`, `rateSource`.
  static const String fxRestored = 'fxRestored';

  /// The `resolution` of an [fxRestored] item.
  static const String fxRestoredResolution = 'fx_restored';
}

class ReviewItemsDao {
  ReviewItemsDao(this._db);

  final AppDatabase _db;

  /// Adds an open item. [payload] is stored as a JSON object (≤ 64 KiB).
  Future<void> insert({
    required String id,
    required String kind,
    String? rawMessageId,
    String? txnId,
    Map<String, Object?>? payload,
    required int createdAt,
  }) {
    final encoded = payload == null ? null : jsonEncode(payload);
    return guardWrite(
      () => _db
          .into(_db.reviewItems)
          .insert(
            ReviewItemsCompanion.insert(
              id: id,
              kind: kind,
              rawMessageId: Value(rawMessageId),
              txnId: Value(txnId),
              payload: Value(encoded),
              createdAt: createdAt,
            ),
          ),
    );
  }

  Future<ReviewItemRow?> byId(String id) => (_db.select(
    _db.reviewItems,
  )..where((r) => r.id.equals(id))).getSingleOrNull();

  /// Open items (of [kind] when given), oldest first, at most [limit].
  Future<List<ReviewItemRow>> open({String? kind, int limit = 100}) {
    final q = _db.select(_db.reviewItems)
      ..where(
        (r) =>
            r.resolvedAt.isNull() &
            (kind == null ? const Constant(true) : r.kind.equals(kind)),
      )
      ..orderBy([
        (r) => OrderingTerm.asc(r.createdAt),
        (r) => OrderingTerm.asc(r.id),
      ])
      ..limit(limit);
    return q.get();
  }

  Future<int> countOpen() async {
    final row = await _db
        .customSelect(
          'SELECT count(*) AS n FROM review_items WHERE resolved_at IS NULL',
          readsFrom: {_db.reviewItems},
        )
        .getSingle();
    return row.read<int>('n');
  }

  /// Resolves item [id] with [resolution] (a slug such as `confirmed`,
  /// `dismissed`). Returns true when this call resolved it; false when it
  /// was already resolved or doesn't exist.
  Future<bool> resolve(
    String id, {
    required String resolution,
    required int at,
  }) => guardWrite(() async {
    final changed =
        await (_db.update(
          _db.reviewItems,
        )..where((r) => r.id.equals(id) & r.resolvedAt.isNull())).write(
          ReviewItemsCompanion(
            resolvedAt: Value(at),
            resolution: Value(resolution),
          ),
        );
    return changed == 1;
  });

  /// Deletes items resolved before [cutoff]. Returns the rows deleted.
  /// Callers must keep resolved `oldDueNotice` items: the old-due offer is
  /// idempotent only because they stay (T-257, FU-317).
  Future<int> purgeResolvedBefore(int cutoff) => guardWrite(
    () => (_db.delete(
      _db.reviewItems,
    )..where((r) => r.resolvedAt.isSmallerThanValue(cutoff))).go(),
  );
}

/// The payload of a stored item, or null. A stored value that is not a JSON
/// object is [FormatException] without the text.
Map<String, Object?>? reviewPayloadOf(ReviewItemRow row) {
  final raw = row.payload;
  if (raw == null) return null;
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, Object?>) return decoded;
  } on FormatException {
    // fall through
  }
  throw DbCorruptException('REVIEW_PAYLOAD_CORRUPT');
}
