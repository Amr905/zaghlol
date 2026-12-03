// T-386: savings goals on the phone (PLAN-AHEAD, D-102; plan-ahead.md §3.1,
// §3.2). Create / edit / archive / delete, entries (manual, from a
// transaction, withdraw), the linked account, and the one set-aside figure
// every daily-figure caller uses (BR-GOAL-01).
//
// Money is integer minor units with an explicit currency (milligrams for a
// gold goal). Writes go through the DAOs (guardWrite, one transaction where
// several rows are involved). Failures are code-only; nothing here logs a
// goal name, an amount or an id (only a fixed [DiagCode] through [onEvent]).

import 'package:drift/drift.dart' show Value, Variable;
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/daos/categories_dao.dart' show systemCategoryId;
import '../../../core/db/daos/goal_entries_dao.dart';
import '../../../core/db/daos/goals_dao.dart';
import '../../../core/logging/diag_code.dart';
import '../domain/gate.dart';
import 'goal_entry_kinds.dart';

/// Moves transaction [txnId] to category [categoryId] by the normal category
/// path (the bulk-edit use case in the app).
typedef Recategorize = Future<void> Function(String txnId, String categoryId);

class GoalsRepository {
  GoalsRepository(
    this._db, {
    required this._nowMs,
    required this._newId,
    required this._offsetMinAt,
    this._recategorize,
    this._enabled = GoalsGate.enabled,
    this._onChanged,
    this._onEvent,
  }) : _goals = GoalsDao(_db),
       _entries = GoalEntriesDao(_db);

  final AppDatabase _db;
  final GoalsDao _goals;
  final GoalEntriesDao _entries;
  final int Function() _nowMs;
  final String Function() _newId;

  /// Local UTC offset in minutes at an instant (the user's zone).
  final int Function(int utcMs) _offsetMinAt;
  final Recategorize? _recategorize;
  final bool _enabled;
  final void Function()? _onChanged;
  final void Function(DiagCode code)? _onEvent;

  CivilDate get _today =>
      CivilDate.fromLocalMs(_nowMs(), _offsetMinAt(_nowMs()));

  void _changed(DiagCode? code) {
    if (code != null) _onEvent?.call(code);
    _onChanged?.call();
  }

  // --- goals -------------------------------------------------------------

  Future<List<GoalRow>> list({
    Set<String> statuses = const {GoalStatus.active},
  }) => _goals.list(statuses: statuses);

  Stream<List<GoalRow>> watch({
    Set<String> statuses = const {GoalStatus.active},
  }) => _goals.watch(statuses: statuses);

  Future<GoalRow?> byId(String id) => _goals.byId(id);

  /// Creates an active money goal; returns its id. A name already used by an
  /// active goal is [GoalWriteException.nameTaken].
  Future<String> createMoneyGoal({
    required String name,
    required String icon,
    Money? target,
    required Money planned,
    String? targetDate,
    bool reserve = true,
    String? linkedAccountId,
  }) async {
    await _requireFreeName(name);
    final id = _newId();
    await _goals.insertMoneyGoal(
      id: id,
      name: name,
      icon: icon,
      target: target,
      planned: planned,
      targetDate: targetDate,
      reserve: reserve,
      linkedAccountId: linkedAccountId,
      at: _nowMs(),
    );
    _changed(DiagCodes.goalCreated);
    return id;
  }

  Future<String> createGoldGoal({
    required String name,
    required String icon,
    required int karat,
    int? targetMilligrams,
    int plannedMilligrams = 0,
    String? targetDate,
  }) async {
    await _requireFreeName(name);
    final id = _newId();
    await _goals.insertGoldGoal(
      id: id,
      name: name,
      icon: icon,
      karat: karat,
      targetMilligrams: targetMilligrams,
      plannedMilligrams: plannedMilligrams,
      targetDate: targetDate,
      at: _nowMs(),
    );
    _changed(DiagCodes.goalCreated);
    return id;
  }

  Future<void> _requireFreeName(String name, {String? exceptId}) async {
    if (await _goals.activeNameTaken(name, exceptId: exceptId)) {
      throw GoalWriteException(GoalWriteException.nameTaken);
    }
  }

  /// Edits name, icon, date, reserve switch and linked account (null link
  /// removes it). Absent fields keep their value.
  Future<void> editDetails(
    String id, {
    String? name,
    String? icon,
    Value<String?> targetDate = const Value.absent(),
    bool? reserve,
    Value<String?> linkedAccountId = const Value.absent(),
  }) async {
    if (name != null) await _requireFreeName(name, exceptId: id);
    final n = await _goals.updateDetails(
      id,
      name: name,
      icon: icon,
      targetDate: targetDate,
      reserve: reserve,
      linkedAccountId: linkedAccountId,
      at: _nowMs(),
    );
    if (n == 0) throw GoalWriteException(GoalWriteException.notFound);
    _changed(null);
  }

