// T-394 (FR-RCP-04, plan-ahead.md §3.6): the "recap ready" notification. It is
// scheduled for the first morning of the next cycle, and only when the running
// cycle already qualifies, so it cannot fire for a recap that will not exist.
// When the running cycle does not qualify (yet, or any more) an earlier alarm
// for it is cancelled. The text names the month (D-82) and carries no amount,
// so the lock-screen variant is the same text. Same id for the same cycle:
// scheduling again replaces. Never throws.

import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../notifications/data/notification_service.dart';
import '../../notifications/domain/notification_types.dart';

/// Local hour of the notification.
const recapNoticeHour = 9;

/// `AlertRequest.subjectId` of the recap notification.
const recapNoticeSubject = 'recap';

/// Where a tap goes (the recap list lives in Insights).
const recapNoticeRoute = '/insights';

/// Schedules (or cancels) the notice for [running], the cycle in progress.
/// Returns true when one was scheduled.
Future<bool> scheduleRecapNotice({
  required NotificationService notifications,
  required Cycle running,
  required bool qualifies,
  required String title,
  required String body,
}) async {
  try {
    if (!qualifies) {
      await notifications.cancelAlerts(
        type: NotificationType.monthlyRecap,
        subjectId: recapNoticeSubject,
        periodKey: running.key,
        thresholds: const [0],
      );
      return false;
    }
    final day = running.end.plusDays(1);
    return await notifications.scheduleAt(
      AlertRequest(
        type: NotificationType.monthlyRecap,
        subjectId: recapNoticeSubject,
        periodKey: running.key,
        title: title,
        body: body,
        redactedTitle: title,
        redactedBody: body,
        payload: recapNoticeRoute,
      ),
      DateTime(day.year, day.month, day.day, recapNoticeHour),
    );
  } on Object {
    return false;
  }
}
