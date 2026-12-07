// T-423 (FR-NTF-04, plan-ahead.md §3.1): goal milestone and "a bit behind"
// notifications behind the Goals switch. Pure logic over [GoalAlertInput]s:
// the store, the sender and the text are injected, so nothing here touches
// the database or Flutter. The text carries no amount (a milestone names the
// percent and the goal; the hidden variant names nothing). Never throws,
// never logs.
//
// Storage reuses `fired_alerts` (kind `goal`): a milestone is
// (goal, `pct`, 25|50|75|100), the "goal seen" baseline is (goal, `base`),
// and the behind note is (goal, `behind-YYYY-MM`), once per goal per month.

import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../notifications/data/notification_service.dart';
import '../../notifications/domain/notification_types.dart';

const goalMilestones = [25, 50, 75, 100];

/// No "behind" note in the first days of a goal.
const goalBehindQuietDays = 7;

const goalPctPeriod = 'pct';
const goalBasePeriod = 'base';

String goalBehindPeriod(CivilDate today) =>
    'behind-${today.year.toString().padLeft(4, '0')}-'
    '${today.month.toString().padLeft(2, '0')}';

String goalAlertRoute(String id) => '/goals/$id';

/// What the runner needs to know about one goal.
final class GoalAlertInput {
  const GoalAlertInput({
    required this.id,
    required this.name,
    required this.percent,
    required this.active,
    required this.hasTargetDate,
    required this.behind,
    required this.createdDay,
    this.counted = true,
  });

  final String id;
  final String name;

  /// 0..100 of the target, from the repository's `savedState`.
  final int percent;

  /// Status is active (not reached, not archived).
  final bool active;
  final bool hasTargetDate;

  /// Standing is "behind" (the state the goal detail shows).
  final bool behind;

  /// Local day the goal was created.
  final CivilDate createdDay;

  /// False for a goal on a hidden account (it saves 0 and says so).
  final bool counted;
}

typedef GoalAlertText = ({
  String title,
  String body,
  String redactedTitle,
  String redactedBody,
});

/// Runs the checks for [goals]. [text] builds the milestone text,
/// [behindText] the behind text. Returns the number of notifications the
/// service accepted.
Future<int> runGoalAlerts({
  required List<GoalAlertInput> goals,
  required CivilDate today,
  required NotificationService notifications,
  required Future<bool> Function(String goalId, String period, int threshold)
  isFired,
  required Future<void> Function(String goalId, String period, int threshold)
  markSilently,
  required GoalAlertText Function(int percent, String goalName) text,
  required GoalAlertText Function(String goalName) behindText,
  bool Function()? shouldStop,
}) async {
  var sent = 0;
  for (final g in goals) {
    if (shouldStop?.call() ?? false) break;
    try {
      sent += await _one(
        g,
        today,
        notifications,
        isFired,
        markSilently,
        text,
        behindText,
      );
    } on Object {
      // One goal never stops the others; the next run tries again.
    }
  }
  return sent;
}

bool _accepted(AlertOutcome o) =>
    o == AlertOutcome.shown ||
    o == AlertOutcome.scheduled ||
    o == AlertOutcome.duplicate;

Future<int> _one(
  GoalAlertInput g,
  CivilDate today,
  NotificationService notifications,
  Future<bool> Function(String, String, int) isFired,
  Future<void> Function(String, String, int) markSilently,
  GoalAlertText Function(int, String) text,
  GoalAlertText Function(String) behindText,
) async {
  if (!g.counted) return 0;
  var sent = 0;
  final crossed = [
    for (final m in goalMilestones)
      if (g.percent >= m) m,
  ];

  // Milestones. First sight of a goal: what it already passed is not news.
  if (!await isFired(g.id, goalBasePeriod, 0)) {
    for (final m in crossed) {
      await markSilently(g.id, goalPctPeriod, m);
    }
    await markSilently(g.id, goalBasePeriod, 0);
  } else {
    final pending = <int>[];
    for (final m in crossed) {
      if (!await isFired(g.id, goalPctPeriod, m)) pending.add(m);
    }
    if (pending.isNotEmpty) {
      final top = pending.last;
      final t = text(top, g.name);
      final outcome = await notifications.notify(
        AlertRequest(
          type: NotificationType.goals,
          subjectId: g.id,
          periodKey: goalPctPeriod,
          threshold: top,
          title: t.title,
          body: t.body,
          redactedTitle: t.redactedTitle,
          redactedBody: t.redactedBody,
          payload: goalAlertRoute(g.id),
        ),
      );
      if (_accepted(outcome)) {
        if (outcome != AlertOutcome.duplicate) sent++;
        // Lower milestones passed in the same step are not sent later.
        for (final m in pending) {
          if (m != top) await markSilently(g.id, goalPctPeriod, m);
        }
      }
    }
  }

  // "A bit behind": once a month, never in the first days, only with a date.
  if (g.active &&
      g.behind &&
      g.hasTargetDate &&
      today.difference(g.createdDay) >= goalBehindQuietDays) {
    final t = behindText(g.name);
    final outcome = await notifications.notify(
      AlertRequest(
        type: NotificationType.goals,
        subjectId: g.id,
        periodKey: goalBehindPeriod(today),
        title: t.title,
        body: t.body,
        redactedTitle: t.redactedTitle,
        redactedBody: t.redactedBody,
        payload: goalAlertRoute(g.id),
      ),
    );
    if (outcome == AlertOutcome.shown || outcome == AlertOutcome.scheduled) {
      sent++;
    }
  }
  return sent;
}
