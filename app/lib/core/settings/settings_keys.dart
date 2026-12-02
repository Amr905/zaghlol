// T-020: every setting with its default (FR-ONB-07, FR-BAK-06; A-10, A-11,
// A-26, A-27, A-29, A-43, A-54). Names are the `settings.key` values, so they
// are part of the backup format: never rename one.

import 'dart:convert';

import 'package:zaghlol_domain/zaghlol_domain.dart';

import 'setting_key.dart';

/// PO 2026-11-14: Arabic until the user picks a language (`system` stays an
/// explicit option).
enum LanguagePref { system, ar, en }

/// A-29: `auto` shows Arabic-Indic digits in Arabic and Western in English.
enum DigitsPref { auto, arabicIndic, western }

enum ThemePref { system, light, dark }

/// T-152 (FR-BAK-02): how often Gold backs up by itself.
enum BackupScheduleMode { off, daily, weekly, monthly }

/// T-152: where backups go. `none` until the user picks one.
enum BackupDestinationPref { none, drive, icloud }

/// T-311: an account id as stored: a v4 UUID, or `inst:<institution>` for an
/// institution-only account (the review setting's codec).
final RegExp _accountIdPattern = RegExp(
  r'^([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}'
  r'|inst:.{1,32})$',
  dotAll: true,
  unicode: true,
);

/// T-312: an `inst:<code>` id holds the institution code as the sender or
/// the registry gave it (`CIB-EG`, `bank.misr`, Arabic...), so `,` and `%`
/// are escaped in the stored list.
String _escapeId(String id) => id.replaceAll('%', '%25').replaceAll(',', '%2C');
String _unescapeId(String s) => s.replaceAll('%2C', ',').replaceAll('%25', '%');

/// T-372: the `settings.key` of [Settings.accountCurrencyAssumed] (ingestion
/// reads and writes the row inside its own transaction).
const String accountCurrencyAssumedKey = 'account_currency_assumed';

final RegExp _currencyCodePattern = RegExp(r'^[A-Z]{3}$');

/// T-372: the codec of [Settings.accountCurrencyAssumed]: `id=CUR` pairs
/// joined by `,`, sorted, with `%`, `,` and `=` escaped in the id. At most
/// [maxEntries]; a stored text that doesn't decode reads as empty (nothing
/// assumed, so nothing is ever corrected: the safe side).
abstract final class AccountCurrencyAssumedCodec {
  static const int maxEntries = 300;

  static String _esc(String id) => _escapeId(id).replaceAll('=', '%3D');
  static String _unesc(String s) => _unescapeId(s.replaceAll('%3D', '='));

  static Map<String, String>? decode(String s) {
    if (s.isEmpty) return <String, String>{};
    final out = <String, String>{};
    final parts = s.split(',');
    if (parts.length > maxEntries) return null;
    for (final p in parts) {
      final eq = p.indexOf('=');
      if (eq <= 0) return null;
      final id = _unesc(p.substring(0, eq));
      final code = p.substring(eq + 1);
      if (id.isEmpty ||
          id.length > 64 ||
          !_currencyCodePattern.hasMatch(code)) {
        return null;
      }
      out[id] = code;
    }
    return out;
  }

  static String encode(Map<String, String> v) => ([
    for (final e in v.entries) '${_esc(e.key)}=${e.value}',
  ]..sort()).join(',');
}

/// The settings. Defaults are the SRS assumptions named beside them.
abstract final class Settings {
  static final language = SettingKey.enumeration(
    'language',
    LanguagePref.values,
    byDefault: LanguagePref.ar,
  );
  static final digits = SettingKey.enumeration(
    'digits',
    DigitsPref.values,
    byDefault: DigitsPref.auto,
  );
  static final theme = SettingKey.enumeration(
    'theme',
    ThemePref.values,
    byDefault: ThemePref.light,
  );

  /// BR-BUD-01: 1–28; day 1 (calendar month) until set (A-43).
  static final paydayDay = SettingKey.integer(
    'payday_day',
    byDefault: 1,
    min: 1,
    max: 28,
  );

  /// The payday eras (EC-21, T-051): `payday_day` stays the user-facing value
  /// and equals the last era's day. Written first by `setPayday`.
  static final paydayEras = SettingKey.paydaySchedule('payday_eras');

  // `charts.period` (T-188) is also a setting; its key lives beside its
  // feature in `features/insights/application/chart_period_providers.dart`.

