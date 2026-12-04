// T-104 (FR-ONB-04/10/11): what contextual cards Home shows. Builds the
// [SetupContext] for the T-097 engine from the cycle engine, budgets and
// backup state, and decides on the one-time app-lock offer and the finish
// setup card. No UI here.

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/settings/settings_keys.dart';
import '../../../core/settings/settings_providers.dart';
import '../../goals/data/goals_providers.dart';
import '../../transactions/data/transactions_providers.dart'
    show transactionRepositoryProvider;
import '../../accounts/data/account_review_providers.dart';
import '../../backup/application/schedule_providers.dart';
import '../../budget/application/budget_providers.dart';
import '../../onboarding/application/contextual.dart';
import '../../onboarding/application/setup_steps.dart';
import '../../salary/application/salary_providers.dart';
import '../../security/domain/app_lock_controller.dart';

/// Slug in `setup_suggestions_handled` for the app-lock offer (FR-ONB-04).
const String appLockOfferSlug = 'app_lock';

/// A salary-like credit the payday suggestion quotes.
final class SalaryCredit {
  const SalaryCredit(this.date, this.amount);
  final CivilDate date;
  final Money amount;
}

/// The latest salary credit: the newest entry of `salary.state` (its payday
/// anchor) with the amount of `salary.plan`. Null without a plan or entry.
final setupSalaryCreditProvider = Provider<AsyncValue<SalaryCredit?>>((ref) {
  final plan = ref.watch(salaryPlanProvider).value;
  final state = ref.watch(salaryStateProvider).value ?? SalaryState.empty;
  if (plan == null || state.entries.isEmpty) return const AsyncData(null);
  var latest = state.entries.first.anchor;
  for (final e in state.entries) {
    if (e.anchor.epochDay > latest.epochDay) latest = e.anchor;
  }
  return AsyncData(SalaryCredit(latest, plan.amount));
}, name: 'setupSalaryCreditProvider');

/// A backup exists: the backup module's last-backup record.
final setupBackupExistsProvider = FutureProvider<bool>(
  (ref) => ref.watch(backupExistsProvider.future),
  name: 'setupBackupExistsProvider',
);

final setupInstalledOnSettingProvider = settingProvider(
  Settings.setupInstalledOn,
);
final setupHandledProvider = settingProvider(Settings.setupSuggestionsHandled);

/// First-run day: written once, then read back.
final setupInstalledOnProvider = FutureProvider<CivilDate>((ref) async {
  final repo = await ref.watch(settingsRepositoryProvider.future);
  final stored = await repo.get(Settings.setupInstalledOn);
  if (stored != null) return CivilDate.fromEpochDay(stored);
  final today = ref.read(todayProvider);
  await repo.set(Settings.setupInstalledOn, today.epochDay);
  return today;
}, name: 'setupInstalledOnProvider');

final setupContextProvider = FutureProvider<SetupContext>((ref) async {
  final today = ref.watch(todayProvider);
  final installed = await ref.watch(setupInstalledOnProvider.future);
  final schedule = await ref.watch(paydayScheduleProvider.future);
  final repo = await ref.watch(cycleRepositoryProvider.future);
  final budgets = await repo.cycleBudgets();
  final eras = await ref.watch(paydayErasProvider.future);
  final salary = ref.watch(setupSalaryCreditProvider).value;
  final backup = await ref.watch(setupBackupExistsProvider.future);
  final goalsOn = ref.watch(goalsEnabledProvider);
  var hasGoals = false;
  var txnCount = 0;
  if (goalsOn) {
    final goals = await ref.watch(goalsRepositoryProvider.future);
    hasGoals = (await goals.list(
      statuses: const {'active', 'reached', 'archived'},
    )).isNotEmpty;
    final txns = await ref.watch(transactionRepositoryProvider.future);
    txnCount = await txns.count();
  }
  // The first full cycle starts after the one the user installed in.
  final firstFull = schedule.cycleOn(
    schedule.cycleOn(installed).end.plusDays(1),
  );
  return SetupContext(
    today: today,
    installedOn: installed,
    paydayConfigured: eras != null,
    hasBudgets: budgets.isNotEmpty,
    backupExists: backup,
    latestSalaryCredit: salary?.date,
    firstCycleEnd: firstFull.end,
    goalsEnabled: goalsOn,
    hasGoals: hasGoals,
    transactionCount: txnCount,
  );
}, name: 'setupContextProvider');

