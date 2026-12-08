// T-394 (PLAN-AHEAD, D-106; FR-RCP-01/04/06, A-74, A-76, plan-ahead.md §3.6):
// builds the monthly recap. One [run] looks at the payday cycle that has just
// ended and writes one row per currency that has at least 14 days with data.
// It is idempotent (rows go in with ON CONFLICT DO NOTHING, so a recap the
// user already saw is never rebuilt) and cheap on every start (a settings
// marker says the cycle was handled, built or not). Figures are per currency,
// integer minor units, from the same rows Home uses, so hidden accounts and
// internal transfers are out (D-101). Nothing here logs; the payload carries
// figures and ids, never text.

import 'dart:async';

import 'package:drift/drift.dart' show Variable;
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/app_database.dart' hide Settings;
import '../../../core/db/daos/recaps_dao.dart';
import '../../../core/settings/settings_keys.dart';
import '../../../core/settings/settings_repository.dart';
import '../../budget/data/cycle_repository.dart';
import '../../ingestion/domain/ingest_ports.dart' show LocalZone;
import '../domain/gate.dart';
import '../domain/recap_figures.dart';

/// What one [RecapBuilder.run] did.
final class RecapBuildResult {
  const RecapBuildResult({this.cycleStart, this.built = const []});

  /// The cycle that was handled; null when nothing was (gate off, already
  /// handled).
  final String? cycleStart;

  /// Currencies a recap row was written for.
  final List<Currency> built;
}

class RecapBuilder {
  RecapBuilder({
    required this._db,
    required this._cycles,
    required this._settings,
    required this._schedule,
    required this._goalEntries,
    required this._nowMs,
    required this._zone,
    this.enabled = RecapGate.enabled,
  }) : _recaps = RecapsDao(_db);

  final AppDatabase _db;
  final CycleRepository _cycles;
  final SettingsRepository _settings;
  final Future<PaydaySchedule> Function() _schedule;

  /// Net goal deposits dated in the cycle, per currency.
  final Future<Map<Currency, Money>> Function(Cycle cycle) _goalEntries;
  final int Function() _nowMs;
  final LocalZone _zone;
  final RecapsDao _recaps;
  final bool enabled;

  Future<RecapBuildResult> _tail = Future.value(const RecapBuildResult());

  CivilDate _today() {
    final now = _nowMs();
    return CivilDate.fromLocalMs(now, _zone.offsetAtInstant(now));
  }

  /// The cycle the user is in now.
  Future<Cycle> runningCycle() async => (await _schedule()).cycleOn(_today());

  /// Builds the recap of the cycle just ended, once. Calls are serialised.
  /// Throws what the database throws (the wiring records a code and moves
  /// on; the next start tries again because the marker is written last).
  Future<RecapBuildResult> run() {
    final next = _tail.then((_) => _run(), onError: (_) => _run());
    _tail = next.catchError((_) => const RecapBuildResult());
    return next;
  }