  /// T-195 (D-71): "My salary" (amount, currency, payday, account); unset
  /// is null and the feature is off. Not a transaction: the expected salary
  /// is in no total until a real transaction is tied to it.
  static final salaryPlan = SettingKey.custom<SalaryPlan?>(
    'salary.plan',
    byDefault: null,
    decode: SalaryPlan.tryFromJson,
    encode: (v) => v?.toJson() ?? '',
  );

  /// T-195: the salary matcher's memory (entries tied to a payday, skipped
  /// paydays, declined merges). Always readable: bad text reads as empty.
  static final salaryState = SettingKey.custom<SalaryState>(
    'salary.state',
    byDefault: SalaryState.empty,
    decode: SalaryState.fromJson,
    encode: (v) => v.toJson(),
  );

  /// T-246 (D-81): what the automatic payday last did (previous value, banner
  /// pending, undone patterns). Unreadable text reads as empty.
  static final paydayAuto = SettingKey.custom<PaydayAutoState>(
    'payday_auto',
    byDefault: PaydayAutoState.empty,
    decode: PaydayAutoState.fromJson,
    encode: (v) => v.toJson(),
  );

  /// T-199 (D-75): balances the user typed per account and currency, each
  /// with the instant it is true for. Read as empty when unreadable.
  static final openingBalances = SettingKey.custom<OpeningBalances>(
    'balance.opening',
    byDefault: OpeningBalances.empty,
    decode: OpeningBalances.fromJson,
    encode: (v) => v.toJson(),
  );

  /// Optional (FR-ONB-03); unset is null.
  static final incomeTarget = SettingKey.optionalMoney('income_target');

  static final primaryCurrency = SettingKey.currency(
    'primary_currency',
    byDefault: Currency.of('EGP'),
  );

  /// The "≈" view: off by default (A-54).
  static final approxViewEnabled = SettingKey.boolean(
    'approx_view.enabled',
    byDefault: false,
  );
  static final approxViewTarget = SettingKey.currency(
    'approx_view.target',
    byDefault: Currency.of('EGP'),
  );

  /// T-280 (Q2): the ≈ view was turned on by itself once, the first time a
  /// second currency had activity. Never reset, so it never turns on again
  /// after the user turns it off.
  static final approxAutoOnDone = SettingKey.boolean(
    'approx_view.auto_on_done',
    byDefault: false,
  );

  /// T-280: Captain Zaghlol's "first foreign currency" notice is waiting.
  static final approxFirstForeignNotice = SettingKey.boolean(
    'approx_view.first_foreign_notice',
    byDefault: false,
  );

  // FR-NTF-01: every type can be switched off; all on by default.
  static final notifBudgetThreshold = SettingKey.boolean(
    'notif.budget_threshold',
    byDefault: true,
  );
  static final notifSpendingSpike = SettingKey.boolean(
    'notif.spending_spike',
    byDefault: true,
  );
  static final notifUpcomingDue = SettingKey.boolean(
    'notif.upcoming_due',
    byDefault: true,
  );
  // FU-219: how many days before the due date the bill reminder fires; the
  // default for new bills and installments (0 = the due day).
  static final notifDueDaysBefore = SettingKey.integer(
    'notif.due_days_before',
    byDefault: 3,
    min: 0,
    max: 30,
  );
  static final notifDuplicateCharge = SettingKey.boolean(
    'notif.duplicate_charge',
    byDefault: true,
  );
  static final notifSubscriptionRenewal = SettingKey.boolean(
    'notif.subscription_renewal',
    byDefault: true,
  );
  static final notifBackupFailure = SettingKey.boolean(
    'notif.backup_failure',
    byDefault: true,
  );
  static final notifWeeklySummary = SettingKey.boolean(
    'notif.weekly_summary',
    byDefault: true,
  );

  /// T-100 wiring: when the weekly summary last ran (epoch ms UTC); null:
  /// never. The summary runs on app start/resume when 7 days have passed.
  static final notifWeeklyLastRun = SettingKey.optionalInteger(
    'notif.weekly_summary_last_run',
    min: 0,
    max: 999999999999999,
  );

  /// T-277: where Captain Zaghlol's tip rotation stands (counters only, no
  /// personal data), as `usage.smart.habit.shown`. Unreadable text reads as
  /// the start.
  static final mascotTipState = SettingKey.custom<String>(
    'mascot.tip_state',
    byDefault: '',
    decode: (s) => RegExp(r'^\d{1,6}(\.\d{1,6}){3}$').hasMatch(s) ? s : null,
    encode: (v) => v,
  );

