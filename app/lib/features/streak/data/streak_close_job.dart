// T-392 (PLAN-AHEAD, D-105; BR-STK-01/02, plan-ahead.md §3.5): closes streak
// days. One [run] closes the days after the last closed day up to yesterday
// (35 days at most) and recomputes the last 7 days, so it is the app-open job
// and the "transactions changed" job at once. Rows are keyed by (day,
// currency) and written by upsert: a second run, a clock set back or a zone
// change rewrites a day and never adds one. A broken run has no code path to
// a notification, a mascot trigger or a fired alert (BR-STK-02). Money stays
// integer minor units; nothing here logs.

import 'dart:async';

import 'package:drift/drift.dart' show Variable;
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/app_database.dart' hide Settings;
import '../../../core/db/daos/fired_alerts_dao.dart';
import '../../../core/db/daos/streak_days_dao.dart';
import '../../../core/settings/settings_keys.dart';
import '../../../core/settings/settings_repository.dart';
import '../../budget/data/cycle_repository.dart';
import '../../ingestion/domain/ingest_ports.dart' show LocalZone;
import '../domain/gate.dart';

/// `fired_alerts.kind` of a streak milestone.
const String streakMilestoneKind = 'streak_milestone';

/// What one [StreakCloseJob.run] did.
final class StreakCloseResult {
  const StreakCloseResult({
    this.daysWritten = 0,
    this.run = 0,
    this.best = 0,
    this.milestones = const [],
  });

  /// Rows written (or rewritten), all currencies.
  final int daysWritten;

  /// The current run (consecutive kept days ending yesterday), primary
  /// currency.
  final int run;
  final int best;

  /// Milestones this call fired for the first time.
  final List<int> milestones;
}

class StreakCloseJob {
  StreakCloseJob({
    required this._db,
    required this._cycles,
    required this._settings,
    required this._schedule,
    required this._setAside,
    required this._goalTxnIds,
    required this._primary,
    required this._nowMs,
    required this._zone,
    this.enabled = StreakGate.enabled,
    this.onMilestone,
  }) : _days = StreakDaysDao(_db),
       _fired = FiredAlertsDao(_db);

  final AppDatabase _db;
  final CycleRepository _cycles;
  final SettingsRepository _settings;
  final Future<PaydaySchedule> Function() _schedule;
  final Future<Map<Currency, Money>> Function(Cycle cycle) _setAside;

  /// Transactions whose goal entry still counts (FU-505): the goals
  /// repository's live rule.
  final Future<Set<String>> Function() _goalTxnIds;
  final Future<Currency> Function() _primary;
  final int Function() _nowMs;
  final LocalZone _zone;
  final StreakDaysDao _days;
  final FiredAlertsDao _fired;
  final bool enabled;

  /// Called once per milestone fired (7 / 14 / 30), after the fact is
  /// recorded. The notification text belongs to the notifications task.
  final FutureOr<void> Function(int milestone)? onMilestone;

  Future<StreakCloseResult> _tail = Future.value(const StreakCloseResult());

  /// Closes what is due and recomputes the last 7 days. Calls are serialised.
  /// Throws what the database throws (the caller decides; wiring records a
  /// code and moves on).
  Future<StreakCloseResult> run() {
    final next = _tail.then((_) => _run(), onError: (_) => _run());
    _tail = next.catchError((_) => const StreakCloseResult());
    return next;
  }

  Future<StreakCloseResult> _run() async {
    if (!enabled) return const StreakCloseResult();
    final now = _nowMs();
    final today = CivilDate.fromLocalMs(now, _zone.offsetAtInstant(now));
    final yesterday = today.plusDays(-1);
    final schedule = await _schedule();
    final budgets = await _cycles.cycleBudgets();
    final primary = await _primary();
    final loaded = <String, _CycleData>{};
    var written = 0;

    for (final entry in budgets.entries) {
      final currency = entry.key;
      final budget = entry.value;
      if (budget.minor == 0) continue;
      final floor = await _firstBudgetDay(currency);
      final existing = await _days.range(
        currency,
        from: yesterday.plusDays(-(streakMaxCloseDays - 1)).toIso(),
        to: yesterday.toIso(),
      );
      // Rows after yesterday (a clock that was ahead) are not "closed" yet.
      final lastClosed = existing.isEmpty
          ? null
          : CivilDate.tryParse(existing.last.day);
      final due =
          <CivilDate>{
                ...daysToClose(lastClosed: lastClosed, yesterday: yesterday),
                for (var i = 0; i < 7; i++) yesterday.plusDays(-i),
              }
              .where((d) => d <= yesterday && (floor == null || d >= floor))
              .toList()
            ..sort();
      final stored0 = {for (final r in existing) r.day: r};
      for (final day in due) {
        final cycle = schedule.cycleOn(day);
        final data = loaded[cycle.key] ??= await _load(cycle);
        // BR-STK-01: the limit is fixed at the start of the day. A day that
        // already has a row keeps its stored limit; only spend is recomputed.
        final stored = stored0[day.toIso()];
        final Money? limit;
        if (stored != null) {
          limit = Money.fromStorage(stored.limitMinor, currency.code);
        } else {
          final setAside = (await data.setAside(_setAside))[currency];
          limit = safeToSpend(
            budget: budget,
            spend: Money(currency, data.spendBefore(currency, day)),
            setAside: setAside ?? Money.zero(currency),
            cycle: cycle,
            today: day,
          );
        }
        if (limit == null) continue;
        final spend = Money(currency, data.spendOn(currency, day));
        await _days.upsert(
          day: day.toIso(),
          limit: limit,
          spend: spend,
          kept: dayKept(limit: limit, spend: spend),
          closedAt: now,
        );
        written++;
      }
    }
    return _finish(primary, yesterday, written);
  }

