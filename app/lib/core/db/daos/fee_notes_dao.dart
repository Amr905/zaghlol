// T-381: fees stated inside a transaction's own amount (PLAN-AHEAD, D-104;
// BR-FEE-02, plan-ahead.md §2, §3.4). One note per transaction, removed with
// it. No spend query reads this table: the fee is already inside the
// transaction's amount. The fees radar adds these to the `fee` rows.
// Writes go through guardWrite; nothing here logs.

import 'package:drift/drift.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../app_database.dart';
import 'write_errors.dart';

/// The fee types of `transactions.fee_type` and `fee_notes.fee_type`
/// (FR-FEE-01). Any other value is refused by the database CHECKs.
abstract final class FeeTypeCode {
  static const String fx = 'fx';
  static const String atm = 'atm';
  static const String transfer = 'transfer';
  static const String wallet = 'wallet';
  static const String card = 'card';
  static const String late = 'late';
  static const String other = 'other';

  static const List<String> values = [
    fx,
    atm,
    transfer,
    wallet,
    card,
    late,
    other,
  ];
}

class FeeNotesDao {
  FeeNotesDao(this._db);

  final AppDatabase _db;

  /// Sets the fee note of transaction [txnId] ([fee] positive, [feeType] in
  /// [FeeTypeCode.values]). Replaces an earlier note of the same transaction.
  Future<void> upsert({
    required String txnId,
    required Money fee,
    required String feeType,
  }) {
    final s = fee.toStorage();
    return guardWrite(
      () => _db
          .into(_db.feeNotes)
          .insertOnConflictUpdate(
            FeeNotesCompanion.insert(
              txnId: txnId,
              feeMinor: s.minor,
              currency: s.currency,
              feeType: feeType,
            ),
          ),
    );
  }

  Future<FeeNoteRow?> byTxn(String txnId) => (_db.select(
    _db.feeNotes,
  )..where((f) => f.txnId.equals(txnId))).getSingleOrNull();

  /// Notes in [currency] whose transaction is live and posted and occurred
  /// in [fromMs]..[toMs) (epoch ms UTC), by fee type: type → minor units.
  Future<Map<String, int>> totalsByType({
    required Currency currency,
    required int fromMs,
    required int toMs,
  }) async {
    final rows = await _db
        .customSelect(
          'SELECT f.fee_type AS k, sum(f.fee_minor) AS s FROM fee_notes f '
          'JOIN transactions t ON t.id = f.txn_id '
          "WHERE f.currency = ?1 AND t.deleted_at IS NULL AND t.status = 'posted' "
          'AND t.occurred_at >= ?2 AND t.occurred_at < ?3 GROUP BY f.fee_type',
          variables: [
            Variable.withString(currency.code),
            Variable.withInt(fromMs),
            Variable.withInt(toMs),
          ],
          readsFrom: {_db.feeNotes, _db.transactions},
        )
        .get();
    return {for (final r in rows) r.read<String>('k'): r.read<int>('s')};
  }

  /// T-391 (FR-FEE-04): the user retypes the note of [txnId]. Returns the
  /// rows changed (0 when there is no note).
  Future<int> setType(String txnId, String feeType) => guardWrite(
    () => (_db.update(_db.feeNotes)..where((f) => f.txnId.equals(txnId))).write(
      FeeNotesCompanion(feeType: Value(feeType)),
    ),
  );

  /// Deletes the note of [txnId]. Returns the rows deleted.
  Future<int> delete(String txnId) => guardWrite(
    () => (_db.delete(_db.feeNotes)..where((f) => f.txnId.equals(txnId))).go(),
  );
}