  /// T-215: epoch day of the last payday Captain Zaghlol celebrated; null:
  /// never. Stops a second celebration and old salaries from celebrating.
  static final mascotPaydayCelebrated = SettingKey.optionalInteger(
    'mascot.payday_celebrated',
    min: 0,
    max: 9999999,
  );

  /// T-294: ids of the salary transactions already celebrated (newest last,
  /// at most 32). Stops repeats, also after a restore of the same data.
  static final mascotPaydayCelebratedTxns = SettingKey.custom<List<String>>(
    'mascot.payday_celebrated_txns',
    byDefault: const <String>[],
    decode: (s) {
      try {
        final v = jsonDecode(s);
        if (v is! List || v.length > 32) return null;
        final ok = RegExp(r'^[A-Za-z0-9_-]{1,64}$');
        if (v.any((e) => e is! String || !ok.hasMatch(e))) return null;
        return v.cast<String>();
      } on FormatException {
        return null;
      }
    },
    encode: jsonEncode,
  );

  // FR-NTF-02, A-27: 23:00–08:00, as minutes after local midnight.
  static final quietHoursEnabled = SettingKey.boolean(
    'quiet_hours.enabled',
    byDefault: true,
  );
  static final quietHoursStartMin = SettingKey.integer(
    'quiet_hours.start_min',
    byDefault: 23 * 60,
    min: 0,
    max: 1439,
  );
  static final quietHoursEndMin = SettingKey.integer(
    'quiet_hours.end_min',
    byDefault: 8 * 60,
    min: 0,
    max: 1439,
  );

  /// Off until the user turns it on (FR-ONB-04).
  static final appLockEnabled = SettingKey.boolean(
    'app_lock.enabled',
    byDefault: false,
  );

  /// A-10: re-prompt after 1 minute in the background (0: at once).
  static final appLockTimeoutS = SettingKey.integer(
    'app_lock.timeout_s',
    byDefault: 60,
    min: 0,
    max: 3600,
  );

  /// T-298: vibration (haptic ticks); on by default.
  static final hapticsEnabled = SettingKey.boolean(
    'haptics.enabled',
    byDefault: true,
  );

  /// T-197 / D-73: the Money tab lists accounts in sections by type (on) or
  /// as one list (off).
  static final moneyGroupByType = SettingKey.boolean(
    'money.group_by_type',
    byDefault: true,
  );

  // Hide-amounts choices (FR-NTF-03, FR-WID-01; A-26: share cards hide).
  static final hideAmountsNotifications = SettingKey.boolean(
    'hide_amounts.notifications',
    byDefault: false,
  );

  /// D-67 / FR-HOME-06: the eye toggle. While on, every amount in the app
  /// shows as `****`, and notifications, the widget and share cards hide too.
  static final hideAmountsApp = SettingKey.boolean(
    'hide_amounts.app',
    byDefault: false,
  );
  static final hideAmountsWidget = SettingKey.boolean(
    'hide_amounts.widget',
    byDefault: false,
  );
  static final hideAmountsShareCards = SettingKey.boolean(
    'hide_amounts.share_cards',
    byDefault: true,
  );

  // Capture sources (FR-ONB-07): all on until the user turns one off.
  static final captureSms = SettingKey.boolean('capture.sms', byDefault: true);
  static final captureNotifications = SettingKey.boolean(
    'capture.notifications',
    byDefault: true,
  );

  /// Opt-in (D-13): off by default.
  static final contributionOptIn = SettingKey.boolean(
    'contribution_opt_in',
    byDefault: false,
  );

  /// T-214 (D-42): the user allowed the OS online speech recognizer; asked
  /// once, revocable in Settings > Privacy. Off until allowed.
  static final voiceOnlineConsent = SettingKey.boolean(
    'voice.online_consent',
    byDefault: false,
  );

  /// A-11: 6 months, up to 24.
  static final scanDepthMonths = SettingKey.integer(
    'scan_depth_months',
    byDefault: 6,
    min: 1,
    max: 24,
  );

  /// T-048 (FU-109 M-1, PO): opt-in "scan the last 3 months" for phone-number
  /// senders the user added. Off by default; those senders are otherwise
  /// live capture only.
  static final scanPersonalSenders = SettingKey.boolean(
    'capture.scan_personal_senders',
    byDefault: false,
  );

  /// FR-ONB-11: the setup steps (slugs) the user finished or skipped.
  static final setupProgress = SettingKey.slugSet('setup_progress');

