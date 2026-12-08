// T-110: Riverpod wiring of the Ask Zaghlol engine. Rebuilt with the chart
// repository (so a transaction change drops the memo). The screen is T-111.
// T-398: goals, fees and forecast sources, read lazily on the phone at
// answer time; goal names go to the on-phone grammar only.

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database_providers.dart';
import '../../../core/db/daos/goals_dao.dart' show GoalStatus;

import 'package:zaghlol_domain/zaghlol_domain.dart' show Currency;

import '../../../core/settings/settings_providers.dart'
    show primaryCurrencyProvider;
import '../../accounts/data/accounts_providers.dart';
import '../../budget/application/budget_providers.dart';
import '../../budget/presentation/budget_providers_ui.dart'
    show budgetProgressFor;
import '../../fees/data/fees_providers.dart';
import '../../fees/domain/fees_models.dart';
import '../../forecast/data/forecast_providers.dart';
import '../../forecast/domain/gate.dart';
import '../../goals/data/goals_providers.dart';
import '../../goals/presentation/goals_ui_providers.dart' show buildGoalViewFor;
import '../../insights/data/chart_providers.dart';
import '../application/ask_engine.dart';
import '../domain/ask_models.dart';
import 'ask_entities_source.dart';

/// The local switch of the forecast, as Ask reads it. Tests override it.
final askForecastEnabledProvider = Provider<bool>(
  (ref) => ForecastGate.enabled,
  name: 'askForecastEnabledProvider',
);

/// The goals Ask can answer about: active and reached, in the user's order.
/// Empty when goals are switched off.
@visibleForTesting
Future<List<AskGoalFigure>> askGoalFigures(Ref ref) async {
  if (!ref.read(goalsEnabledProvider)) return const [];
  final repo = await ref.read(goalsRepositoryProvider.future);
  final schedule = await ref.read(paydayScheduleProvider.future);
  final today = ref.read(todayProvider);
  final rows = await repo.list(
    statuses: {GoalStatus.active, GoalStatus.reached},
  );
  final out = <AskGoalFigure>[];
  for (final r in rows) {
    final v = await buildGoalViewFor(repo, r, schedule, today);
    out.add(
      AskGoalFigure(
        id: v.id,
        name: r.name,
        saved: v.saved,
        target: v.target,
        gold: v.isGold,
        currency: v.currency,
        counted: v.counted,
      ),
    );
  }
  return out;
}

final askEngineProvider = FutureProvider<AskEngine>((ref) async {
  final db = await ref.watch(appDatabaseProvider.future);
  final charts = await ref.watch(chartRepositoryProvider.future);
  final accounts = await ref.watch(accountsRepositoryProvider.future);
  final cycles = await ref.watch(cycleRepositoryProvider.future);
  final schedule = await ref.watch(paydayScheduleProvider.future);
  return AskEngine(
    charts: charts,
    accounts: () => accounts.listWithBalances(includeHidden: true),
    cycleBudgets: cycles.cycleBudgets,
    schedule: () async => schedule,
    entities: () => loadAskEntities(
      db,
      () => accounts.list(includeHidden: true),
      goals: () async => [
        for (final g in await askGoalFigures(ref)) (id: g.id, name: g.name),
      ],
    ),
    today: () => ref.read(todayProvider),
    goals: () => askGoalFigures(ref),
    goalsEnabled: () => ref.read(goalsEnabledProvider),
    forecastEnabled: () => ref.read(askForecastEnabledProvider),
    primaryCurrency: () => ref.read(primaryCurrencyProvider).value,
    fees: (p, asked) async {
      final repo = await ref.read(feesRepositoryProvider.future);
      final currencies = asked != null
          ? [asked]
          : await repo.currencies(p.from, p.to);
      final out = <AskFeesFigure>[];
      for (final c in currencies) {
        final s = summarizeFees(c, await repo.entries(c, p.from, p.to));
        if (!s.isEmpty) out.add(AskFeesFigure(total: s.total, count: s.count));
      }
      return out;
    },
    forecast: (c) => ref.read(forecastProvider(ForecastKey(c.code)).future),
    categoryBudgets: (categoryId, cycle) async {
      final progress = await budgetProgressFor(ref, cycle);
      return [
        for (final e in progress.entries)
          if (e.key.$1 == categoryId)
            AskBudgetFigure(
              budget: e.value.effectiveLimit,
              spent: e.value.spent,
              remaining: e.value.remaining,
            ),
      ];
    },
  );
}, name: 'askEngineProvider');

/// T-415: the pace of the current budget month in a currency (code). The
/// answer to «ليه ماشي أسرع» and the pace chip label (T-417) both read this,
/// so they can't disagree. Null when nothing was spent yet in that currency.
final askPaceProvider = FutureProvider.autoDispose
    .family<AskPaceFigure?, String>((ref, code) async {
      // FU-551: an unknown code is "no figure", not an error state.
      final currency = Currency.tryOf(code);
      if (currency == null) return null;
      final engine = await ref.watch(askEngineProvider.future);
      return engine.paceFor(currency);
    }, name: 'askPaceProvider');

/// The goal the "How much is left for {goal}?" chip names: the first active
/// or reached goal. Null when there is none or goals are switched off (no
/// chip then).
final askGoalChipProvider = FutureProvider<({String id, String name})?>((
  ref,
) async {
  ref.watch(goalsDataVersionProvider);
  final goals = await askGoalFigures(ref);
  return goals.isEmpty ? null : (id: goals.first.id, name: goals.first.name);
}, name: 'askGoalChipProvider');
