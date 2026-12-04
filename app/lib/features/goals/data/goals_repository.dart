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

/// One counted entry with its live amount and date (S-48 history).
final class GoalHistoryEntry {
  const GoalHistoryEntry({
    required this.id,
    required this.goalId,
    required this.kind,
    required this.minor,
    required this.date,
    this.txnId,
    this.note,
  });

  final String id;
  final String goalId;
  final GoalEntryKind kind;
  final int minor;
  final CivilDate date;
  final String? txnId;
  final String? note;
}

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
    await _checkLink(null, planned.currency, linkedAccountId);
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
    final link = linkedAccountId.present ? linkedAccountId.value : null;
    if (link != null) {
      final g = await _require(id);
      if (g.unit != GoalUnit.money) {
        throw GoalWriteException(GoalWriteException.unitMismatch);
      }
      await _checkLink(id, Currency.of(g.currency!), link);
    }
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

  /// Gold goal: target (null: open-ended) and per-payday plan, milligrams.
  Future<void> setGoldAmounts(
    String id, {
    int? targetMilligrams,
    required int plannedMilligrams,
  }) async {
    await _goals.setGoldAmounts(
      id,
      targetMilligrams: targetMilligrams,
      plannedMilligrams: plannedMilligrams,
      at: _nowMs(),
    );
    _changed(null);
  }

  /// A linked account must exist, be visible (D-101), be in the goal's
  /// currency (D-98) and not be linked to another goal (FR-GOAL-03). Code-only
  /// errors; [CurrencyMismatch] for the currency.
  Future<void> _checkLink(
    String? goalId,
    Currency currency,
    String? accountId,
  ) async {
    if (accountId == null) return;
    final a = await _db
        .customSelect(
          'SELECT default_currency AS c, is_hidden AS h FROM accounts '
          'WHERE id = ?1 AND merged_into_id IS NULL',
          variables: [Variable.withString(accountId)],
        )
        .getSingleOrNull();
    if (a == null) {
      throw GoalWriteException(GoalWriteException.linkAccountNotFound);
    }
    if (a.read<int>('h') == 1) {
      throw GoalWriteException(GoalWriteException.linkAccountHidden);
    }
    final own = Currency.of(a.read<String>('c'));
    if (own != currency) throw CurrencyMismatch(currency, own);
    final taken = await _db
        .customSelect(
          'SELECT 1 AS x FROM goals WHERE linked_account_id = ?1 '
          "AND status <> 'archived' AND (?2 IS NULL OR id <> ?2) LIMIT 1",
          variables: [Variable.withString(accountId), Variable<String>(goalId)],
        )
        .getSingleOrNull();
    if (taken != null) {
      throw GoalWriteException(GoalWriteException.linkAccountTaken);
    }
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

  /// A `txn` entry follows its transaction (T-404, m-3, m-1): its amount and
  /// date are read from the live transaction, and it counts only while the
  /// transaction is live, in the goal's currency and still in the Savings
  /// category (EC-75; moving it back, or an Undo, brings it back).
  Future<Map<String, List<GoalEntry>>> _liveEntries({String? goalId}) async {
    final out = <String, List<GoalEntry>>{};
    for (final e in await _liveRows(goalId: goalId)) {
      (out[e.goalId] ??= []).add(
        GoalEntry(date: e.date, kind: e.kind, minor: e.minor),
      );
    }
    return out;
  }

  /// The history of [goalId] (S-48): the same live join as [saved], so the
  /// listed amounts add up to the saved figure. Entries that no longer count
  /// are left out. Newest first.
  Future<List<GoalHistoryEntry>> historyOf(String goalId) async {
    final rows = await _liveRows(goalId: goalId);
    rows.sort((a, b) {
      final c = b.date.compareTo(a.date);
      return c != 0 ? c : b.id.compareTo(a.id);
    });
    return rows;
  }

  /// T-399: the counted entries of every goal (the export's Goal entries
  /// sheet): the same live join as [historyOf], in no particular order.
  Future<List<GoalHistoryEntry>> countedEntriesOfAll() => _liveRows();

  /// Ids of the transactions whose goal entry counts right now (live, in the
  /// goal's currency, still in Savings): the streak leaves out only these
  /// (FU-505). Same join as [saved] and [historyOf].
  Future<Set<String>> countedTxnIds() async => {
    for (final e in await _liveRows())
      if (e.txnId != null) e.txnId!,
  };

  Future<List<GoalHistoryEntry>> _liveRows({String? goalId}) async {
    final rows = await _db
        .customSelect(
          'SELECT e.id AS id, e.goal_id AS g, e.kind AS k, '
          'e.amount_minor AS a, e.entry_date AS d, e.txn_id AS x, '
          'e.note AS n, t.amount_minor AS ta, t.occurred_at AS tat, '
          't.occurred_tz_offset_min AS toff FROM goal_entries e '
          'JOIN goals g ON g.id = e.goal_id '
          'LEFT JOIN transactions t ON t.id = e.txn_id '
          'WHERE (e.txn_id IS NULL OR (t.deleted_at IS NULL '
          'AND t.category_id = ?2 AND t.currency = g.currency)) '
          'AND (?1 IS NULL OR e.goal_id = ?1)',
          variables: [
            Variable<String>(goalId),
            Variable.withString(systemCategoryId('savings')),
          ],
        )
        .get();
    final out = <GoalHistoryEntry>[];
    for (final r in rows) {
      final kind = goalEntryKindOf(r.read<String>('k'));
      if (kind == null) continue;
      final live = kind == GoalEntryKind.transaction;
      final date = live
          ? CivilDate.fromLocalMs(r.read<int>('tat'), r.read<int>('toff'))
          : CivilDate.tryParse(r.read<String>('d'));
      if (date == null) continue;
      out.add(
        GoalHistoryEntry(
          id: r.read<String>('id'),
          goalId: r.read<String>('g'),
          kind: kind,
          minor: live ? r.read<int>('ta') : r.read<int>('a'),
          date: date,
          txnId: r.readNullable<String>('x'),
          note: r.readNullable<String>('n'),
        ),
      );
    }
    return out;
  }

  /// Saved so far (minor units, or milligrams), never below zero.
  /// A goal linked to an account saves what the account holds (§3.2); see
  /// [savedState] for the "not counted" case.
  Future<int> saved(String goalId) async => (await savedState(goalId)).minor;

  /// Saved so far and whether it counts. A goal linked to a hidden account is
  /// `counted: false` with 0 (D-101); a linked goal otherwise saves the
  /// account's balance in the goal's currency (never below 0, 0 when the
  /// account has no balance row).
  Future<({int minor, bool counted})> savedState(String goalId) async {
    final g = await _require(goalId);
    final link = g.linkedAccountId;
    if (link == null || g.unit != GoalUnit.money) {
      return (minor: savedAmount(await entriesOf(goalId)), counted: true);
    }
    final r = await _db
        .customSelect(
          'SELECT a.is_hidden AS h, b.balance_minor AS b FROM accounts a '
          'LEFT JOIN account_balances b ON b.account_id = a.id '
          'AND b.currency = ?2 WHERE a.id = ?1',
          variables: [
            Variable.withString(link),
            Variable.withString(g.currency!),
          ],
        )
        .getSingleOrNull();
    if (r == null || r.read<int>('h') == 1) return (minor: 0, counted: false);
    final bal = r.readNullable<int>('b') ?? 0;
    return (minor: bal < 0 ? 0 : bal, counted: true);
  }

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
    final amount = Money(currency, t.read<int>('a'));
    final day = CivilDate.fromLocalMs(t.read<int>('at'), t.read<int>('off'));
    // One database transaction: the re-categorisation is rolled back when the
    // entry cannot be written (m-5), and the "already assigned" check shares
    // it with the insert (m-4).
    await _db.transaction(() async {
      for (final e in await _entries.forTxn(txnId)) {
        throw GoalWriteException(
          e.goalId == goalId
              ? GoalWriteException.txnNotEligible
              : GoalWriteException.txnAlreadyAssigned,
        );
      }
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
    });
    _changed(DiagCodes.goalEntryAdded);
  }

  // --- recap -------------------------------------------------------------

  /// T-394: what active and finished money goals took in during [cycle], per
  /// goal currency: deposits and assigned transactions minus withdrawals
  /// dated inside it, from the same live join as [saved]. Currencies with a
  /// net of zero or less are left out. Gold goals are not money and are
  /// skipped. Empty while the local switch is off.
  Future<Map<Currency, Money>> entriesNetInCycle(Cycle cycle) async {
    if (!_enabled) return const {};
    final goals = {for (final g in await _goals.list()) g.id: g};
    final sums = <Currency, int>{};
    for (final e in await _liveRows()) {
      final g = goals[e.goalId];
      if (g == null || g.unit != GoalUnit.money || g.currency == null) continue;
      if (!cycle.contains(e.date)) continue;
      final c = Currency.of(g.currency!);
      sums[c] =
          (sums[c] ?? 0) +
          (e.kind == GoalEntryKind.withdraw ? -e.minor : e.minor);
    }
    return {
      for (final e in sums.entries)
        if (e.value > 0) e.key: Money(e.key, e.value),
    };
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
