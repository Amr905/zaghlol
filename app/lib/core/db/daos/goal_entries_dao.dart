// T-381: entries of a savings goal (PLAN-AHEAD, D-102; plan-ahead.md §2,
// §3.1–3.2). An amount is in the goal's unit and always positive; the kind
// gives the sign (`withdraw` subtracts). A `txn` entry names its transaction,
// goes with it (EC-75) and counts once per goal (UNIQUE (goal_id, txn_id)).
// The goal's unit and currency are checked against the amount before the
// insert, in the same transaction. Writes go through guardWrite; nothing here
// logs.

import 'package:drift/drift.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../app_database.dart';
import 'goals_dao.dart';
import 'write_errors.dart';

/// `goal_entries.kind` values.
abstract final class GoalEntryKindCode {
  static const String manual = 'manual';
  static const String txn = 'txn';
  static const String withdraw = 'withdraw';
}

/// The sums of a goal's entries, in the goal's unit (minor units or
/// milligrams). [net] = manual + txn − withdraw; it may be negative here, the
/// domain floors it.
typedef GoalEntryTotals = ({int manual, int txn, int withdraw, int net});

class GoalEntriesDao {
  GoalEntriesDao(this._db);

  final AppDatabase _db;

  /// Adds an entry of [amount] to money goal [goalId]. [amount] must be
  /// positive and in the goal's currency ([CurrencyMismatch]); a gold goal
  /// is [GoalWriteException.unitMismatch]. [txnId] is required exactly for
  /// [GoalEntryKindCode.txn].
  Future<void> addMoney({
    required String id,
    required String goalId,
    required String kind,
    required Money amount,
    String? txnId,
    required String entryDate,
    String? note,
    required int at,
  }) => _add(
    goalId,
    GoalUnit.money,
    amount.currency,
    GoalEntriesCompanion.insert(
      id: id,
      goalId: goalId,
      kind: kind,
      amountMinor: amount.toStorage().minor,
      txnId: Value(txnId),
      entryDate: entryDate,
      note: Value(note),
      createdAt: at,
    ),
  );

  /// Adds [milligrams] of gold to gold goal [goalId] (optionally from the
  /// holding [assetId]); a money goal is [GoalWriteException.unitMismatch].
  Future<void> addGold({
    required String id,
    required String goalId,
    required String kind,
    required int milligrams,
    String? txnId,
    String? assetId,
    required String entryDate,
    String? note,
    required int at,
  }) => _add(
    goalId,
    GoalUnit.gold,
    null,
    GoalEntriesCompanion.insert(
      id: id,
      goalId: goalId,
      kind: kind,
      amountMinor: milligrams,
      txnId: Value(txnId),
      assetId: Value(assetId),
      entryDate: entryDate,
      note: Value(note),
      createdAt: at,
    ),
  );

  Future<void> _add(
    String goalId,
    String unit,
    Currency? currency,
    GoalEntriesCompanion row,
  ) => guardWrite(
    () => _db.transaction(() async {
      final goal = await (_db.select(
        _db.goals,
      )..where((g) => g.id.equals(goalId))).getSingleOrNull();
      if (goal == null) {
        throw GoalWriteException(GoalWriteException.notFound);
      }
      if (goal.unit != unit) {
        throw GoalWriteException(GoalWriteException.unitMismatch);
      }
      if (currency != null && currency.code != goal.currency) {
        throw CurrencyMismatch(Currency.of(goal.currency!), currency);
      }
      await _db.into(_db.goalEntries).insert(row);
    }),
  );

  /// The entries of [goalId], oldest first.
  Future<List<GoalEntryRow>> of(String goalId) => _of(goalId).get();

  /// [of], now and after every change.
  Stream<List<GoalEntryRow>> watchOf(String goalId) => _of(goalId).watch();

  SimpleSelectStatement<GoalEntries, GoalEntryRow> _of(String goalId) =>
      _db.select(_db.goalEntries)
        ..where((e) => e.goalId.equals(goalId))
        ..orderBy([
          (e) => OrderingTerm.asc(e.entryDate),
          (e) => OrderingTerm.asc(e.createdAt),
          (e) => OrderingTerm.asc(e.id),
        ]);

  /// The entries that name transaction [txnId] (at most one per goal).
  Future<List<GoalEntryRow>> forTxn(String txnId) =>
      (_db.select(_db.goalEntries)..where((e) => e.txnId.equals(txnId))).get();

  /// The sums of [goalId]'s entries, optionally only those dated in
  /// [from]..[to] (civil dates, inclusive).
  Future<GoalEntryTotals> totals(
    String goalId, {
    String? from,
    String? to,
  }) async {
    final row = await _db
        .customSelect(
          'SELECT '
          "coalesce(sum(CASE WHEN kind = 'manual' THEN amount_minor END), 0) AS m, "
          "coalesce(sum(CASE WHEN kind = 'txn' THEN amount_minor END), 0) AS t, "
          "coalesce(sum(CASE WHEN kind = 'withdraw' THEN amount_minor END), 0) AS w "
          'FROM goal_entries WHERE goal_id = ?1 '
          'AND (?2 IS NULL OR entry_date >= ?2) '
          'AND (?3 IS NULL OR entry_date <= ?3)',
          variables: [
            Variable.withString(goalId),
            Variable<String>(from),
            Variable<String>(to),
          ],
          readsFrom: {_db.goalEntries},
        )
        .getSingle();
    final m = row.read<int>('m');
    final t = row.read<int>('t');
    final w = row.read<int>('w');
    return (manual: m, txn: t, withdraw: w, net: m + t - w);
  }

  /// Deletes entry [id]. Returns the rows deleted.
  Future<int> delete(String id) => guardWrite(
    () => (_db.delete(_db.goalEntries)..where((e) => e.id.equals(id))).go(),
  );
}
