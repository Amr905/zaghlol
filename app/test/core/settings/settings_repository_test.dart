// T-020: typed settings on an encrypted database. AC1 "every setting has a
// default and round-trips": the first two tests cover every key in
// [allKeys]. AC2 "no plain prefs" is the grep test at the end. Synthetic data.

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database_providers.dart';
import 'package:zaghlol/core/db/daos/settings_dao.dart';
import 'package:zaghlol/core/settings/setting_key.dart';
import 'package:zaghlol/core/settings/settings_keys.dart';
import 'package:zaghlol/core/settings/settings_providers.dart';
import 'package:zaghlol/core/settings/settings_repository.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../db/financial_fixtures.dart';

final Currency egp = Currency.of('EGP');
final Currency kwd = Currency.of('KWD');

/// Every key with its documented default and a non-default sample.
final List<({SettingKey<Object?> key, Object? byDefault, Object? other})>
allKeys = [
  (key: Settings.language, byDefault: LanguagePref.ar, other: LanguagePref.en),
  (key: Settings.digits, byDefault: DigitsPref.auto, other: DigitsPref.western),
  (key: Settings.theme, byDefault: ThemePref.light, other: ThemePref.dark),
  (key: Settings.paydayDay, byDefault: 1, other: 28),
  (
    key: Settings.paydayEras,
    byDefault: null,
    other: PaydaySchedule.single(25).withChange(CivilDate(2026, 11, 10), 1),
  ),
  (key: Settings.incomeTarget, byDefault: null, other: Money(kwd, 1234567)),
  (
    key: Settings.salaryPlan,
    byDefault: null,
    other: SalaryPlan.tryCreate(
      amount: Money(kwd, 1234567),
      day: 25,
      accountId: 'acc-1',
    ),
  ),
  (
    key: Settings.openingBalances,
    byDefault: OpeningBalances.empty,
    other: OpeningBalances.empty.withEntry(
      'acc-1',
      Money(kwd, 1234567),
      DateTime.utc(2026, 11, 1),
    ),
  ),
  (
    key: Settings.salaryState,
    byDefault: SalaryState.empty,
    other: SalaryState.empty.withSkipped(CivilDate(2026, 11, 25)),
  ),
  (
    key: Settings.paydayAuto,
    byDefault: PaydayAutoState.empty,
    other: const PaydayAutoState(
      autoDay: 23,
      previous: 1,
      bannerPending: true,
      suppressed: [5],
    ),
  ),
  (key: Settings.primaryCurrency, byDefault: egp, other: kwd),
  (key: Settings.approxViewEnabled, byDefault: false, other: true),
  (key: Settings.approxViewTarget, byDefault: egp, other: Currency.of('USD')),
  (key: Settings.approxAutoOnDone, byDefault: false, other: true),
  (key: Settings.hapticsEnabled, byDefault: true, other: false),
  (key: Settings.approxFirstForeignNotice, byDefault: false, other: true),
  (
    key: Settings.budgetOffersHandled,
    byDefault: <String>{},
    other: {'usd_20000'},
  ),
  (key: Settings.notifBudgetThreshold, byDefault: true, other: false),
  (key: Settings.notifSpendingSpike, byDefault: true, other: false),
  (key: Settings.notifUpcomingDue, byDefault: true, other: false),
  (key: Settings.notifDueDaysBefore, byDefault: 3, other: 7),
  (key: Settings.notifDuplicateCharge, byDefault: true, other: false),
  (key: Settings.notifSubscriptionRenewal, byDefault: true, other: false),
  (key: Settings.notifBackupFailure, byDefault: true, other: false),
  (key: Settings.notifWeeklySummary, byDefault: true, other: false),
  (key: Settings.quietHoursEnabled, byDefault: true, other: false),
  (key: Settings.quietHoursStartMin, byDefault: 1380, other: 0),
  (key: Settings.quietHoursEndMin, byDefault: 480, other: 1439),
  (key: Settings.appLockEnabled, byDefault: false, other: true),
  (key: Settings.appLockTimeoutS, byDefault: 60, other: 0),
  (key: Settings.hideAmountsApp, byDefault: false, other: true),
  (key: Settings.moneyGroupByType, byDefault: true, other: false),
  (key: Settings.hideAmountsNotifications, byDefault: false, other: true),
  (key: Settings.hideAmountsWidget, byDefault: false, other: true),
  (key: Settings.hideAmountsShareCards, byDefault: true, other: false),
  (key: Settings.captureSms, byDefault: true, other: false),
  (key: Settings.captureNotifications, byDefault: true, other: false),
  (key: Settings.contributionOptIn, byDefault: false, other: true),
  (key: Settings.scanDepthMonths, byDefault: 6, other: 24),
  (key: Settings.scanPersonalSenders, byDefault: false, other: true),
  (
    key: Settings.setupProgress,
    byDefault: <String>{},
    other: {'payday', 'lock'},
  ),
  (
    key: Settings.setupSuggestionsHandled,
    byDefault: <String>{},
    other: {'budget'},
  ),
  (
    key: Settings.accountReviewDone,
    byDefault: <String>{},
    other: {'0a1b2c3d-1111-4222-8333-444455556666', 'inst:cib'},
  ),
  (
    key: Settings.accountCurrencyAssumed,
    byDefault: <String, String>{},
    other: {'0a1b2c3d-1111-4222-8333-444455556666': 'EGP', 'inst:c=b': 'USD'},
  ),
  (key: Settings.setupInstalledOn, byDefault: null, other: 20000),
  (key: Settings.paywallLastShown, byDefault: null, other: 1760000000000),
  (key: Settings.iosNudgeSnoozedUntil, byDefault: null, other: 1760000000000),
  (
    key: Settings.backupSchedule,
    byDefault: BackupScheduleMode.off,
    other: BackupScheduleMode.weekly,
  ),
  (
    key: Settings.backupDestination,
    byDefault: BackupDestinationPref.none,
    other: BackupDestinationPref.drive,
  ),
  (key: Settings.lastForegroundMs, byDefault: null, other: 1760000000000),
  (key: Settings.backupLastSuccess, byDefault: null, other: 1760000000000),
  (key: Settings.backupLastFailure, byDefault: null, other: 1760000000000),
  (key: Settings.backupReminderAt, byDefault: null, other: 1760000000000),
  (key: Settings.notifWeeklyLastRun, byDefault: null, other: 1760000000000),
  (key: Settings.upsellLastShown, byDefault: null, other: 1760000000000),
  (
    key: Settings.roiDismissedTips,
    byDefault: <String>{},
    other: {'egp_cash_idle'},
  ),
  (key: Settings.mascotPaydayCelebrated, byDefault: null, other: 20410),
  (
    key: Settings.mascotPaydayCelebratedTxns,
    byDefault: <String>[],
    other: ['t-1', 't_2'],
  ),
  (key: Settings.mascotTipState, byDefault: '', other: '2.1.0.3'),
  (key: Settings.voiceOnlineConsent, byDefault: false, other: true),
  (key: Settings.streakShow, byDefault: true, other: false),
  (key: Settings.streakBest, byDefault: 0, other: 30),
  (key: Settings.notifGoals, byDefault: true, other: false),
  (key: Settings.notifTightDay, byDefault: true, other: false),
  (key: Settings.notifMonthlyRecap, byDefault: true, other: false),
  (key: Settings.recapBuiltThrough, byDefault: '', other: '2026-11-01'),
  (key: Settings.recapNoticePeriod, byDefault: '', other: '2026-11-01'),
  (key: Settings.forecastWarnBelow(egp), byDefault: 0, other: 150000),
  (key: Settings.forecastWarnBelow(kwd), byDefault: 0, other: 1234567),
];

