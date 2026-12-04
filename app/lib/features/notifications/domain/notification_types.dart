// T-094 (FR-NTF-01): the alert types. Each maps to its per-type toggle.

import '../../../core/settings/setting_key.dart';
import '../../../core/settings/settings_keys.dart';

enum NotificationType {
  budgetThreshold,
  spendingSpike,
  upcomingDue,
  duplicateCharge,
  subscriptionRenewal,
  backupFailure,
  weeklySummary,
  monthlyRecap,
  goals,
  tightDay;

  /// The setting that switches this type off.
  SettingKey<bool> get toggle => switch (this) {
    budgetThreshold => Settings.notifBudgetThreshold,
    spendingSpike => Settings.notifSpendingSpike,
    upcomingDue => Settings.notifUpcomingDue,
    duplicateCharge => Settings.notifDuplicateCharge,
    subscriptionRenewal => Settings.notifSubscriptionRenewal,
    backupFailure => Settings.notifBackupFailure,
    weeklySummary => Settings.notifWeeklySummary,
    monthlyRecap => Settings.notifMonthlyRecap,
    goals => Settings.notifGoals,
    tightDay => Settings.notifTightDay,
  };

  /// The `fired_alerts.kind` slug.
  String get kind => switch (this) {
    budgetThreshold => 'budget',
    spendingSpike => 'spike',
    upcomingDue => 'due',
    duplicateCharge => 'duplicate',
    subscriptionRenewal => 'renewal',
    backupFailure => 'backup_failure',
    weeklySummary => 'weekly',
    monthlyRecap => 'recap_ready',
    goals => 'goal',
    tightDay => 'tight_day',
  };
}

/// One alert. [title]/[body] are the full text (may carry amounts);
/// [redactedTitle]/[redactedBody] are shown instead when the user hides
/// amounts on the lock screen and must carry none. Callers build all four
/// from l10n; never from a raw SMS body. Q-33: a budget alert keeps its
/// category name in the redacted variant, only amounts go.
final class AlertRequest {
  const AlertRequest({
    required this.type,
    required this.subjectId,
    required this.periodKey,
    this.threshold = 0,
    required this.title,
    required this.body,
    required this.redactedTitle,
    required this.redactedBody,
    this.payload,
    this.actionTitle,
    this.actionRoute,
  });

  final NotificationType type;

  /// With [periodKey] and [threshold]: the `fired_alerts` dedupe key.
  final String subjectId;
  final String periodKey;
  final int threshold;
  final String title;
  final String body;
  final String redactedTitle;
  final String redactedBody;

  /// A route, never financial text.
  final String? payload;

  /// Optional action button: a localized label (no amount) and a route id.
  final String? actionTitle;
  final String? actionRoute;
}

/// What the platform is asked to show or schedule. Already redacted.
final class PlatformNotification {
  const PlatformNotification({
    required this.id,
    required this.title,
    required this.body,
    this.payload,
    this.at,
    this.type,
    this.actionTitle,
    this.actionRoute,
  });

  /// Stable per dedupe key.
  final int id;
  final String title;
  final String body;
  final String? payload;

  /// Null: show now. Otherwise the UTC instant to show at.
  final DateTime? at;

  /// Picks the Android channel; null falls back to the budget channel.
  final NotificationType? type;

  /// See [AlertRequest.actionTitle].
  final String? actionTitle;
  final String? actionRoute;
}

/// The platform port (NOTIF-GW: the Pigeon host adapter; tests use a fake).
abstract interface class NotificationGateway {
  Future<void> show(PlatformNotification n);
  Future<void> schedule(PlatformNotification n);

  /// FU-267: drops what is scheduled for later; what is shown stays. The
  /// caller schedules again with text for the current "hide amounts" setting.
  Future<void> cancelScheduled();

  /// T-228: drops one notification by id, shown or scheduled.
  Future<void> cancel(int id);
}

/// A gateway that shows nothing: the default in tests and in the headless
/// ingestion engine. T-237: the service must not claim a dedupe key through
/// it, or the alert is recorded as sent and never shown (the foreground app
/// then skips it as a duplicate).
final class SilentNotificationGateway implements NotificationGateway {
  const SilentNotificationGateway();

  @override
  Future<void> show(PlatformNotification n) async {}

  @override
  Future<void> schedule(PlatformNotification n) async {}

  @override
  Future<void> cancelScheduled() async {}

  @override
  Future<void> cancel(int id) async {}
}

/// The notification permission (POST_NOTIFICATIONS on Android 13+, the iOS
/// authorization). Asked after onboarding and when the user first turns an
/// alert type on; never from a background path.
abstract interface class NotificationPermissionPort {
  /// True when alerts can be shown.
  Future<bool> isAllowed();

  /// Shows the system prompt when the answer is still open. True when alerts
  /// can be shown afterwards. Never throws.
  Future<bool> request();
}

/// Where taps on notifications come from: the route id of the notification
/// that launched the app (once), and the taps while the app runs.
abstract interface class NotificationTapSource {
  Future<String?> takeLaunchRoute();

  Stream<String> get taps;
}
