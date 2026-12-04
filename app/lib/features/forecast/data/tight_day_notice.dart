// T-397 (FR-FCST-03, FR-NTF-04, plan-ahead.md §4): the "tomorrow looks tight"
// notification. When the forecast's tightest day is below the warn threshold
// it is scheduled for 19:00 the evening before that day. The id is stable per
// (tightest day), so scheduling again replaces and an alarm that already
// fired is never scheduled again (its time is in the past): one warning per
// low day. Alarms for any other day of the horizon are cancelled, so a day
// that stops being tight, an empty forecast or the toggle turned off leave
// nothing behind. The text carries no amount, so the lock-screen variant is
// the same text. Never throws; nothing here logs.

import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../notifications/data/notification_service.dart';
import '../../notifications/domain/notification_types.dart';
import '../domain/forecast_view.dart';

/// Local hour of the notification, the evening before the tight day.
const tightDayNoticeHour = 19;

/// `AlertRequest.subjectId` of the tight-day notification.
const tightDayNoticeSubject = 'tight';

/// Where a tap goes (S-26).
const tightDayNoticeRoute = '/forecast';

/// Schedules (or cancels) the notice for [outcome]. Returns true when one was
/// scheduled.
Future<bool> scheduleTightDayNotice({
  required NotificationService notifications,
  required ForecastOutcome outcome,
  required CivilDate today,
  required String title,
  required String body,
}) async {
  try {
    CivilDate? tight;
    if (outcome case ForecastReady(:final view)) {
      final day = view.result.tightest.date;
      if (view.result.belowThreshold && day > today) tight = day;
    }
    // Every other day the horizon can hold: nothing may stay scheduled for it.
    for (var i = 1; i <= maxForecastDays; i++) {
      final day = today.plusDays(i);
      if (tight != null && day == tight) continue;
      await notifications.cancelAlerts(
        type: NotificationType.tightDay,
        subjectId: tightDayNoticeSubject,
        periodKey: day.toIso(),
        thresholds: const [0],
      );
    }
    if (tight == null) return false;
    final evening = tight.plusDays(-1);
    return await notifications.scheduleAt(
      AlertRequest(
        type: NotificationType.tightDay,
        subjectId: tightDayNoticeSubject,
        periodKey: tight.toIso(),
        title: title,
        body: body,
        redactedTitle: title,
        redactedBody: body,
        payload: tightDayNoticeRoute,
      ),
      DateTime(evening.year, evening.month, evening.day, tightDayNoticeHour),
    );
  } on Object {
    return false;
  }
}
