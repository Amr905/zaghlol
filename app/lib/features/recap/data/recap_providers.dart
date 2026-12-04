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
import '../../../core/settings/settings_keys.dart';
import '../../../core/settings/settings_providers.dart';
import '../../budget/application/budget_providers.dart';
import '../../goals/data/goals_providers.dart' show goalsRepositoryProvider;
import '../../notifications/application/notification_providers.dart';
import '../../transactions/data/transactions_providers.dart' show clockProvider;
import '../domain/gate.dart';
import 'recap_builder.dart';
import '../application/recap_view_providers.dart' show recapPeriodsProvider;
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

/// Brings the "recap ready" alarm in line with the running cycle: schedules it
/// while the cycle qualifies, cancels it when it does not (a delete took the
/// days away, FU-517) and cancels the one of the old cycle after a payday
/// change. Never throws.
final recapNoticeSyncProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    try {
      final builder = await ref.read(recapBuilderProvider.future);
      if (!builder.enabled) return;
      final running = await builder.runningCycle();
      final l = notificationL10n(ref);
      final month = ZDateFormat.cycleMonthName(running.start, l.localeName);
      final notifications = await ref.read(notificationServiceProvider.future);
      final settings = await ref.read(settingsRepositoryProvider.future);
      // FU-517: a payday change gives the running cycle a new key; the alarm
      // scheduled under the old one would still fire, so it goes first.
      final old = await settings.get(Settings.recapNoticePeriod);
      if (old.isNotEmpty && old != running.key) {
        await cancelRecapNotice(notifications: notifications, periodKey: old);
      }
      final qualifies = await builder.runningQualifies();
      await scheduleRecapNotice(
        notifications: notifications,
        running: running,
        qualifies: qualifies,
        title: l.insightsRecapTitle(month),
        body: l.notificationsAlertRecapReady(month),
      );
      final now = qualifies ? running.key : '';
      if (old != now) await settings.set(Settings.recapNoticePeriod, now);
    } on Object catch (error) {
      try {
        final logger = await ref.read(diagLoggerProvider.future);
        await logger.record(diagEventForError(DiagCodes.resumeFailed, error));
      } on Object {
        // The next start tries again.
      }
    }
  };
}, name: 'recapNoticeSyncProvider');

/// Builds the recap of the cycle just ended (once) and schedules the next
/// "recap ready" notification. Never throws.
final recapResumeProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    try {
      final builder = await ref.read(recapBuilderProvider.future);
      await builder.run();
      // The list may have been read (empty) before the recap was stored.
      if (ref.mounted) ref.invalidate(recapPeriodsProvider);
    } on Object catch (error) {
      try {
        final logger = await ref.read(diagLoggerProvider.future);
        await logger.record(diagEventForError(DiagCodes.resumeFailed, error));
      } on Object {
        // The next start tries again.
      }
    }
    await ref.read(recapNoticeSyncProvider)();
  };
}, name: 'recapResumeProvider');

/// FU-517: after every `TransactionsChanged` (a delete can take the running
/// cycle below the qualifying days) the alarm is checked again. A burst costs
/// at most two runs.
final recapNoticeWiringProvider = Provider<void>((ref) {
  var running = false;
  var again = false;
  Future<void> run() async {
    if (running) {
      again = true;
      return;
    }
    running = true;
    try {
      do {
        again = false;
        if (!ref.mounted) return;
        await ref.read(recapNoticeSyncProvider)();
      } while (again);
    } finally {
      running = false;
    }
  }

  final sub = ref.read(transactionsChangedProvider).listen((_) => run());
  ref.onDispose(sub.cancel);
}, name: 'recapNoticeWiringProvider');
