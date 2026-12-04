// T-381: savings goals (PLAN-AHEAD, D-102; plan-ahead.md §2, §3.2). A goal
// is in money (minor units of its currency) or in gold (milligrams of one
// karat). Amounts go in as [Money] for a money goal, so a Money in another
// currency is refused before any SQL ([CurrencyMismatch]); a gold amount is
// an int of milligrams. Writes go through guardWrite; nothing here logs (a
// goal name is the user's text).

import 'package:drift/drift.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../app_database.dart';
import 'write_errors.dart';

/// `goals.unit` values.
abstract final class GoalUnit {
  static const String money = 'money';
  static const String gold = 'gold';
}

/// `goals.status` values.
abstract final class GoalStatus {
  static const String active = 'active';
  static const String reached = 'reached';
  static const String archived = 'archived';
}

/// A goal write refused before any SQL. Code only, never a value.
final class GoalWriteException extends SafeException {
  GoalWriteException(super.code);

  /// The goal does not exist.
  static const String notFound = 'GOAL_NOT_FOUND';

  /// A money amount for a gold goal, or a gold amount for a money goal.
  static const String unitMismatch = 'GOAL_UNIT_MISMATCH';

  /// A withdraw of more than is saved (T-386).
  static const String withdrawExceedsSaved = 'GOAL_WITHDRAW_EXCEEDS_SAVED';

  /// Another active goal already has the name (T-386).
  static const String nameTaken = 'GOAL_NAME_TAKEN';

  /// The transaction cannot be assigned to a goal: missing, deleted, not an
  /// expense or transfer-out, or already in the goal (T-386).
  static const String txnNotEligible = 'GOAL_TXN_NOT_ELIGIBLE';

  /// The transaction is already assigned to another goal (T-404, m-4).
  static const String txnAlreadyAssigned = 'GOAL_TXN_ALREADY_ASSIGNED';

  /// The account to link does not exist (or was merged away) (T-404).
  static const String linkAccountNotFound = 'GOAL_LINK_ACCOUNT_NOT_FOUND';

  /// The account to link is hidden (D-101) (T-404).
  static const String linkAccountHidden = 'GOAL_LINK_ACCOUNT_HIDDEN';

  /// The account is already linked to another goal (FR-GOAL-03) (T-404).
  static const String linkAccountTaken = 'GOAL_LINK_ACCOUNT_TAKEN';
}

class GoalsDao {
  GoalsDao(this._db);

  final AppDatabase _db;

  /// Inserts an active money goal. [target] (optional: an open-ended goal)
  /// and [planned] (per month) must share one currency, the goal's, else
  /// [CurrencyMismatch] and nothing is written.
  Future<void> insertMoneyGoal({
    required String id,
    required String name,
    required String icon,
    Money? target,
    required Money planned,
    String? targetDate,
    bool reserve = true,
    String? linkedAccountId,
    int sortOrder = 0,
    required int at,
  }) async {
    if (target != null && target.currency != planned.currency) {
      throw CurrencyMismatch(target.currency, planned.currency);
    }
    await guardWrite(
      () => _db
          .into(_db.goals)
          .insert(
            GoalsCompanion.insert(
              id: id,
              name: name,
              icon: icon,
              unit: GoalUnit.money,
              currency: Value(planned.currency.code),
              targetMinor: Value(target?.toStorage().minor),
              targetDate: Value(targetDate),
              plannedMinor: Value(planned.toStorage().minor),
              reserve: Value(reserve ? 1 : 0),
              linkedAccountId: Value(linkedAccountId),
              status: GoalStatus.active,
              sortOrder: Value(sortOrder),
              createdAt: at,
              updatedAt: at,
            ),
          ),
    );
  }

  /// Inserts an active gold goal of [karat] (18, 21 or 24). Amounts are
  /// milligrams. A gold goal never sets money aside, so `reserve` is 0.
  Future<void> insertGoldGoal({
    required String id,
    required String name,
    required String icon,
    required int karat,
    int? targetMilligrams,
    int plannedMilligrams = 0,
    String? targetDate,
    int sortOrder = 0,
    required int at,
  }) => guardWrite(
    () => _db
        .into(_db.goals)
        .insert(
          GoalsCompanion.insert(
            id: id,
            name: name,
            icon: icon,
            unit: GoalUnit.gold,
            karat: Value(karat),
            targetMinor: Value(targetMilligrams),
            targetDate: Value(targetDate),
            plannedMinor: Value(plannedMilligrams),
            reserve: const Value(0),
            status: GoalStatus.active,
            sortOrder: Value(sortOrder),
            createdAt: at,
            updatedAt: at,
          ),
        ),
  );

  Future<GoalRow?> byId(String id) =>
      (_db.select(_db.goals)..where((g) => g.id.equals(id))).getSingleOrNull();

  /// Goals with [statuses] (default: active), by sort order then creation.
  Future<List<GoalRow>> list({
    Set<String> statuses = const {GoalStatus.active},
  }) => _ordered(statuses).get();

  /// [list], now and after every change.
  Stream<List<GoalRow>> watch({
    Set<String> statuses = const {GoalStatus.active},
  }) => _ordered(statuses).watch();

  SimpleSelectStatement<Goals, GoalRow> _ordered(Set<String> s) =>
      _db.select(_db.goals)
        ..where((g) => g.status.isIn(s.toList()))
        ..orderBy([
          (g) => OrderingTerm.asc(g.sortOrder),
          (g) => OrderingTerm.asc(g.createdAt),
          (g) => OrderingTerm.asc(g.id),
        ]);