  /// T-104: the civil day (epoch days) Home first ran; the A-65 "7 days"
  /// backup suggestion counts from it. Null until first written.
  static final setupInstalledOn = SettingKey.optionalInteger(
    'setup_installed_on',
    min: 0,
    max: 999999,
  );

  /// T-097 (FR-ONB-10, D-21): contextual setup suggestions already shown or
  /// dismissed. Each one is offered once and never again.
  static final setupSuggestionsHandled = SettingKey.slugSet(
    'setup_suggestions_handled',
  );

  /// T-311 (D-99): ids of the accounts and cards the user already went
  /// through in the one-by-one review (or marked "not mine"). Account ids
  /// are not slugs (they hold `-` and `:`), so this has its own codec.
  static final accountReviewDone = SettingKey.custom<Set<String>>(
    'account_review_done',
    byDefault: const <String>{},
    decode: (s) {
      if (s.isEmpty) return <String>{};
      final parts = [for (final p in s.split(',')) _unescapeId(p)];
      if (parts.length > 300 ||
          parts.any((p) => !_accountIdPattern.hasMatch(p))) {
        return null;
      }
      return parts.toSet();
    },
    encode: (v) => ([for (final id in v) _escapeId(id)]..sort()).join(','),
  );

  /// T-372 (D-100 1): accounts and cards whose currency ingestion assumed
  /// (first seen through a foreign-only purchase), as `id → currency code`.
  /// Written only by ingestion, in its write transaction. An entry counts
  /// only while the account's currency still equals it. See
  /// [AccountCurrencyAssumedCodec].
  static final accountCurrencyAssumed = SettingKey.custom<Map<String, String>>(
    accountCurrencyAssumedKey,
    byDefault: const <String, String>{},
    decode: AccountCurrencyAssumedCodec.decode,
    encode: AccountCurrencyAssumedCodec.encode,
  );

  /// T-279 (D-86): foreign-currency budget offers already shown or dismissed,
  /// one slug per currency per month (`usd_<cycle start epoch day>`).
  static final budgetOffersHandled = SettingKey.slugSet(
    'budget_offers_handled',
  );

  /// When the paywall was last shown: epoch milliseconds UTC; null: never.
  static final paywallLastShown = SettingKey.optionalInteger(
    'paywall_last_shown',
    min: 0,
    max: 999999999999999,
  );

  /// FU-166a (A-22): when the app last raised an unsolicited Gold prompt
  /// (epoch ms UTC); null: never. Drives the one-a-week cap.
  static final upsellLastShown = SettingKey.optionalInteger(
    'upsell_last_shown',
    min: 0,
    max: 999999999999999,
  );

  /// FU-237a: the Smart ROI tips the user dismissed ("Not for me"), as
  /// `<currency>_<rule>` slugs in lower case.
  static final roiDismissedTips = SettingKey.slugSet('roi_dismissed_tips');

  /// T-066 (EC-14): the iOS "your Shortcuts went quiet" nudge is hidden until
  /// this time (epoch ms UTC) after the user dismissed it; null: not snoozed.
  static final iosNudgeSnoozedUntil = SettingKey.optionalInteger(
    'ios_nudge_snoozed_until',
    min: 0,
    max: 999999999999999,
  );

  // T-152 backup schedule and status (FR-BAK-02/04). Times: epoch ms UTC.
  static final backupSchedule = SettingKey.enumeration(
    'backup.schedule',
    BackupScheduleMode.values,
    byDefault: BackupScheduleMode.off,
  );
  static final backupDestination = SettingKey.enumeration(
    'backup.destination',
    BackupDestinationPref.values,
    byDefault: BackupDestinationPref.none,
  );

  /// FU-126: when the app last came to the foreground (epoch ms UTC), so the
  /// first resume of a process sweeps from there, not from 0.
  static final lastForegroundMs = SettingKey.optionalInteger(
    'cycle.last_foreground',
    min: 0,
    max: 999999999999999,
  );
  static final backupLastSuccess = SettingKey.optionalInteger(
    'backup.last_success',
    min: 0,
    max: 999999999999999,
  );
  static final backupLastFailure = SettingKey.optionalInteger(
    'backup.last_failure',
    min: 0,
    max: 999999999999999,
  );
  static final backupReminderAt = SettingKey.optionalInteger(
    'backup.reminder_at',
    min: 0,
    max: 999999999999999,
  );
}
