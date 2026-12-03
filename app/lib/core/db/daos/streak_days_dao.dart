// T-381: closed streak days (PLAN-AHEAD, D-105; BR-STK-01/02, plan-ahead.md
// §2, §3.5). One row per civil day and currency; re-closing a day (a change
// in the last 7 days) replaces it. Limit and spend must share the row's
// currency ([CurrencyMismatch] before any SQL). Writes go through
// guardWrite; nothing here logs.

import 'package:drift/drift.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../app_database.dart';
import 'write_errors.dart';

class StreakDaysDao {
  StreakDaysDao(this._db);

  final AppDatabase _db;

  /// Writes (or rewrites) the closed [day] (`YYYY-MM-DD`) in the currency of
  /// [limit] and [spend]. [limit] is never below 0.
  Future<void> upsert({
    required String day,
    required Money limit,
    required Money spend,
    required bool kept,
    required int closedAt,
  }) async {
    if (limit.currency != spend.currency) {
      throw CurrencyMismatch(limit.currency, spend.currency);
    }
    await guardWrite(
      () => _db
          .into(_db.streakDays)
          .insertOnConflictUpdate(
            StreakDaysCompanion.insert(
              day: day,
              currency: limit.currency.code,
              limitMinor: limit.toStorage().minor,
              spendMinor: spend.toStorage().minor,
              kept: kept ? 1 : 0,
              closedAt: closedAt,
            ),
          ),
    );
  }

  /// Days of [currency] in [from]..[to] (inclusive), oldest first.
  Future<List<StreakDayRow>> range(
    Currency currency, {
    required String from,
    required String to,
  }) =>
      (_db.select(_db.streakDays)
            ..where(
              (s) =>
                  s.currency.equals(currency.code) &
                  s.day.isBiggerOrEqualValue(from) &
                  s.day.isSmallerOrEqualValue(to),
            )
            ..orderBy([(s) => OrderingTerm.asc(s.day)]))
          .get();

  /// The latest closed day of [currency], or null.
  Future<String?> lastClosedDay(Currency currency) async =>
      (await (_db.select(_db.streakDays)
                ..where((s) => s.currency.equals(currency.code))
                ..orderBy([(s) => OrderingTerm.desc(s.day)])
                ..limit(1))
              .getSingleOrNull())
          ?.day;

  /// Deletes the days of [currency] from [from] on (a recompute follows).
  Future<int> deleteFrom(Currency currency, String from) => guardWrite(
    () =>
        (_db.delete(_db.streakDays)..where(
              (s) =>
                  s.currency.equals(currency.code) &
                  s.day.isBiggerOrEqualValue(from),
            ))
            .go(),
  );
}