  Future<RecapBuildResult> _run() async {
    if (!enabled) return const RecapBuildResult();
    final schedule = await _schedule();
    final ended = schedule.before(schedule.cycleOn(_today()));
    if (await _settings.get(Settings.recapBuiltThrough) == ended.key) {
      return const RecapBuildResult();
    }
    final previous = schedule.before(ended);
    final (txns, offsets) = await _cycles.loadRows(ended);
    final totals = aggregateCycle(ended, txns, offsets);
    final previousTotals = await _cycles.totals(previous);
    final budgets = await _cycles.cycleBudgets();
    final goals = await _goalEntries(ended);
    final merchantKeys = await _merchantKeys(ended, txns);
    final stored = await _recaps.all();
    final built = <Currency>[];

    final plans = <(Currency, RecapPayload)>[];
    for (final entry in totals.entries) {
      final currency = entry.key;
      final days = daysWithData(txns, currency);
      if (!recapQualifies(days)) continue;
      final t = entry.value;
      final budget = budgets[currency];
      final top = topMerchant(merchantKeys[currency] ?? const []);
      final change = biggestCategoryChange(
        t.byCategoryMinor,
        previousTotals[currency]?.byCategoryMinor ?? const {},
      );
      final best = _bestSaved(stored, currency, ended);
      plans.add((
        currency,
        RecapPayload(
          cycleEnd: ended.end,
          figures: RecapFigures(
            income: t.income,
            netSpend: t.spend,
            overBudget:
                budget != null &&
                budget.minor > 0 &&
                t.spend.minor > budget.minor,
            daysWithData: days,
            savedBps: savedBps(t.income, t.spend),
            previousBestSavedBps: best,
            topMerchantKey: top?.key,
            topMerchantVisits: top?.visits ?? 0,
            quietestWeekday: quietestWeekday(
              ended,
              netSpendByDay(ended, txns, offsets, currency),
            ),
            categoryChangeId: change?.id,
            categoryChangeBps: change?.bps,
            goalEntriesTotal: goals[currency],
          ),
        ),
      ));
    }

    final at = _nowMs();
    await _db.transaction(() async {
      for (final (currency, payload) in plans) {
        final wrote = await _recaps.insertOnce(
          periodStart: ended.key,
          currency: currency,
          payload: payload.toJson(),
          at: at,
        );
        if (wrote) built.add(currency);
        await _recaps.pruneKeepLast(currency);
      }
    });
    await _settings.set(Settings.recapBuiltThrough, ended.key);
    return RecapBuildResult(cycleStart: ended.key, built: built);
  }

  /// The best saved share among the recaps of [currency] before [ended].
  int? _bestSaved(List<RecapRow> stored, Currency currency, Cycle ended) {
    int? best;
    for (final r in stored) {
      if (r.currency != currency.code ||
          r.periodStart.compareTo(ended.key) >= 0) {
        continue;
      }
      final Map<String, Object?> json;
      try {
        json = recapPayloadOf(r);
      } on Object {
        continue;
      }
      final v = json['saved_bps'];
      if (v is int && (best == null || v > best)) best = v;
    }
    return best;
  }

  /// One merchant key per counted expense of [cycle], by currency: the
  /// catalog id when the row has one, else the normalised name; unnamed rows
  /// are left out.
  Future<Map<Currency, List<String>>> _merchantKeys(
    Cycle cycle,
    List<CycleTxn> txns,
  ) async {
    final wanted = {
      for (final t in txns)
        if (t.direction == CycleDirection.expense &&
            t.status == CycleStatus.posted &&
            !t.isInternal &&
            !t.isDeleted)
          t.id: t.amount.currency,
    };
    if (wanted.isEmpty) return const {};
    const dayMs = 86400000;
    final rows = await _db
        .customSelect(
          'SELECT id, catalog_merchant_id AS cid, merchant_norm AS norm '
          'FROM transactions WHERE deleted_at IS NULL '
          // T-431: savings transfers are not a place.
          "AND coalesce(category_id, '') <> 'sys:savings' "
          'AND occurred_at >= ? AND occurred_at < ?',
          variables: [
            Variable.withInt(cycle.start.epochDay * dayMs - 18 * 3600000),
            Variable.withInt((cycle.end.epochDay + 1) * dayMs + 18 * 3600000),
          ],
          readsFrom: {_db.transactions},
        )
        .get();
    final out = <Currency, List<String>>{};
    for (final r in rows) {
      final currency = wanted[r.read<String>('id')];
      if (currency == null) continue;
      final cid = r.readNullable<int>('cid');
      final norm = r.readNullable<String>('norm')?.trim();
      final String key;
      if (cid != null) {
        key = 'c:$cid';
      } else if (norm != null && norm.isNotEmpty) {
        key =
            'n:${norm.length > recapMerchantKeyMax - 2 ? norm.substring(0, recapMerchantKeyMax - 2) : norm}';
      } else {
        continue;
      }
      (out[currency] ??= []).add(key);
    }
    return out;
  }

  /// Whether the running cycle already has a currency with enough days: the
  /// only case in which the "recap ready" notification is worth scheduling.
  Future<bool> runningQualifies() async {
    if (!enabled) return false;
    final running = await runningCycle();
    final (txns, _) = await _cycles.loadRows(running);
    final currencies = {for (final t in txns) t.amount.currency};
    return currencies.any((c) => recapQualifies(daysWithData(txns, c)));
  }
}