  /// True when an active goal other than [exceptId] has exactly [name]
  /// (names are unique among active goals, plan-ahead.md §2).
  Future<bool> activeNameTaken(String name, {String? exceptId}) async {
    final q = _db.select(_db.goals)
      ..where(
        (g) =>
            g.status.equals(GoalStatus.active) &
            g.name.equals(name) &
            (exceptId == null
                ? const Constant(true)
                : g.id.isNotValue(exceptId)),
      )
      ..limit(1);
    return (await q.getSingleOrNull()) != null;
  }

  /// Name, icon, date, reserve and linked account. Absent fields keep their
  /// value. Returns the rows changed (0 or 1).
  Future<int> updateDetails(
    String id, {
    String? name,
    String? icon,
    Value<String?> targetDate = const Value.absent(),
    bool? reserve,
    Value<String?> linkedAccountId = const Value.absent(),
    required int at,
  }) => guardWrite(
    () => (_db.update(_db.goals)..where((g) => g.id.equals(id))).write(
      GoalsCompanion(
        name: name == null ? const Value.absent() : Value(name),
        icon: icon == null ? const Value.absent() : Value(icon),
        targetDate: targetDate,
        reserve: reserve == null
            ? const Value.absent()
            : Value(reserve ? 1 : 0),
        linkedAccountId: linkedAccountId,
        updatedAt: Value(at),
      ),
    ),
  );

  /// Sets the target (null: open-ended) and monthly plan of money goal [id].
  /// Both must be in the goal's currency ([CurrencyMismatch]); a gold goal is
  /// [GoalWriteException.unitMismatch]. One transaction.
  Future<int> setMoneyAmounts(
    String id, {
    Money? target,
    required Money planned,
    required int at,
  }) => guardWrite(
    () => _db.transaction(() async {
      final goal = await _require(id);
      if (goal.unit != GoalUnit.money) {
        throw GoalWriteException(GoalWriteException.unitMismatch);
      }
      final own = Currency.of(goal.currency!);
      for (final m in [target, planned]) {
        if (m != null && m.currency != own) {
          throw CurrencyMismatch(own, m.currency);
        }
      }
      return (_db.update(_db.goals)..where((g) => g.id.equals(id))).write(
        GoalsCompanion(
          targetMinor: Value(target?.toStorage().minor),
          plannedMinor: Value(planned.toStorage().minor),
          updatedAt: Value(at),
        ),
      );
    }),
  );

  /// Sets the target (null: open-ended) and monthly plan of gold goal [id],
  /// in milligrams; a money goal is [GoalWriteException.unitMismatch].
  Future<int> setGoldAmounts(
    String id, {
    int? targetMilligrams,
    required int plannedMilligrams,
    required int at,
  }) => guardWrite(
    () => _db.transaction(() async {
      final goal = await _require(id);
      if (goal.unit != GoalUnit.gold) {
        throw GoalWriteException(GoalWriteException.unitMismatch);
      }
      return (_db.update(_db.goals)..where((g) => g.id.equals(id))).write(
        GoalsCompanion(
          targetMinor: Value(targetMilligrams),
          plannedMinor: Value(plannedMilligrams),
          updatedAt: Value(at),
        ),
      );
    }),
  );

  /// Marks active goal [id] reached at [at]. Returns 1 only for the call
  /// that changed it (an already reached or archived goal stays as it is),
  /// so the "reached" moment fires once.
  Future<int> markReached(String id, {required int at}) => guardWrite(
    () =>
        (_db.update(_db.goals)..where(
              (g) => g.id.equals(id) & g.status.equals(GoalStatus.active),
            ))
            .write(
              GoalsCompanion(
                status: const Value(GoalStatus.reached),
                reachedAt: Value(at),
                updatedAt: Value(at),
              ),
            ),
  );

  /// Archives goal [id] (kept with its entries; `reached_at` kept).
  Future<int> archive(String id, {required int at}) => _setStatus(
    id,
    GoalsCompanion(
      status: const Value(GoalStatus.archived),
      updatedAt: Value(at),
    ),
  );

  /// Makes goal [id] active again and clears `reached_at`.
  Future<int> reactivate(String id, {required int at}) => _setStatus(
    id,
    GoalsCompanion(
      status: const Value(GoalStatus.active),
      reachedAt: const Value(null),
      updatedAt: Value(at),
    ),
  );

  Future<int> _setStatus(String id, GoalsCompanion row) => guardWrite(
    () => (_db.update(_db.goals)..where((g) => g.id.equals(id))).write(row),
  );

  /// Sets `sort_order` to each goal's index in [ids], in one transaction.
  Future<void> reorder(List<String> ids, {required int at}) => guardWrite(
    () => _db.transaction(() async {
      for (var i = 0; i < ids.length; i++) {
        await (_db.update(_db.goals)..where((g) => g.id.equals(ids[i]))).write(
          GoalsCompanion(sortOrder: Value(i), updatedAt: Value(at)),
        );
      }
    }),
  );

  /// Deletes goal [id]; its entries go with it (foreign key cascade).
  Future<int> delete(String id) => guardWrite(
    () => (_db.delete(_db.goals)..where((g) => g.id.equals(id))).go(),
  );

  Future<GoalRow> _require(String id) async {
    final goal = await byId(id);
    if (goal == null) throw GoalWriteException(GoalWriteException.notFound);
    return goal;
  }
}
