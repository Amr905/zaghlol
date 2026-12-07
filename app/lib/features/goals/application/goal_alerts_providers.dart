// T-423: wiring of the goal alerts (goal_alerts.dart) for the housekeeping
// job list: reads the goals fresh, builds the inputs with the same view the
// goal screens use (so "behind" and the percent match), and runs the checks.
// Never throws.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database_providers.dart';
import '../../../core/db/daos/fired_alerts_dao.dart';
import '../../../core/db/daos/goals_dao.dart' show GoalStatus;
import '../../../core/l10n/locale_providers.dart' show digitsModeProvider;
import '../../budget/application/budget_providers.dart';
import '../../budget/data/payday_schedule_store.dart' show localToday;
import '../../notifications/application/notification_providers.dart';
import '../../notifications/domain/notification_types.dart';
import '../../transactions/data/transactions_providers.dart' show clockProvider;
import '../data/goals_providers.dart';
import '../presentation/goal_view.dart';
import '../presentation/goals_ui_providers.dart' show buildGoalViewFor;
import 'goal_alerts.dart';

/// Runs the goal alerts once; [shouldStop] ends it between goals.
final goalAlertsRunProvider =
    Provider<Future<void> Function({bool Function()? shouldStop})>((ref) {
      return ({bool Function()? shouldStop}) async {
        if (!ref.read(goalsEnabledProvider)) return;
        final repo = await ref.read(goalsRepositoryProvider.future);
        final schedule = await ref.read(paydayScheduleProvider.future);
        final db = await ref.read(appDatabaseProvider.future);
        final dao = FiredAlertsDao(db);
        final zone = ref.read(localZoneProvider);
        final nowMs = ref.read(clockProvider)().toUtc().millisecondsSinceEpoch;
        final today = localToday(nowMs, zone);
        final rows = await repo.list(
          statuses: {GoalStatus.active, GoalStatus.reached},
        );
        final inputs = <GoalAlertInput>[];
        for (final r in rows) {
          final v = await buildGoalViewFor(repo, r, schedule, today);
          inputs.add(
            GoalAlertInput(
              id: r.id,
              name: r.name,
              percent: v.percent,
              active: r.status == GoalStatus.active,
              hasTargetDate: v.targetDate != null,
              behind: v.standing == GoalStanding.behind,
              createdDay: localToday(r.createdAt, zone),
              counted: v.counted,
            ),
          );
        }
        final l = notificationL10n(ref);
        final digits = ref.read(digitsModeProvider(l.localeName));
        final kind = NotificationType.goals.kind;
        await runGoalAlerts(
          goals: inputs,
          today: today,
          notifications: await ref.read(notificationServiceProvider.future),
          shouldStop: shouldStop,
          isFired: (id, period, threshold) => dao.hasFired(
            kind: kind,
            subjectId: id,
            periodKey: period,
            threshold: threshold,
          ),
          markSilently: (id, period, threshold) async {
            await dao.markFired(
              kind: kind,
              subjectId: id,
              periodKey: period,
              threshold: threshold,
              at: nowMs,
            );
          },
          text: (percent, name) => (
            title: l.notificationsSettingsGoals,
            body: l.notificationsAlertGoalMilestone(
              digits.render('$percent%'),
              name,
            ),
            redactedTitle: l.notificationsSettingsGoals,
            redactedBody: l.notificationsAlertGoalMilestoneHidden,
          ),
          behindText: (name) => (
            title: l.notificationsSettingsGoals,
            body: l.notificationsAlertGoalBehind(name),
            redactedTitle: l.notificationsSettingsGoals,
            redactedBody: l.notificationsAlertGoalBehindHidden,
          ),
        );
      };
    }, name: 'goalAlertsRunProvider');