  Future<void> setMoneyAmounts(
    String id, {
    Money? target,
    required Money planned,
  }) async {
    await _goals.setMoneyAmounts(
      id,
      target: target,
      planned: planned,
      at: _nowMs(),
    );
    _changed(null);
  }

  /// Links goal [id] to an account (or [accountId] null: unlinks). A linked
  /// goal sets nothing aside (FR-GOAL-03).
  Future<void> linkAccount(String id, String? accountId) =>
      editDetails(id, linkedAccountId: Value(accountId));

  Future<void> archive(String id) async {
    await _goals.archive(id, at: _nowMs());
    _changed(null);
  }

  Future<void> reactivate(String id) async {
    await _requireFreeName((await _require(id)).name, exceptId: id);
    await _goals.reactivate(id, at: _nowMs());
    _changed(null);
  }

  /// Deletes the goal and, by the foreign key, its entries. The transactions
  /// that were assigned to it stay as they are.
  Future<void> delete(String id) async {
    await _goals.delete(id);
    _changed(DiagCodes.goalDeleted);
  }

  Future<GoalRow> _require(String id) async {
    final g = await _goals.byId(id);
    if (g == null) throw GoalWriteException(GoalWriteException.notFound);
    return g;
  }

  // --- entries -----------------------------------------------------------

  /// The entries of [goalId] as domain values: soft-deleted transactions'
  /// entries are left out (an Undo brings them back), unknown kinds skipped.
  Future<List<GoalEntry>> entriesOf(String goalId) async =>
      (await _liveEntries(goalId: goalId))[goalId] ?? const [];

  Future<Map<String, List<GoalEntry>>> _liveEntries({String? goalId}) async {
    final rows = await _db
        .customSelect(
          'SELECT e.goal_id AS g, e.kind AS k, e.amount_minor AS a, '
          'e.entry_date AS d FROM goal_entries e '
          'LEFT JOIN transactions t ON t.id = e.txn_id '
          'WHERE (e.txn_id IS NULL OR t.deleted_at IS NULL) '
          'AND (?1 IS NULL OR e.goal_id = ?1)',
          variables: [Variable<String>(goalId)],
        )
        .get();
    final out = <String, List<GoalEntry>>{};
    for (final r in rows) {
      final kind = goalEntryKindOf(r.read<String>('k'));
      final date = CivilDate.tryParse(r.read<String>('d'));
      if (kind == null || date == null) continue;
      (out[r.read<String>('g')] ??= []).add(
        GoalEntry(date: date, kind: kind, minor: r.read<int>('a')),
      );
    }
    return out;
  }

  /// Saved so far (minor units, or milligrams), never below zero.
  Future<int> saved(String goalId) async =>
      savedAmount(await entriesOf(goalId));

  /// A manual deposit into money goal [goalId] ([date]: today when null).
  Future<void> addManual(String goalId, Money amount, {CivilDate? date}) =>
      _addMoney(goalId, GoalEntryKind.manual, amount, date);

  /// A withdrawal from money goal [goalId]. More than is saved is
  /// [GoalWriteException.withdrawExceedsSaved]; nothing is written.
  Future<void> withdraw(String goalId, Money amount, {CivilDate? date}) =>
      _addMoney(goalId, GoalEntryKind.withdraw, amount, date);

  Future<void> _addMoney(
    String goalId,
    GoalEntryKind kind,
    Money amount,
    CivilDate? date,
  ) async {
    final day = date ?? _today;
    await _guardWithdraw(goalId, kind, amount.minor, day);
    await _entries.addMoney(
      id: _newId(),
      goalId: goalId,
      kind: goalEntryKindCode(kind),
      amount: amount,
      entryDate: day.toIso(),
      at: _nowMs(),
    );
    _changed(DiagCodes.goalEntryAdded);
  }

  /// Gold goal deposit, in milligrams.
  Future<void> addGoldManual(
    String goalId,
    int milligrams, {
    CivilDate? date,
  }) => _addGold(goalId, GoalEntryKind.manual, milligrams, date);

  Future<void> withdrawGold(String goalId, int milligrams, {CivilDate? date}) =>
      _addGold(goalId, GoalEntryKind.withdraw, milligrams, date);

