// T-392: Riverpod wiring of the streak close job. The app shell watches
// [streakWiringProvider] once; the resume handler calls the job again. A
// failure leaves a code (never the error text) and the next trigger tries
// again. Nothing here logs amounts.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database_providers.dart';
import '../../../core/logging/diag_code.dart';

import '../../../core/logging/diag_error_handlers.dart';
import '../../../core/logging/diag_logger.dart';
import '../../../core/settings/settings_providers.dart';
import '../../budget/application/budget_providers.dart';
import '../../goals/data/goals_providers.dart' show goalsRepositoryProvider;
import '../../transactions/data/transactions_providers.dart' show clockProvider;
import '../domain/gate.dart';
import 'streak_close_job.dart';

/// ADR-028: the local switch. Tests override it.
final streakEnabledProvider = Provider<bool>(
  (ref) => StreakGate.enabled,
  name: 'streakEnabledProvider',
);

final streakCloseJobProvider = FutureProvider<StreakCloseJob>((ref) async {
  final db = await ref.watch(appDatabaseProvider.future);
  final cycles = await ref.watch(cycleRepositoryProvider.future);
  final settings = await ref.watch(settingsRepositoryProvider.future);
  final zone = ref.read(localZoneProvider);
  final clock = ref.read(clockProvider);
  return StreakCloseJob(
    db: db,
    cycles: cycles,
    settings: settings,
    schedule: () => ref.read(paydayScheduleProvider.future),
    setAside: (cycle) async =>
        (await ref.read(goalsRepositoryProvider.future))
            .setAsideByCurrency(cycle),
    primary: () => ref.read(primaryCurrencyProvider.future),
    nowMs: () => clock().toUtc().millisecondsSinceEpoch,
    zone: zone,
    enabled: ref.watch(streakEnabledProvider),
  );
}, name: 'streakCloseJobProvider');

/// Runs the job; never throws.
final streakRunProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    try {
      await (await ref.read(streakCloseJobProvider.future)).run();
    } on Object catch (error) {
      try {
        final logger = await ref.read(diagLoggerProvider.future);
        await logger.record(diagEventForError(DiagCodes.resumeFailed, error));
      } on Object {
        // The next trigger tries again.
      }
    }
  };
}, name: 'streakRunProvider');

/// At start and on every `TransactionsChanged` (which re-checks the last 7
/// days).
final streakWiringProvider = FutureProvider<void>((ref) async {
  final run = ref.read(streakRunProvider);
  final sub = ref.read(transactionsChangedProvider).listen((_) => run());
  ref.onDispose(sub.cancel);
  unawaited(run());
}, name: 'streakWiringProvider');
