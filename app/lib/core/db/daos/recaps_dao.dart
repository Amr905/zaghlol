// T-381: monthly recaps (PLAN-AHEAD, D-106; FR-RCP-01…06, plan-ahead.md §2,
// §3.6). One row per period and currency; the payload is a JSON object of
// figures and ids only (the words come from l10n when it is shown), at most
// 16 KiB (database CHECK). Writes go through guardWrite; nothing here logs.

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../app_database.dart';
import '../db_errors.dart';
import 'write_errors.dart';

class RecapsDao {
  RecapsDao(this._db);

  final AppDatabase _db;

  /// Writes the recap of [periodStart] (`YYYY-MM-DD`) in [currency] once.
  /// Returns false when it already exists (it is never rebuilt, so `seen_at`
  /// survives).
  Future<bool> insertOnce({
    required String periodStart,
    required Currency currency,
    required Map<String, Object?> payload,
    required int at,
  }) => guardWrite(
    () async =>
        await _db.customUpdate(
          'INSERT INTO recaps (period_start, currency, payload, created_at) '
          'VALUES (?1, ?2, ?3, ?4) ON CONFLICT DO NOTHING',
          variables: [
            Variable.withString(periodStart),
            Variable.withString(currency.code),
            Variable.withString(jsonEncode(payload)),
            Variable.withInt(at),
          ],
          updates: {_db.recaps},
          updateKind: UpdateKind.insert,
        ) ==
        1,
  );

  Future<RecapRow?> find(String periodStart, Currency currency) =>
      (_db.select(_db.recaps)..where(
            (r) =>
                r.periodStart.equals(periodStart) &
                r.currency.equals(currency.code),
          ))
          .getSingleOrNull();

  /// Every recap, newest period first.
  Future<List<RecapRow>> all() =>
      (_db.select(_db.recaps)..orderBy([
            (r) => OrderingTerm.desc(r.periodStart),
            (r) => OrderingTerm.asc(r.currency),
          ]))
          .get();

  /// Recaps not yet opened, newest period first.
  Stream<List<RecapRow>> watchUnseen() =>
      (_db.select(_db.recaps)
            ..where((r) => r.seenAt.isNull())
            ..orderBy([
              (r) => OrderingTerm.desc(r.periodStart),
              (r) => OrderingTerm.asc(r.currency),
            ]))
          .watch();

  /// Keeps the newest [keep] periods of [currency] and deletes the rest
  /// (FR-RCP-04: the last 12 stay reachable). Returns the rows deleted.
  Future<int> pruneKeepLast(Currency currency, {int keep = 12}) => guardWrite(
    () => _db.customUpdate(
      'DELETE FROM recaps WHERE currency = ?1 AND period_start NOT IN '
      '(SELECT period_start FROM recaps WHERE currency = ?1 '
      'ORDER BY period_start DESC LIMIT ?2)',
      variables: [Variable.withString(currency.code), Variable.withInt(keep)],
      updates: {_db.recaps},
      updateKind: UpdateKind.delete,
    ),
  );

  /// Marks the recap seen (first time only). Returns the rows changed.
  Future<int> markSeen(
    String periodStart,
    Currency currency, {
    required int at,
  }) => guardWrite(
    () =>
        (_db.update(_db.recaps)..where(
              (r) =>
                  r.periodStart.equals(periodStart) &
                  r.currency.equals(currency.code) &
                  r.seenAt.isNull(),
            ))
            .write(RecapsCompanion(seenAt: Value(at))),
  );
}

/// The payload of [row] as a map. A stored text that is not a JSON object
/// is [DbCorruptException] without the text.
Map<String, Object?> recapPayloadOf(RecapRow row) {
  final Object? decoded;
  try {
    decoded = jsonDecode(row.payload);
  } on FormatException {
    throw DbCorruptException('RECAP_CORRUPT');
  }
  if (decoded is! Map<String, Object?>) {
    throw DbCorruptException('RECAP_CORRUPT');
  }
  return decoded;
}
