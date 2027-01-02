// NOTIF-GW: what a tapped notification opens. The payload of a notification is
// a route id (see the `payload:` of each alert), never data. Anything outside
// this allow-list opens nothing, so a spoofed intent can only land on a screen
// the app already has.

sealed class NotificationTarget {
  const NotificationTarget();
}

/// The Insights tab (budget alerts).
final class InsightsTarget extends NotificationTarget {
  const InsightsTarget();
}

/// The Home tab (the salary nudge).
final class HomeTarget extends NotificationTarget {
  const HomeTarget();
}

/// One transaction (duplicate-charge alerts).
final class TransactionTarget extends NotificationTarget {
  const TransactionTarget(this.id);
  final String id;
}

/// The backup screen (backup failure and reminder).
final class BackupTarget extends NotificationTarget {
  const BackupTarget();
}

/// The "Mark as paid" action of an overdue reminder. [dueDate] (yyyy-mm-dd) is
/// the occurrence the reminder was about: a stale action never pays a later
/// one.
final class MarkPaidTarget extends NotificationTarget {
  const MarkPaidTarget(this.id, this.dueDate);
  final String id;
  final String dueDate;
}

/// One savings goal (S-48): goal milestone and "falling behind" alerts.
final class GoalTarget extends NotificationTarget {
  const GoalTarget(this.id);
  final String id;
}

/// "Days ahead" (S-26): the tight-day alert.
final class ForecastTarget extends NotificationTarget {
  const ForecastTarget();
}

/// The monthly recap (S-28); [period] is a cycle key, null for the latest.
final class RecapTarget extends NotificationTarget {
  const RecapTarget([this.period]);
  final String? period;
}

/// The weekly summary that went out on [day] (yyyy-mm-dd), null for the
/// newest.
final class WeeklyTarget extends NotificationTarget {
  const WeeklyTarget([this.day]);
  final String? day;
}

final _id = RegExp(r'^[A-Za-z0-9_-]{1,64}$');
final _date = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// Null: unknown or malformed; nothing opens.
NotificationTarget? notificationTargetFor(String? route) {
  if (route == null || route.length > 96) return null;
  switch (route) {
    case '/home':
      return const HomeTarget();
    case '/budget':
    case '/insights':
      return const InsightsTarget();
    case '/settings/backup':
      return const BackupTarget();
    case '/forecast':
      return const ForecastTarget();
    case '/recap':
      return const RecapTarget();
    case '/weekly':
      return const WeeklyTarget();
  }
  const goal = '/goals/';
  if (route.startsWith(goal)) {
    final id = route.substring(goal.length);
    if (_id.hasMatch(id)) return GoalTarget(id);
  }
  const weekly = '/weekly/';
  if (route.startsWith(weekly)) {
    final d = route.substring(weekly.length);
    if (_date.hasMatch(d)) return WeeklyTarget(d);
  }
  const recap = '/recap/';
  if (route.startsWith(recap)) {
    final p = route.substring(recap.length);
    if (_id.hasMatch(p)) return RecapTarget(p);
  }
  const prefix = '/transactions/';
  if (route.startsWith(prefix)) {
    final id = route.substring(prefix.length);
    if (_id.hasMatch(id)) return TransactionTarget(id);
  }
  const rec = '/recurring/';
  if (route.startsWith(rec)) {
    final parts = route.substring(rec.length).split('/');
    if (parts.isNotEmpty && _id.hasMatch(parts[0])) {
      // Bills live in the Insights tab.
      if (parts.length == 1) return const InsightsTarget();
      if (parts.length == 3 && parts[1] == 'paid' && _date.hasMatch(parts[2])) {
        return MarkPaidTarget(parts[0], parts[2]);
      }
    }
  }
  return null;
}