  Future<void> _addGold(
    String goalId,
    GoalEntryKind kind,
    int milligrams,
    CivilDate? date,
  ) async {
    final day = date ?? _today;
    await _guardWithdraw(goalId, kind, milligrams, day);
    await _entries.addGold(
      id: _newId(),
      goalId: goalId,
      kind: goalEntryKindCode(kind),
      milligrams: milligrams,
      entryDate: day.toIso(),
      at: _nowMs(),
    );
    _changed(DiagCodes.goalEntryAdded);
  }

  /// A withdraw above what is saved is refused, also when back-dated to a day
  /// where less was saved (the running total would hit its floor).
  Future<void> _guardWithdraw(
    String goalId,
    GoalEntryKind kind,
    int minor,
    CivilDate day,
  ) async {
    if (kind != GoalEntryKind.withdraw) return;
    final entries = await entriesOf(goalId);
    final now = savedAmount(entries);
    final after = savedAmount([
      ...entries,
      GoalEntry(date: day, kind: kind, minor: minor),
    ]);
    if (minor > now || after != now - minor) {
      throw GoalWriteException(GoalWriteException.withdrawExceedsSaved);
    }
  }

  Future<void> deleteEntry(String entryId) async {
    await _entries.delete(entryId);
    _changed(null);
  }

  /// Puts transaction [txnId] towards money goal [goalId] (FR-GOAL-02,
  /// BR-GOAL-03). Everything is checked before anything is written: the goal
  /// is a money goal, the transaction is live, an expense or transfer-out and
  /// not already in the goal, and **in the goal's currency** (FU-488:
  /// [CurrencyMismatch] otherwise). Then the transaction moves to the Savings
  /// category through the normal category path and the entry is added.
  Future<void> assignTransaction(String goalId, String txnId) async {
    final goal = await _require(goalId);
    if (goal.unit != GoalUnit.money) {
      throw GoalWriteException(GoalWriteException.unitMismatch);
    }
    final t = await _db
        .customSelect(
          'SELECT amount_minor AS a, currency AS c, direction AS d, '
          'occurred_at AS at, occurred_tz_offset_min AS off '
          'FROM transactions WHERE id = ?1 AND deleted_at IS NULL',
          variables: [Variable.withString(txnId)],
        )
        .getSingleOrNull();
    final direction = t?.read<String>('d');
    if (t == null || (direction != 'expense' && direction != 'transfer_out')) {
      throw GoalWriteException(GoalWriteException.txnNotEligible);
    }
    final currency = Currency.of(t.read<String>('c'));
    final own = Currency.of(goal.currency!);
    if (currency != own) throw CurrencyMismatch(own, currency);
    if ((await _entries.forTxn(txnId)).any((e) => e.goalId == goalId)) {
      throw GoalWriteException(GoalWriteException.txnNotEligible);
    }
    final amount = Money(currency, t.read<int>('a'));
    final day = CivilDate.fromLocalMs(t.read<int>('at'), t.read<int>('off'));
    await _recategorize?.call(txnId, systemCategoryId('savings'));
    await _entries.addMoney(
      id: _newId(),
      goalId: goalId,
      kind: goalEntryKindCode(GoalEntryKind.transaction),
      amount: amount,
      txnId: txnId,
      entryDate: day.toIso(),
      at: _nowMs(),
    );
    _changed(DiagCodes.goalEntryAdded);
  }

  // --- set aside ---------------------------------------------------------

  /// What active goals still set aside in [cycle], per currency (BR-GOAL-01).
  /// Only currencies with a qualifying goal appear; a missing key is zero.
  /// Empty while the local switch is off (ADR-028).
  Future<Map<Currency, Money>> setAsideByCurrency(Cycle cycle) async {
    if (!_enabled) return const {};
    final goals = await _goals.list();
    final entries = await _liveEntries();
    final plans = <Currency, List<GoalPlan>>{};
    final lists = <Currency, List<List<GoalEntry>>>{};
    for (final g in goals) {
      if (g.unit != GoalUnit.money || g.currency == null) continue;
      final c = Currency.of(g.currency!);
      (plans[c] ??= []).add(
        GoalPlan(
          currency: c,
          planned: Money(c, g.plannedMinor),
          reserve: g.reserve == 1,
          active: g.status == GoalStatus.active,
          linked: g.linkedAccountId != null,
        ),
      );
      (lists[c] ??= []).add(entries[g.id] ?? const []);
    }
    return {
      for (final c in plans.keys)
        c: setAsideTotal(
          budgetCurrency: c,
          plans: plans[c]!,
          entriesOf: lists[c]!,
          cycle: cycle,
        ),
    };
  }
}
