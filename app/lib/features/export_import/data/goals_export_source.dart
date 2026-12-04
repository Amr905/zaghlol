// T-399 (FR-GOAL-09): maps goals and their counted entries to the export's
// plain rows. Reads through [GoalsRepository], so the Goal entries sheet
// shows the same figures as S-48 (T-404 live join). Nothing here logs.

import '../../../core/db/daos/goals_dao.dart' show GoalStatus, GoalUnit;
import '../../goals/data/goal_entry_kinds.dart';
import '../../goals/data/goals_repository.dart';
import '../application/export.dart';

/// Every goal (active, reached, archived, in the list's order) and the
/// entries that count, oldest first within each goal.
Future<GoalsExport> loadGoalsExport(GoalsRepository repo) async {
  final goals = await repo.list(
    statuses: const {
      GoalStatus.active,
      GoalStatus.reached,
      GoalStatus.archived,
    },
  );
  final rows = <GoalExportRow>[];
  for (final g in goals) {
    final saved = await repo.savedState(g.id);
    rows.add(
      GoalExportRow(
        id: g.id,
        name: g.name,
        icon: g.icon,
        gold: g.unit == GoalUnit.gold,
        currency: g.currency,
        karat: g.karat,
        targetMinor: g.targetMinor,
        plannedMinor: g.plannedMinor,
        savedMinor: saved.counted ? saved.minor : null,
        targetDate: g.targetDate,
        reserve: g.reserve != 0,
        linkedAccountId: g.linkedAccountId,
        status: g.status,
        sortOrder: g.sortOrder,
        reachedAtMs: g.reachedAt,
        createdAtMs: g.createdAt,
      ),
    );
  }
  final order = {for (var i = 0; i < goals.length; i++) goals[i].id: i};
  final entries = (await repo.countedEntriesOfAll())
    ..retainWhere((e) => order.containsKey(e.goalId))
    ..sort((a, b) {
      var c = order[a.goalId]!.compareTo(order[b.goalId]!);
      if (c == 0) c = a.date.compareTo(b.date);
      return c != 0 ? c : a.id.compareTo(b.id);
    });
  return GoalsExport(rows, [
    for (final e in entries)
      GoalEntryExportRow(
        id: e.id,
        goalId: e.goalId,
        date: e.date.toIso(),
        kind: goalEntryKindCode(e.kind),
        minor: e.minor,
        txnId: e.txnId,
        note: e.note,
      ),
  ]);
}