void main() {
  late EncryptedDb edb;
  late SettingsRepository repo;
  late SettingsDao dao;
  var clock = 100;

  setUp(() async {
    edb = await EncryptedDb.open();
    dao = SettingsDao(edb.db);
    clock = 100;
    repo = SettingsRepository(dao, nowMs: () => clock++);
  });

  tearDown(() => edb.close());

  test('every key is unique, valid for the table, and read as its default '
      'when unset (A-10/A-11/A-26/A-27/A-29/A-43/A-54)', () async {
    final names = allKeys.map((k) => k.key.name).toList();
    expect(names.toSet().length, names.length);
    for (final n in names) {
      expect(RegExp(r'^[a-z0-9_.]{1,64}$').hasMatch(n), isTrue);
    }
    for (final k in allKeys) {
      expect(await repo.get(k.key), k.byDefault, reason: k.key.name);
      expect(k.key.defaultValue, k.byDefault, reason: k.key.name);
    }
    expect(await dao.all(), isEmpty);
  });

  test('every key round-trips a non-default value and resets', () async {
    for (final k in allKeys) {
      await repo.set(k.key, k.other);
      expect(await repo.get(k.key), k.other, reason: k.key.name);
      await repo.reset(k.key);
      expect(await repo.get(k.key), k.byDefault, reason: k.key.name);
    }
  });

  test('every key is in the allKeys table (none forgotten)', () {
    final src = File('lib/core/settings/settings_keys.dart').readAsStringSync();
    final declared = src.split('static final').length - 1;
    // T-381: per-currency keys are one accessor (`static SettingKey<…>
    // name(Currency)`), listed in allKeys once per sample currency.
    final perCurrency = src.split('static SettingKey<').length - 1;
    expect(perCurrency, 1);
    final samples = allKeys
        .where((k) => k.key.name.startsWith('forecast.warn_below.'))
        .length;
    expect(samples, 2);
    expect(allKeys.length - samples, declared);
  });

  test('T-381: forecast.warn_below is per currency, keyed by the lower-case '
      'code; one currency never reads another', () async {
    expect(Settings.forecastWarnBelow(egp).name, 'forecast.warn_below.egp');
    await repo.set(Settings.forecastWarnBelow(egp), 50000);
    expect(await repo.get(Settings.forecastWarnBelow(kwd)), 0);
    expect(await repo.get(Settings.forecastWarnBelow(egp)), 50000);
    await expectLater(
      repo.set(Settings.forecastWarnBelow(egp), -1),
      throwsA(isA<SettingsException>()),
    );
  });

  test('documented defaults', () async {
    expect(await repo.get(Settings.paydayDay), 1);
    expect(await repo.get(Settings.quietHoursStartMin), 23 * 60);
    expect(await repo.get(Settings.quietHoursEndMin), 8 * 60);
    expect(await repo.get(Settings.appLockTimeoutS), 60);
    expect(await repo.get(Settings.approxViewEnabled), isFalse);
    expect(await repo.get(Settings.scanDepthMonths), 6);
    expect(await repo.get(Settings.hideAmountsShareCards), isTrue);
    expect(await repo.get(Settings.incomeTarget), isNull);
  });

  test('income target keeps its currency and exponent (JPY, KWD)', () async {
    final yen = Money(Currency.of('JPY'), 5000);
    await repo.set(Settings.incomeTarget, yen);
    expect(await repo.get(Settings.incomeTarget), yen);
    final neg = Money(kwd, 1);
    await repo.set(Settings.incomeTarget, neg);
    expect((await repo.get(Settings.incomeTarget))!.currency, kwd);
    await repo.set(Settings.incomeTarget, null);
    expect(await dao.read('income_target'), isNull);
  });

  test('payday accepts 1 and 28 only within range; 0, 29-31 refused and '
      'nothing is written', () async {
    for (final bad in [0, 29, 30, 31, -1, 1000]) {
      await expectLater(
        repo.set(Settings.paydayDay, bad),
        throwsA(
          isA<SettingsException>().having(
            (e) => e.code,
            'code',
            SettingsException.invalidValue,
          ),
        ),
      );
    }
    expect(await dao.read('payday_day'), isNull);
    await repo.set(Settings.paydayDay, 1);
    await repo.set(Settings.paydayDay, 28);
    expect(await repo.get(Settings.paydayDay), 28);
  });

  test('other ranges are enforced', () async {
    for (final f in <Future<void> Function()>[
      () => repo.set(Settings.scanDepthMonths, 0),
      () => repo.set(Settings.scanDepthMonths, 25),
      () => repo.set(Settings.quietHoursStartMin, 1440),
      () => repo.set(Settings.appLockTimeoutS, -1),
      () => repo.set(Settings.setupProgress, {'Bad Slug'}),
      () => repo.set(Settings.paywallLastShown, -5),
    ]) {
      await expectLater(f(), throwsA(isA<SettingsException>()));
    }
    expect(await dao.all(), isEmpty);
  });

  test('stored garbage reads as the default and is never thrown; the '
      'refusal carries no value', () async {
    const junk = 'T020SENTINEL';
    for (final k in allKeys) {
      await dao.write(k.key.name, junk, at: 1);
      expect(await repo.get(k.key), k.byDefault, reason: k.key.name);
    }
    // Arabic-Indic digits, padding, signs and overflow are not accepted.
    for (final v in ['٥', ' 5', '+5', '05', '5.0', '99999999999999999999']) {
      await dao.write('payday_day', v, at: 1);
      expect(await repo.get(Settings.paydayDay), 1, reason: v);
    }
    await dao.write('income_target', '12:egp', at: 1);
    expect(await repo.get(Settings.incomeTarget), isNull);
    await dao.write('income_target', '1.5:EGP', at: 1);
    expect(await repo.get(Settings.incomeTarget), isNull);
    try {
      await repo.set(Settings.setupProgress, {junk});
      fail('expected a refusal');
    } on SettingsException catch (e) {
      expect(e.toString().contains(junk), isFalse);
      expect(e.code, SettingsException.invalidValue);
    }
  });

  test('set stamps updated_at from the clock; last write wins', () async {
    await repo.set(Settings.theme, ThemePref.light);
    await repo.set(Settings.theme, ThemePref.dark);
    expect(await repo.get(Settings.theme), ThemePref.dark);
    final rows = await edb.db.select(edb.db.settings).get();
    expect(rows.single.updatedAt, 101);
  });

  test(
    'watch emits the default, then each change of its own key only',
    () async {
      final seen = <int>[];
      final sub = repo.watch(Settings.paydayDay).listen(seen.add);
      addTearDown(sub.cancel);
      await pumpEventQueue();
      await repo.set(Settings.paydayDay, 15);
      await pumpEventQueue();
      await repo.set(Settings.theme, ThemePref.dark);
      await pumpEventQueue();
      await repo.reset(Settings.paydayDay);
      // Drift delivers table updates asynchronously; on a loaded CI runner one
      // event-queue turn is not always enough, so wait (bounded) for the reset.
      for (var i = 0; i < 100 && seen.length < 3; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      await pumpEventQueue();
      expect(seen, [1, 15, 1]);
    },
  );

  test('two repositories on one database: both see the last write', () async {
    final other = SettingsRepository(SettingsDao(edb.db));
    await repo.set(Settings.digits, DigitsPref.arabicIndic);
    await other.set(Settings.digits, DigitsPref.western);
    expect(await repo.get(Settings.digits), DigitsPref.western);
  });

  test('providers: default first, then the written value', () async {
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWith((ref) async => edb.db)],
    );
    addTearDown(container.dispose);
    final seen = <int>[];
    container.listen(paydayDayProvider, (_, next) {
      if (next.hasValue) seen.add(next.requireValue);
    });
    await pumpEventQueue();
    final r = await container.read(settingsRepositoryProvider.future);
    await r.set(Settings.paydayDay, 9);
    for (var i = 0; i < 50 && seen.length < 2; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(seen, [1, 9]);
  });

  test('T-187: hide_amounts.app survives a restart (new repository, same '
      'database) and hideAmountsProvider follows it', () async {
    await repo.set(Settings.hideAmountsApp, true);
    final restarted = SettingsRepository(SettingsDao(edb.db));
    expect(await restarted.get(Settings.hideAmountsApp), isTrue);

    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWith((ref) async => edb.db)],
    );
    addTearDown(container.dispose);
    final seen = <bool>[];
    container.listen(hideAmountsProvider, (_, next) => seen.add(next));
    // Fails closed while the setting loads.
    expect(container.read(hideAmountsProvider), isTrue);
    for (
      var i = 0;
      i < 50 && container.read(hideAmountsAppProvider).isLoading;
      i++
    ) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(container.read(hideAmountsProvider), isTrue);
    final r = await container.read(settingsRepositoryProvider.future);
    await r.set(Settings.hideAmountsApp, false);
    for (var i = 0; i < 50 && container.read(hideAmountsProvider); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(container.read(hideAmountsProvider), isFalse);
  });

  test('no plain preferences anywhere in the app (AC2)', () {
    final banned = RegExp(
      r'shared_preferences|SharedPreferences|NSUserDefaults|UserDefaults|'
      r'PreferenceManager|getSharedPreferences|DataStore|flutter_secure_storage',
    );
    final hits = <String>[];
    for (final root in ['lib', 'ios', 'android/app/src']) {
      final dir = Directory(root);
      if (!dir.existsSync()) continue;
      for (final f in dir.listSync(recursive: true).whereType<File>()) {
        final p = f.path;
        if (!RegExp(r'\.(dart|kt|java|swift|m|h|gradle|kts|xml|plist)$')
            .hasMatch(p)) {
          continue;
        }
        final code = f.readAsLinesSync().where(
          (l) => !RegExp(r'^\s*(//|\*|/\*)').hasMatch(l),
        );
        if (code.any(banned.hasMatch)) hits.add(p);
      }
    }
    final pubspec = File('pubspec.yaml').readAsStringSync();
    if (banned.hasMatch(pubspec)) hits.add('pubspec.yaml');
    expect(hits, isEmpty);
  });
}
