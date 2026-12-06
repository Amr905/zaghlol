// T-101: providers for S-22 / S-23. Widgets read these; none touches the DB.

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/app_database_providers.dart';
import '../../../core/db/daos/budgets_dao.dart';
import '../application/budget_providers.dart';
import '../../goals/data/goals_providers.dart' show readSetAside;
import '../application/cycle_app_wiring.dart';
import '../application/rollover_carry.dart';
import '../data/budget_mapper.dart';
import '../domain/budget_progress.dart';
import 'budget_view.dart';

/// 0 = the current cycle, -1 = the one before, and so on.
final budgetCycleOffsetProvider = NotifierProvider<BudgetCycleOffset, int>(
  BudgetCycleOffset.new,
  name: 'budgetCycleOffsetProvider',
);

class BudgetCycleOffset extends Notifier<int> {
  @override
  int build() => 0;

  void previous() => state = state - 1;
  void next() {
    if (state < 0) state = state + 1;
  }
}

/// Bumped by the editor after a save so S-22 recomputes.
final budgetEditVersionProvider = NotifierProvider<_Version, int>(
  _Version.new,
  name: 'budgetEditVersionProvider',
);

class _Version extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final categoryRowsProvider = FutureProvider<List<CategoryRow>>((ref) async {
  final db = await ref.watch(appDatabaseProvider.future);
  return (db.select(db.categories)
        ..where((c) => c.isArchived.equals(0))
        ..orderBy([(c) => OrderingTerm.asc(c.sort)]))
      .get();
});

/// Stored budgets (cycle period) of every currency.
final cycleBudgetRowsProvider = FutureProvider<List<BudgetRow>>((ref) async {
  ref.watch(budgetEditVersionProvider);
  final db = await ref.watch(appDatabaseProvider.future);
  return (db.select(
    db.budgets,
  )..where((b) => b.period.equals(BudgetPeriod.cycle))).get();
});

/// What S-22 and S-29 both need for one cycle: the cycle's totals, the stored
/// cycle budgets and the rollover carries. One loader, so the two screens
/// cannot drift (T-414, FU-540).
typedef _BudgetBasis = ({
  Map<Currency, CycleTotals> totals,
  List<BudgetSpec> specs,
  Map<String, Money> carries,
});

Future<_BudgetBasis> _loadBudgetBasis(
  Ref ref,
  PaydaySchedule schedule,
  Cycle cycle,
) async {
  final repo = await ref.watch(cycleRepositoryProvider.future);
  final rows = await ref.watch(cycleBudgetRowsProvider.future);
  final specs = [
    for (final r in rows)
      if (tryBudgetSpecOf(r) != null) tryBudgetSpecOf(r)!,
  ];
  return (
    totals: await repo.totals(cycle),
    specs: specs,
    carries: await rolloverCarries(
      cycles: repo,
      schedule: schedule,
      cycle: cycle,
      specs: specs,
    ),
  );
}

/// The progress of every category budget (non-annual) in [cycle], keyed by
/// (category id, currency): the same numbers S-22's rows show, rollover
/// included. S-29's "left of budget" reads this (charts-plus §3.2).
Future<Map<(String, Currency), BudgetProgress>> budgetProgressFor(
  Ref ref,
  Cycle cycle,
) async {
  final schedule = await ref.watch(paydayScheduleProvider.future);
  ref.watch(cycleDataVersionProvider);
  final basis = await _loadBudgetBasis(ref, schedule, cycle);
  return {
    for (final s in basis.specs)
      if (s.categoryId != null && !s.annual)
        (s.categoryId!, s.limit.currency): evaluateBudget(
          s,
          basis.totals,
          carry: basis.carries[s.id],
        ),
  };
}

final budgetScreenDataProvider = FutureProvider<BudgetScreenData>((ref) async {
  final schedule = await ref.watch(paydayScheduleProvider.future);
  final repo = await ref.watch(cycleRepositoryProvider.future);
  final today = ref.watch(todayProvider);
  ref.watch(cycleDataVersionProvider);
  final rows = await ref.watch(cycleBudgetRowsProvider.future);
  final cats = {
    for (final c in await ref.watch(categoryRowsProvider.future)) c.id: c,
  };
  final offset = ref.watch(budgetCycleOffsetProvider);
  var cycle = schedule.cycleOn(today);
  for (var i = 0; i < -offset; i++) {
    cycle = schedule.cycleOn(cycle.start.plusDays(-1));
  }
  final basisOf = await _loadBudgetBasis(ref, schedule, cycle);
  final totals = basisOf.totals;
  final specs = basisOf.specs;
  final carries = basisOf.carries;
  final basis = await repo.cycleBudgets();
  return buildBudgetScreenData(
    cycle: cycle,
    today: today,
    totals: totals,
    basis: {
      for (final e in basis.entries)
        e.key: e.value + basisCarry(e.key, specs, carries),
    },
    carries: carries,
    setAside: await readSetAside(ref, cycle),
    budgets: [
      for (final r in rows)
        if (r.categoryId != null && tryBudgetSpecOf(r) != null)
          BudgetInput(
            spec: tryBudgetSpecOf(r)!,
            nameAr: cats[r.categoryId]?.nameAr ?? r.categoryId!,
            nameEn: cats[r.categoryId]?.nameEn ?? r.categoryId!,
          ),
    ],
    calendarMonth: schedule.eras.length == 1 && schedule.currentDay == 1,
    hasPrevious: offset > -24,
  );
});
