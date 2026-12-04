import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/daos/settings_dao.dart';
import 'package:zaghlol/core/settings/settings_repository.dart';
import 'package:zaghlol/features/onboarding/application/contextual.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/financial_fixtures.dart';

SetupContext ctx({
  CivilDate? today,
  CivilDate? installed,
  bool payday = false,
  bool budgets = false,
  bool backup = false,
  CivilDate? salary,
  CivilDate? cycleEnd,
  bool goals = false,
  bool hasGoals = false,
  int txns = 0,
}) => SetupContext(
  today: today ?? CivilDate(2026, 11, 3),
  installedOn: installed ?? CivilDate(2026, 11, 1),
  paydayConfigured: payday,
  hasBudgets: budgets,
  backupExists: backup,
  latestSalaryCredit: salary,
  firstCycleEnd: cycleEnd,
  goalsEnabled: goals,
  hasGoals: hasGoals,
  transactionCount: txns,
);

void main() {
  group('T-396 goal suggestion (A-77)', () {
    SetupSuggestionKind? kind(SetupContext c, [Set<String> h = const {}]) =>
        nextSetupSuggestion(c, handled: h)?.kind;

    test('needs 5 transactions, no goal, gate on', () {
      expect(kind(ctx(goals: true, txns: 5)), SetupSuggestionKind.goal);
      expect(kind(ctx(goals: true, txns: 4)), isNull);
      expect(kind(ctx(goals: true, txns: 5, hasGoals: true)), isNull);
      expect(kind(ctx(goals: false, txns: 5)), isNull);
    });

    test('order budget -> backup -> goal, one at a time', () {
      final end = CivilDate(2026, 11, 24);
      final late = ctx(
        today: CivilDate(2026, 11, 25),
        cycleEnd: end,
        goals: true,
        txns: 5,
      );
      expect(kind(late), SetupSuggestionKind.budget);
      expect(kind(late, {'budget'}), SetupSuggestionKind.backup);
      expect(kind(late, {'budget', 'backup'}), SetupSuggestionKind.goal);
    });

    test('handled for good after a choice or dismissal', () {
      expect(kind(ctx(goals: true, txns: 5), {'goal'}), isNull);
    });
  });

  test('T-246: a salary never raises a payday suggestion any more', () {
    expect(nextSetupSuggestion(ctx(salary: CivilDate(2026, 10, 25))), isNull);
    expect(nextSetupSuggestion(ctx(salary: CivilDate(2026, 10, 31))), isNull);
    expect(nextSetupSuggestion(ctx()), isNull);
  });

  test('budget suggestion only after the first cycle ended, no budgets', () {
    final end = CivilDate(2026, 11, 24);
    expect(
      nextSetupSuggestion(ctx(today: end, cycleEnd: end, backup: true)),
      isNull,
      reason: 'cycle still running on its last day',
    );
    final after = nextSetupSuggestion(
      ctx(today: end.plusDays(1), cycleEnd: end, backup: true),
    );
    expect(after?.kind, SetupSuggestionKind.budget);
    expect(
      nextSetupSuggestion(
        ctx(today: end.plusDays(1), cycleEnd: end, budgets: true, backup: true),
      ),
      isNull,
    );
  });

  test('backup suggestion on day 7, not 6, not when a backup exists', () {
    final i = CivilDate(2026, 11, 1);
    expect(
      nextSetupSuggestion(ctx(installed: i, today: i.plusDays(6))),
      isNull,
    );
    expect(
      nextSetupSuggestion(ctx(installed: i, today: i.plusDays(7)))?.kind,
      SetupSuggestionKind.backup,
    );
    expect(
      nextSetupSuggestion(
        ctx(installed: i, today: i.plusDays(30), backup: true),
      ),
      isNull,
    );
  });

  test('backup is offered when only a salary exists', () {
    final c = ctx(
      installed: CivilDate(2026, 10, 1),
      today: CivilDate(2026, 11, 1),
      salary: CivilDate(2026, 10, 25),
    );
    expect(nextSetupSuggestion(c)?.kind, SetupSuggestionKind.backup);
  });

  group('store', () {
    late EncryptedDb edb;
    setUp(() async => edb = await EncryptedDb.open());
    tearDown(() => edb.close());

    test('handled persists and hides the suggestion forever', () async {
      final repo = SettingsRepository(SettingsDao(edb.db));
      final store = SetupSuggestionStore(repo);
      final c = ctx(
        installed: CivilDate(2026, 10, 1),
        today: CivilDate(2026, 11, 1),
      );
      expect((await store.next(c))?.kind, SetupSuggestionKind.backup);
      await store.markHandled(SetupSuggestionKind.backup);
      expect(await store.next(c), isNull);
      final again = SetupSuggestionStore(
        SettingsRepository(SettingsDao(edb.db)),
      );
      expect(await again.next(c), isNull);
    });
  });
}
