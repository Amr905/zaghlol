// T-394: Riverpod wiring of the recap builder and its notification. The
// resume jobs call [recapResumeProvider] at start and on resume, after the
// first frame (it is part of the alert jobs, not of the UI isolate's first
// build). A failure leaves a code (never the error text) and the next start
// tries again. Nothing here logs amounts.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database_providers.dart';
import '../../../core/l10n/date_format.dart';
import '../../../core/logging/diag_code.dart';
import '../../../core/logging/diag_error_handlers.dart';
import '../../../core/logging/diag_logger.dart';
import '../../../core/settings/settings_providers.dart';
import '../../budget/application/budget_providers.dart';
import '../../goals/data/goals_providers.dart' show goalsRepositoryProvider;
import '../../notifications/application/notification_providers.dart';
import '../../transactions/data/transactions_providers.dart' show clockProvider;
import '../domain/gate.dart';
import 'recap_builder.dart';
import 'recap_notice.dart';

/// ADR-028: the local switch. Tests override it.
final recapEnabledProvider = Provider<bool>(
  (ref) => RecapGate.enabled,
  name: 'recapEnabledProvider',
);

final recapBuilderProvider = FutureProvider<RecapBuilder>((ref) async {
  final db = await ref.watch(appDatabaseProvider.future);
  final cycles = await ref.watch(cycleRepositoryProvider.future);
  final settings = await ref.watch(settingsRepositoryProvider.future);
  final clock = ref.read(clockProvider);
  return RecapBuilder(
    db: db,
    cycles: cycles,
    settings: settings,
    schedule: () => ref.read(paydayScheduleProvider.future),
    goalEntries: (cycle) async =>
        (await ref.read(goalsRepositoryProvider.future))
            .entriesNetInCycle(cycle),
    nowMs: () => clock().toUtc().millisecondsSinceEpoch,
    zone: ref.read(localZoneProvider),
    enabled: ref.watch(recapEnabledProvider),
  );
}, name: 'recapBuilderProvider');

/// Builds the recap of the cycle just ended (once) and schedules the next
/// "recap ready" notification. Never throws.
final recapResumeProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    try {
      final builder = await ref.read(recapBuilderProvider.future);
      await builder.run();
      if (!builder.enabled) return;
      final running = await builder.runningCycle();
      final l = notificationL10n(ref);
      final month = ZDateFormat.cycleMonthName(running.start, l.localeName);
      await scheduleRecapNotice(
        notifications: await ref.read(notificationServiceProvider.future),
        running: running,
        qualifies: await builder.runningQualifies(),
        title: l.insightsRecapTitle(month),
        body: l.notificationsAlertRecapReady(month),
      );
    } on Object catch (error) {
      try {
        final logger = await ref.read(diagLoggerProvider.future);
        await logger.record(diagEventForError(DiagCodes.resumeFailed, error));
      } on Object {
        // The next start tries again.
      }
    }
  };
}, name: 'recapResumeProvider');