final class HomeCards {
  const HomeCards({
    this.suggestion,
    this.offerAppLock = false,
    this.steps = const [],
    this.openSteps = const [],
  });

  final SetupSuggestion? suggestion;
  final bool offerAppLock;

  /// C-41: the platform's steps, and which of them are still open. The card
  /// shows while any is open and it was not dismissed.
  final List<SetupStep> steps;
  final List<SetupStep> openSteps;

  int get stepsLeft => openSteps.length;

  bool get isEmpty => suggestion == null && !offerAppLock && stepsLeft == 0;
}

/// [hasTransactions]: the app-lock offer waits until there is data to protect.
final homeCardsProvider = FutureProvider.family<HomeCards, bool>((
  ref,
  hasTransactions,
) async {
  final handled = await ref.watch(setupHandledProvider.future);
  final lockOn = await ref.watch(appLockEnabledProvider.future);
  final progress = await ref.watch(setupProgressProvider.future);
  final ctx = await ref.watch(setupContextProvider.future);
  final steps = setupStepsFor(ios: defaultTargetPlatform == TargetPlatform.iOS);
  final open = handled.contains(finishSetupDismissedSlug)
      ? const <SetupStep>[]
      : openSetupSteps(
          steps,
          progress: progress,
          lockOn: lockOn,
          cardsPending: ref.watch(pendingAccountReviewCountProvider) > 0,
        );
  return HomeCards(
    suggestion: nextSetupSuggestion(ctx, handled: handled),
    // The checklist's lock step covers the offer while the card shows.
    offerAppLock:
        hasTransactions &&
        !lockOn &&
        open.isEmpty &&
        !handled.contains(appLockOfferSlug),
    steps: steps,
    openSteps: open,
  );
}, name: 'homeCardsProvider');

/// Writes the card actions. Uses providers, never widgets, for storage.
class HomeCardActions {
  HomeCardActions(this._ref);
  final Ref _ref;

  /// × on the finish-setup card: never shown again. Returns an undo.
  Future<void> dismissFinishSetup() => _mark(finishSetupDismissedSlug);

  Future<void> undoDismissFinishSetup() async {
    final repo = await _ref.read(settingsRepositoryProvider.future);
    final now = await repo.get(Settings.setupSuggestionsHandled);
    await repo.set(Settings.setupSuggestionsHandled, {
      for (final x in now)
        if (x != finishSetupDismissedSlug) x,
    });
  }

  Future<void> _mark(String slug) async {
    final repo = await _ref.read(settingsRepositoryProvider.future);
    final now = await repo.get(Settings.setupSuggestionsHandled);
    await repo.set(Settings.setupSuggestionsHandled, {...now, slug});
  }

  Future<void> handle(SetupSuggestionKind kind) async {
    final repo = await _ref.read(settingsRepositoryProvider.future);
    await SetupSuggestionStore(repo).markHandled(kind);
  }

  /// Turns app lock on (OS check first). Also hides amounts in notifications
  /// (FU-130). The offer is then spent. Returns the result for the UI.
  Future<EnableLockResult> enableAppLock(String reason) async {
    // FU-172b: hide amounts first, so a later failed write can never leave
    // the lock on with amounts visible; undo it when the lock is not enabled.
    final repo = await _ref.read(settingsRepositoryProvider.future);
    final before = await repo.get(Settings.hideAmountsNotifications);
    await repo.set(Settings.hideAmountsNotifications, true);
    final EnableLockResult r;
    try {
      r = await _ref.read(appLockControllerProvider.notifier).enable(reason);
    } on Object {
      await repo.set(Settings.hideAmountsNotifications, before);
      rethrow;
    }
    if (r != EnableLockResult.enabled) {
      await repo.set(Settings.hideAmountsNotifications, before);
      return r;
    }
    try {
      final now = await repo.get(Settings.setupSuggestionsHandled);
      await repo.set(Settings.setupSuggestionsHandled, {
        ...now,
        appLockOfferSlug,
      });
    } on Object {
      // The lock is on and amounts are hidden; the offer may show once more.
    }
    return r;
  }
}

final homeCardActionsProvider = Provider<HomeCardActions>(
  HomeCardActions.new,
  name: 'homeCardActionsProvider',
);
