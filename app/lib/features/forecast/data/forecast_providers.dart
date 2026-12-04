// T-388: Riverpod wiring of the forecast read model. Reads happen on the DB
// isolate; nothing is sent anywhere.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/app_database_providers.dart';
import '../../../core/settings/settings_keys.dart';
import '../../../core/settings/settings_providers.dart';
import '../../budget/application/budget_providers.dart';
import '../../goals/data/goals_providers.dart';
import '../../insights/data/chart_providers.dart';
import '../../salary/application/salary_providers.dart';
import '../../transactions/data/transactions_providers.dart' show clockProvider;
import '../../wealth/data/net_worth_providers.dart';
import '../domain/forecast_view.dart';
import '../../notifications/application/notification_providers.dart';
import '../domain/gate.dart';
import 'tight_day_notice.dart';
import 'forecast_repository.dart';

/// Which forecast: a currency and the card filter (empty = all accounts).
final class ForecastKey {
  ForecastKey(this.currencyCode, {Set<String> accountIds = const {}})
    : accountIds = Set.unmodifiable(accountIds);

  final String currencyCode;
  final Set<String> accountIds;

  String get _id => '$currencyCode|${(accountIds.toList()..sort()).join(',')}';

  @override
  bool operator ==(Object other) => other is ForecastKey && other._id == _id;

  @override
  int get hashCode => _id.hashCode;
}

/// The goals' set-aside of the current period in [code] (D-98).
// The same value Home, the budget screen, the widget and Ask read
// (`readSetAside`, T-386); the forecast subtracts it on day 0 (plan-ahead
// §3.3).
final forecastSetAsideProvider = FutureProvider.family<Money, String>((
  ref,
  code,
) async {
  final currency = Currency.of(code);
  final schedule = await ref.watch(paydayScheduleProvider.future);
  final cycle = schedule.cycleOn(ref.watch(todayProvider));
  final byCurrency = await readSetAside(ref, cycle);
  return byCurrency[currency] ?? Money.zero(currency);
}, name: 'forecastSetAsideProvider');

/// `forecast.warn_below.<code>` of [code], in minor units.
final forecastWarnBelowProvider = StreamProvider.family<int, String>((
  ref,
  code,
) async* {
  final repo = await ref.watch(settingsRepositoryProvider.future);
  yield* repo.watch(Settings.forecastWarnBelow(Currency.of(code)));
}, name: 'forecastWarnBelowProvider');

final forecastRepositoryProvider = FutureProvider<ForecastRepository>((
  ref,
) async {
  final db = await ref.watch(appDatabaseProvider.future);
  final charts = await ref.watch(chartRepositoryProvider.future);
  final cycles = await ref.watch(cycleRepositoryProvider.future);
  final salary = await ref.watch(salaryServiceProvider.future);
  final worth = await ref.watch(netWorthRepositoryProvider.future);
  final clock = ref.watch(clockProvider);
  return ForecastRepository(
    db: db,
    charts: charts,
    cycles: cycles,
    salaryPlan: salary.plan,
    expectedSalary: salary.expected,
    payouts: (from, to) => worth.upcomingPayouts(from: from, to: to),
    nowUtcMs: () => clock().toUtc().millisecondsSinceEpoch,
  );
}, name: 'forecastRepositoryProvider');

/// The forecast of one currency, or the typed reason there is none (switched
/// off, no starting point, nothing coming).
/// ADR local switch for the forecast; tests override it (m-13).
final forecastEnabledProvider = Provider<bool>(
  (ref) => ForecastGate.enabled,
  name: 'forecastEnabledProvider',
);

final forecastProvider = FutureProvider.family<ForecastOutcome, ForecastKey>((
  ref,
  key,
) async {
  if (!ForecastGate.enabled) {
    return const ForecastEmpty(ForecastEmptyReason.disabled);
  }
  final repo = await ref.watch(forecastRepositoryProvider.future);
  final schedule = await ref.watch(paydayScheduleProvider.future);
  final today = ref.watch(todayProvider);
  final code = key.currencyCode;
  final setAside = await ref.watch(forecastSetAsideProvider(code).future);
  final warn = await ref.watch(forecastWarnBelowProvider(code).future);
  return repo.load(
    currency: Currency.of(code),
    today: today,
    schedule: schedule,
    setAside: setAside,
    warnBelow: Money.fromStorage(warn, code),
    accountIds: key.accountIds,
  );
}, name: 'forecastProvider');

/// T-397: reads the primary currency's forecast fresh and schedules (or
/// cancels) the tight-day notification. Called by the resume jobs. Never
/// throws.
final tightDayResumeProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    try {
      if (!ForecastGate.enabled) return;
      // A stuck read must not hold back the other resume jobs.
      final primary = await ref.read(primaryCurrencyProvider.future);
      final outcome = await ref
          .refresh(forecastProvider(ForecastKey(primary.code)).future)
          .timeout(const Duration(seconds: 20));
      final l = notificationL10n(ref);
      await scheduleTightDayNotice(
        notifications: await ref.read(notificationServiceProvider.future),
        outcome: outcome,
        today: ref.read(todayProvider),
        title: l.notificationsSettingsTightDays,
        body: l.notificationsAlertTightDay,
      );
    } on Object {
      // The next start tries again.
    }
  };
}, name: 'tightDayResumeProvider');