  /// The local date of the earliest cycle budget of [currency]: days before
  /// it do not count (BR-STK-01). Null when none carries a usable date.
  Future<CivilDate?> _firstBudgetDay(Currency currency) async {
    final rows = await _db
        .customSelect(
          "SELECT min(created_at) AS at FROM budgets WHERE period = 'cycle' "
          'AND currency = ?',
          variables: [Variable.withString(currency.code)],
          readsFrom: {_db.budgets},
        )
        .get();
    final at = rows.isEmpty ? null : rows.first.readNullable<int>('at');
    if (at == null) return null;
    return CivilDate.fromLocalMs(at, _zone.offsetAtInstant(at));
  }

  Future<_CycleData> _load(Cycle cycle) async {
    final (txns, offsets) = await _cycles.loadRows(cycle);
    final ids = {for (final t in txns) t.id};
    final excluded = <String>{};
    final recurring = await _db
        .customSelect(
          'SELECT txn_id AS id FROM recurring_occurrences '
          'WHERE txn_id IS NOT NULL',
          readsFrom: {_db.recurringOccurrences},
        )
        .get();
    for (final r in recurring) {
      final id = r.read<String>('id');
      if (ids.contains(id)) excluded.add(id);
    }
    excluded.addAll((await _goalTxnIds()).where(ids.contains));
    return _CycleData(cycle, txns, offsets, excluded);
  }

  Future<StreakCloseResult> _finish(
    Currency primary,
    CivilDate yesterday,
    int written,
  ) async {
    final rows = await _days.range(
      primary,
      from: '0001-01-01',
      to: yesterday.toIso(),
    );
    final days = [
      for (final r in rows)
        if (CivilDate.tryParse(r.day) case final d?) StreakDay(d, r.kept == 1),
    ];
    final run = currentRun(days, yesterday);
    final previous = await _settings.get(Settings.streakBest);
    final best = bestRun(previousBest: previous, days: days);
    if (best != previous) await _settings.set(Settings.streakBest, best);
    final fresh = <int>[];
    if (run > 0) {
      final runStart = yesterday.plusDays(-(run - 1)).toIso();
      for (final m in newStreakMilestones(run: run, fired: const {})) {
        final first = await _fired.markFired(
          kind: streakMilestoneKind,
          subjectId: 'run',
          periodKey: runStart,
          threshold: m,
          at: _nowMs(),
        );
        if (first) fresh.add(m);
      }
    }
    for (final m in fresh) {
      await onMilestone?.call(m);
    }
    return StreakCloseResult(
      daysWritten: written,
      run: run,
      best: best,
      milestones: fresh,
    );
  }
}

/// One cycle's rows, read once per run.
final class _CycleData {
  _CycleData(this._cycle, this._txns, this._offsets, this._excluded);

  final Cycle _cycle;
  final List<CycleTxn> _txns;
  final List<CycleOffset> _offsets;
  final Set<String> _excluded;
  Map<Currency, Money>? _setAside;
  final _all = <Currency, Map<int, int>>{};
  final _counted = <Currency, Map<int, int>>{};

  Future<Map<Currency, Money>> setAside(
    Future<Map<Currency, Money>> Function(Cycle) read,
  ) async => _setAside ??= await read(_cycle);

  Map<int, int> _byDay(Currency c, {required bool counted}) {
    final cache = counted ? _counted : _all;
    return cache[c] ??= netSpendByDay(
      _cycle,
      counted ? _txns.where((t) => !_excluded.contains(t.id)) : _txns,
      _offsets,
      c,
    );
  }

  /// Net spend of the cycle days before [day], everything counted (the
  /// figure Home showed that morning).
  int spendBefore(Currency c, CivilDate day) {
    final n = _cycle.dayNumber(day);
    var sum = 0;
    for (final e in _byDay(c, counted: false).entries) {
      if (e.key < n) sum += e.value;
    }
    return sum;
  }

  /// Net spend of [day] without recurring-matched and goal-assigned rows.
  int spendOn(Currency c, CivilDate day) =>
      _byDay(c, counted: true)[_cycle.dayNumber(day)] ?? 0;
}
