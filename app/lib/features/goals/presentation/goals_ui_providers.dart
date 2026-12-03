// T-387: state behind the goals screens. Widgets read these providers only;
// the repository is called through its public methods.

import 'package:drift/drift.dart' show Variable;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/app_database_providers.dart';
import '../../../core/db/daos/categories_dao.dart' show systemCategoryId;
import '../../../core/db/daos/goal_entries_dao.dart';
import '../../../core/db/daos/goals_dao.dart' show GoalStatus;
import '../../budget/application/budget_providers.dart';
import '../../transactions/data/transactions_providers.dart' show clockProvider;
import '../../accounts/data/accounts_providers.dart';
import '../data/goals_providers.dart';
import 'goal_view.dart';

CivilDate _today(Ref ref) {
  final ms = ref.read(clockProvider)().toUtc().millisecondsSinceEpoch;
  return CivilDate.fromLocalMs(
    ms,
    ref.read(localZoneProvider).offsetAtInstant(ms),
  );
}

Future<List<GoalView>> _views(Ref ref, Set<String> statuses) async {
  ref.watch(goalsDataVersionProvider);
  final repo = await ref.watch(goalsRepositoryProvider.future);
  final schedule = await ref.watch(paydayScheduleProvider.future);
  final today = _today(ref);
  final rows = await repo.list(statuses: statuses);
  return [
    for (final r in rows)
      buildGoalView(
        row: r,
        entries: await repo.entriesOf(r.id),
        schedule: schedule,
        today: today,
      ),
  ];
}

/// Active and reached goals, in the user's order.
final goalsOverviewProvider = FutureProvider.autoDispose<List<GoalView>>(
  (ref) => _views(ref, {GoalStatus.active, GoalStatus.reached}),
  name: 'goalsOverviewProvider',
);

final archivedGoalsProvider = FutureProvider.autoDispose<List<GoalView>>(
  (ref) => _views(ref, {GoalStatus.archived}),
  name: 'archivedGoalsProvider',
);

/// One goal (any status); null when it no longer exists.
final goalViewProvider = FutureProvider.autoDispose.family<GoalView?, String>((
  ref,
  id,
) async {
  ref.watch(goalsDataVersionProvider);
  final repo = await ref.watch(goalsRepositoryProvider.future);
  final row = await repo.byId(id);
  if (row == null) return null;
  return buildGoalView(
    row: row,
    entries: await repo.entriesOf(id),
    schedule: await ref.watch(paydayScheduleProvider.future),
    today: _today(ref),
  );
});

/// One line of a goal's history (S-48).
final class GoalHistoryItem {
  const GoalHistoryItem({
    required this.id,
    required this.kind,
    required this.minor,
    required this.date,
    this.txnId,
    this.note,
  });

  final String id;
  final GoalEntryKind kind;
  final int minor;
  final CivilDate date;
  final String? txnId;
  final String? note;
}

GoalEntryKind? _kind(String code) => switch (code) {
  GoalEntryKindCode.manual => GoalEntryKind.manual,
  GoalEntryKindCode.txn => GoalEntryKind.transaction,
  GoalEntryKindCode.withdraw => GoalEntryKind.withdraw,
  _ => null,
};

List<GoalHistoryItem> _history(List<GoalEntryRow> rows) {
  final out = <GoalHistoryItem>[];
  for (final r in rows) {
    final kind = _kind(r.kind);
    final date = CivilDate.tryParse(r.entryDate);
    if (kind == null || date == null) continue;
    out.add(
      GoalHistoryItem(
        id: r.id,
        kind: kind,
        minor: r.amountMinor,
        date: date,
        txnId: r.txnId,
        note: r.note,
      ),
    );
  }
  out.sort((a, b) {
    final c = b.date.compareTo(a.date);
    return c != 0 ? c : b.id.compareTo(a.id);
  });
  return out;
}

/// Newest first.
final goalHistoryProvider = FutureProvider.autoDispose
    .family<List<GoalHistoryItem>, String>((ref, goalId) async {
      ref.watch(goalsDataVersionProvider);
      final db = await ref.watch(appDatabaseProvider.future);
      return _history(await GoalEntriesDao(db).of(goalId));
    });

/// The goal a transaction was put towards, if any (S-12 chip).
final class TxnGoalLink {
  const TxnGoalLink({required this.entryId, required this.goalId});
  final String entryId;
  final String goalId;
}

final txnGoalProvider = FutureProvider.autoDispose.family<TxnGoalLink?, String>(
  (ref, txnId) async {
    ref.watch(goalsDataVersionProvider);
    final db = await ref.watch(appDatabaseProvider.future);
    final rows = await GoalEntriesDao(db).forTxn(txnId);
    if (rows.isEmpty) return null;
    return TxnGoalLink(entryId: rows.first.id, goalId: rows.first.goalId);
  },
);

/// A transaction that can be put towards a goal (S-48 "Pick a transaction").
final class GoalTxnCandidate {
  const GoalTxnCandidate({
    required this.id,
    required this.label,
    required this.money,
    required this.date,
  });

  final String id;
  final String label;
  final Money money;
  final CivilDate date;
}

/// Recent transfers out and Savings-category spending in [currency] that are
/// not in any goal yet.
final goalTxnCandidatesProvider = FutureProvider.autoDispose
    .family<List<GoalTxnCandidate>, String>((ref, currency) async {
      ref.watch(goalsDataVersionProvider);
      final db = await ref.watch(appDatabaseProvider.future);
      final rows = await db
          .customSelect(
            "SELECT id, COALESCE(merchant_norm, merchant_raw, '') AS m, "
            'amount_minor AS a, occurred_at AS at, '
            'occurred_tz_offset_min AS off FROM transactions '
            'WHERE deleted_at IS NULL AND currency = ?1 '
            "AND direction IN ('expense', 'transfer_out') "
            "AND (direction = 'transfer_out' OR category_id = ?2) "
            'AND id NOT IN (SELECT txn_id FROM goal_entries '
            'WHERE txn_id IS NOT NULL) '
            'ORDER BY occurred_at DESC LIMIT 30',
            variables: [
              Variable.withString(currency),
              Variable.withString(systemCategoryId('savings')),
            ],
          )
          .get();
      final cur = Currency.of(currency);
      return [
        for (final r in rows)
          GoalTxnCandidate(
            id: r.read<String>('id'),
            label: r.read<String>('m'),
            money: Money(cur, r.read<int>('a')),
            date: CivilDate.fromLocalMs(r.read<int>('at'), r.read<int>('off')),
          ),
      ];
    });

/// The label of the account a goal follows (S-48 "Follows ..."); null when
/// the account is gone.
final goalAccountLabelProvider = FutureProvider.autoDispose
    .family<String?, String>((ref, accountId) async {
      final repo = await ref.watch(accountsRepositoryProvider.future);
      return (await repo.byId(accountId))?.label;
    });
