// T-398 M-1: Ask answers a goal's figure from the same source as the goal
// screens (linked account balance; hidden account is "not counted").
// Synthetic data.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart' hide Settings;
import 'package:zaghlol/core/db/daos/accounts_dao.dart';
import 'package:zaghlol/features/ask/data/ask_providers.dart';
import 'package:zaghlol/features/ask/domain/ask_models.dart';
import 'package:zaghlol/features/budget/application/budget_providers.dart';
import 'package:zaghlol/features/goals/data/goals_providers.dart';
import 'package:zaghlol/features/goals/data/goals_repository.dart';
import 'package:zaghlol/features/goals/presentation/goals_ui_providers.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/financial_fixtures.dart';

void main() {
  late EncryptedDb edb;
  late AppDatabase db;
  late ProviderContainer c;
  late String goalId;
  final egp = Currency.of('EGP');
  final now = DateTime.utc(2026, 11, 10, 10);

  setUp(() async {
    edb = await EncryptedDb.open(background: false);
    db = edb.db;
    await db.into(db.accounts).insert(account('acc1'));
    final repo = GoalsRepository(
      db,
      nowMs: () => now.millisecondsSinceEpoch,
      newId: () => 'g1',
      offsetMinAt: (_) => 120,
      recategorize: (_, _) async {},
      enabled: true,
      onEvent: (_) {},
    );
    goalId = await repo.createMoneyGoal(
      name: 'Car',
      icon: 'trip',
      target: Money(egp, 500000),
      planned: Money(egp, 20000),
      linkedAccountId: 'acc1',
    );
    await AccountsDao(db).upsertBalance(
      accountId: 'acc1',
      currency: egp,
      asOf: now.millisecondsSinceEpoch,
      balance: Money(egp, 123400),
    );
    c = ProviderContainer(
      overrides: [
        goalsRepositoryProvider.overrideWith((ref) async => repo),
        goalsEnabledProvider.overrideWithValue(true),
        paydayScheduleProvider.overrideWith(
          (ref) async => PaydaySchedule.single(1),
        ),
      ],
    );
  });
  tearDown(() async {
    c.dispose();
    await edb.close();
  });

  Future<List<AskGoalFigure>> figures() =>
      c.read(FutureProvider((ref) => askGoalFigures(ref)).future);

  test('a linked goal answers from the balance, like the goal view', () async {
    final f = (await figures()).single;
    final v = (await c.read(goalViewProvider(goalId).future))!;
    expect(f.saved, 123400);
    expect(f.saved, v.saved);
    expect(f.left, 500000 - 123400);
    expect(f.counted, isTrue);
  });

  test('a hidden linked account is not counted', () async {
    await (db.update(db.accounts)..where((a) => a.id.equals('acc1'))).write(
      const AccountsCompanion(isHidden: Value(1)),
    );
    final f = (await figures()).single;
    final v = (await c.read(goalViewProvider(goalId).future))!;
    expect(f.counted, isFalse);
    expect(v.counted, isFalse);
  });
}
