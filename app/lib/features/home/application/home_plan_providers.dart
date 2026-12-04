// T-393 (PLAN-AHEAD, D-105, D-102): what Home reads for the next-due strip,
// the streak card and the hero's "after bills and goals" line. Each one is
// its own provider, read after the first frame: none of them is awaited by
// `homeModelProvider`, so Home's first frame is no slower. Money stays
// integer minor units of the primary currency; nothing is sent anywhere.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/app_database_providers.dart';
import '../../../core/db/daos/streak_days_dao.dart';
import '../../../core/settings/settings_keys.dart';
import '../../../core/settings/settings_providers.dart';
import '../../budget/application/budget_providers.dart';
import '../../forecast/data/forecast_providers.dart';
import '../../forecast/domain/forecast_view.dart';
import '../../goals/data/goals_providers.dart';
import '../../insights/domain/overview_models.dart';
import '../../insights/presentation/v2/overview_providers.dart'
    show upcomingDuesProvider;
import '../../streak/data/streak_providers.dart';

/// The strip shows dues from today up to this many days ahead (FR-HOME-08).
const int homeNextDueHorizonDays = 7;

/// Whether goals set money aside in the primary currency this month
/// (FR-GOAL-05): the hero's support line then says "after bills and goals".
final homeAfterGoalsProvider = FutureProvider<bool>((ref) async {
  final primary = await ref.watch(primaryCurrencyProvider.future);
  final schedule = await ref.watch(paydayScheduleProvider.future);
  final cycle = schedule.cycleOn(ref.watch(todayProvider));
  final byCurrency = await readSetAside(ref, cycle);
  return byCurrency[primary]?.isPositive ?? false;
}, name: 'homeAfterGoalsProvider');

/// The soonest due within [homeNextDueHorizonDays] days in the primary
/// currency, or null: none, or the forecast is switched off. The same dues as
/// the Insights "Coming up" card.
final homeNextDueProvider = FutureProvider<UpcomingDue?>((ref) async {
  final primary = await ref.watch(primaryCurrencyProvider.future);
  final today = ref.watch(todayProvider);
  final dues = await ref.watch(upcomingDuesProvider(primary.code).future);
  final next = nextDues(dues, today, limit: 1);
  if (next.isEmpty ||
      next.first.date.difference(today) > homeNextDueHorizonDays) {
    return null;
  }
  final outcome = await ref.watch(
    forecastProvider(ForecastKey(primary.code)).future,
  );
  return switch (outcome) {
    ForecastEmpty(reason: ForecastEmptyReason.disabled) => null,
    ForecastEmpty() => next.first,
    ForecastReady() => next.first,
  };
}, name: 'homeNextDueProvider');

/// What the streak card draws.
final class HomeStreak {
  const HomeStreak({
    required this.run,
    required this.best,
    required this.dots,
    required this.weekStart,
  });

  /// Consecutive kept days ending yesterday (0: a new run starts today).
  final int run;
  final int best;

  /// The 7 dots of the current week, oldest first.
  final List<StreakDot> dots;

  /// The date of the first dot.
  final CivilDate weekStart;
}

/// ISO weekday the card's week starts on: Saturday (Egypt).
const int streakWeekStartIso = 6;

/// The streak card's data, or null when the streak is switched off (the local
/// gate or Preferences). Re-read after every streak run.
final homeStreakProvider = FutureProvider<HomeStreak?>((ref) async {
  if (!ref.watch(streakEnabledProvider)) return null;
  if (!await ref.watch(settingProvider(Settings.streakShow).future)) {
    return null;
  }
  ref.watch(streakDataVersionProvider);
  final primary = await ref.watch(primaryCurrencyProvider.future);
  final today = ref.watch(todayProvider);
  final yesterday = today.plusDays(-1);
  final db = await ref.watch(appDatabaseProvider.future);
  final rows = await StreakDaysDao(db)
      .range(primary, from: '0001-01-01', to: today.toIso());
  final days = [
    for (final r in rows)
      if (CivilDate.tryParse(r.day) case final d?) StreakDay(d, r.kept == 1),
  ];
  final settings = await ref.watch(settingsRepositoryProvider.future);
  final stored = await settings.get(Settings.streakBest);
  final run = currentRun(days, yesterday);
  final best = bestRun(previousBest: stored, days: days);
  final back = (civilIsoWeekday(today) - streakWeekStartIso + 7) % 7;
  return HomeStreak(
    run: run,
    best: best,
    dots: weekStrip(days, today, weekStartIso: streakWeekStartIso),
    weekStart: today.plusDays(-back),
  );
}, name: 'homeStreakProvider');
