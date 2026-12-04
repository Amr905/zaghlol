import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart' hide Settings;
import 'package:zaghlol/core/db/app_database_providers.dart';
import 'package:zaghlol/core/db/daos/settings_dao.dart';
import 'package:zaghlol/core/settings/settings_keys.dart';
import 'package:zaghlol/core/settings/settings_repository.dart';
import 'package:zaghlol/features/security/domain/app_lock_controller.dart';
import 'package:drift/native.dart';
import 'package:zaghlol/core/settings/settings_providers.dart';
import 'package:zaghlol/features/accounts/data/account_review_providers.dart';
import 'package:zaghlol/features/home/application/home_cards.dart';
import 'package:zaghlol/features/onboarding/application/contextual.dart';
import 'package:zaghlol/features/onboarding/application/setup_steps.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

SetupContext _ctx() => SetupContext(
  today: CivilDate(2026, 11, 20),
  installedOn: CivilDate(2026, 11, 19),
  paydayConfigured: true,
  hasBudgets: true,
  backupExists: true,
);

Future<HomeCards> _read(ProviderContainer c, bool tx) {
  final p = homeCardsProvider(tx);
  c.listen(p, (_, _) {});
  return c.read(p.future);
}

ProviderContainer _c({
  bool lockOn = false,
  Set<String> handled = const {},
  Set<String> progress = const {},
  bool cardsPending = false,
}) {
  final c = ProviderContainer(
    overrides: [
      setupContextProvider.overrideWith((ref) async => _ctx()),
      setupSalaryCreditProvider.overrideWithValue(const AsyncData(null)),
      setupHandledProvider.overrideWith((ref) => Stream.value(handled)),
      appLockEnabledProvider.overrideWith((ref) => Stream.value(lockOn)),
      setupProgressProvider.overrideWith((ref) => Stream.value(progress)),
      pendingAccountReviewCountProvider.overrideWithValue(cardsPending ? 1 : 0),
    ],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  const noCard = {finishSetupDismissedSlug};

  test('app lock offer needs transactions', () async {
    final c = _c(handled: noCard);
    expect((await _read(c, false)).offerAppLock, false);
    expect((await _read(c, true)).offerAppLock, true);
  });

  test('app lock offer is once and only while the lock is off', () async {
    expect(
      (await _read(_c(lockOn: true, handled: noCard), true)).offerAppLock,
      false,
    );
    expect(
      (await _read(
        _c(handled: {...noCard, appLockOfferSlug}),
        true,
      )).offerAppLock,
      false,
    );
  });

  test(
    'finish setup: skipped permission steps not yet done, plus lock',
    () async {
      final c = _c(
        cardsPending: true,
        progress: {'skip_sms', 'skip_notifications', 'done_notifications'},
      );
      final h = await _read(c, true);
      expect(h.openSteps, [SetupStep.sms, SetupStep.cards, SetupStep.lock]);
      expect(
        h.steps.length,
        4,
        reason: 'Android: sms, notifications, cards, lock',
      );
      expect(h.offerAppLock, false, reason: 'the lock step covers the offer');
    },
  );

  test('finish setup: payday and backup are not steps (A-78)', () {
    for (final ios in [true, false]) {
      expect(
        setupStepsFor(ios: ios).map((e) => e.name),
        isNot(anyOf(contains('payday'), contains('backup'))),
      );
    }
    expect(setupStepsFor(ios: true), [
      SetupStep.shortcuts,
      SetupStep.cards,
      SetupStep.lock,
    ]);
  });

  test('finish setup: gone when every step is done or dismissed', () async {
    final done = _c(lockOn: true);
    expect((await _read(done, true)).stepsLeft, 0);
    final gone = _c(handled: noCard, progress: {'skip_sms'});
    expect((await _read(gone, true)).stepsLeft, 0);
  });

  group('HomeCardActions.enableAppLock (FU-130)', () {
    Future<(SettingsRepository, EnableLockResult)> run(
      EnableLockResult result, {
      bool throws = false,
    }) async {
      final db = AppDatabase(NativeDatabase.memory(), validateSchema: false);
      addTearDown(db.close);
      final repo = SettingsRepository(SettingsDao(db));
      final c = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWith((ref) async => db),
          settingsRepositoryProvider.overrideWith((ref) async => repo),
          appLockControllerProvider.overrideWith(
            () => _FakeLock(result, throws: throws),
          ),
        ],
      );
      addTearDown(c.dispose);
      try {
        final r = await c.read(homeCardActionsProvider).enableAppLock('x');
        return (repo, r);
      } on StateError {
        return (repo, EnableLockResult.failed);
      }
    }

    test('enabled hides amounts and spends the offer', () async {
      final (repo, r) = await run(EnableLockResult.enabled);
      expect(r, EnableLockResult.enabled);
      expect(await repo.get(Settings.hideAmountsNotifications), isTrue);
      expect(
        await repo.get(Settings.setupSuggestionsHandled),
        contains(appLockOfferSlug),
      );
    });

    test('a throwing enable restores the hide-amounts setting', () async {
      final (repo, _) = await run(EnableLockResult.enabled, throws: true);
      expect(await repo.get(Settings.hideAmountsNotifications), isFalse);
    });

    for (final bad in [EnableLockResult.notSecure, EnableLockResult.failed]) {
      test('$bad changes nothing', () async {
        final (repo, _) = await run(bad);
        expect(await repo.get(Settings.hideAmountsNotifications), isFalse);
        expect(await repo.get(Settings.setupSuggestionsHandled), isEmpty);
      });
    }
  });
}

class _FakeLock extends AppLockController {
  _FakeLock(this.result, {this.throws = false});
  final EnableLockResult result;
  final bool throws;
  @override
  Future<EnableLockResult> enable(String reason) async {
    if (throws) throw StateError('x');
    return result;
  }
}
