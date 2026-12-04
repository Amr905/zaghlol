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
    goalTxnIds: () async =>
        (await ref.read(goalsRepositoryProvider.future)).countedTxnIds(),
    primary: () => ref.read(primaryCurrencyProvider.future),
    nowMs: () => clock().toUtc().millisecondsSinceEpoch,
    zone: zone,
    enabled: ref.watch(streakEnabledProvider),
  );
}, name: 'streakCloseJobProvider');

/// Bumped after each finished run; the Home streak card re-reads on it.
final streakDataVersionProvider = NotifierProvider<StreakDataVersion, int>(
  StreakDataVersion.new,
  name: 'streakDataVersionProvider',
);

class StreakDataVersion extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

/// Runs the job; never throws. While a run is going, further calls only mark
/// "run once more" (one waiting run at most, FU-509 m-16): a burst of
/// `TransactionsChanged` events costs two runs, not one per event.
final streakRunProvider = Provider<Future<void> Function()>((ref) {
  var running = false;
  var again = false;
  Future<void> once() async {
    try {
      await (await ref.read(streakCloseJobProvider.future)).run();
    } on Object catch (error) {
      try {
        final logger = await ref.read(diagLoggerProvider.future);
        await logger.record(
          diagEventForError(DiagCodes.streakCloseFailed, error),
        );
      } on Object {
        // The next trigger tries again.
      }
    }
  }

  return () async {
    if (running) {
      again = true;
      return;
    }
    running = true;
    try {
      do {
        again = false;
        await once();
        if (ref.mounted) ref.read(streakDataVersionProvider.notifier).bump();
      } while (again);
    } finally {
      running = false;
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
