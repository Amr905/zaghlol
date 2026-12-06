// T-414 (charts-plus §3.2, FU-540): S-22 figures pinned, and
// `budgetProgressFor` (the one source S-29 reads) agreeing with them, also for
// a category holding a cash-covered payment. Encrypted DB, synthetic data.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart' hide Settings;
import 'package:zaghlol/core/db/app_database_providers.dart';
import 'package:zaghlol/features/budget/application/budget_providers.dart';
import 'package:zaghlol/features/budget/domain/budget_progress.dart';
import 'package:zaghlol/features/budget/presentation/budget_providers_ui.dart';
import 'package:zaghlol/features/ingestion/data/device_local_zone.dart';
import 'package:zaghlol/features/insights/domain/chart_period_selection.dart';
import 'package:zaghlol/features/insights/presentation/v2/category_page_providers.dart';
import 'package:zaghlol/features/transactions/data/transactions_providers.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/financial_fixtures.dart';

int at(int m, int d, [int h = 10]) =>
    DateTime.utc(2026, m, d, h).millisecondsSinceEpoch;

void main() {
  late EncryptedDb edb;
  late AppDatabase db;
  late ProviderContainer container;

  Future<void> add(
    String id, {
    required int amount,
    required int when,
    String account = 'a1',
    String? category,
    String? norm,
  }) => db
      .into(db.transactions)
      .insert(
        txn(
          id,
          accountId: account,
          amountMinor: amount,
          occurredAt: when,
        ).copyWith(
          categoryId: Value(category),
          merchantNorm: Value(norm),
          merchantRaw: Value(norm),
        ),
      );

  Future<void> budget(
    String id,
    String category,
    int limit, {
    bool rollover = false,
  }) => db
      .into(db.budgets)
      .insert(
        BudgetsCompanion.insert(
          id: id,
          currency: 'EGP',
          limitMinor: limit,
          period: 'cycle',
          createdAt: 0,
          categoryId: Value(category),
          rollover: Value(rollover ? 1 : 0),
        ),
      );

  setUp(() async {
    edb = await EncryptedDb.open(background: false);
    db = edb.db;
    await db.into(db.accounts).insert(account('a1'));
    await db
        .into(db.accounts)
        .insert(account('cash', kind: 'cash', last4: null));
    await db
        .into(db.accounts)
        .insert(
          account('hid', last4: '9999').copyWith(isHidden: const Value(1)),
        );
    for (final c in ['sys:cash', 'dining', 'rent']) {
      await db
          .into(db.categories)
          .insert(
            CategoriesCompanion.insert(
              id: c,
              nameAr: c,
              nameEn: c,
              icon: 'x',
              color: '#000000',
              bucket: 'wants',
              sort: 0,
            ),
          );
    }
    // October (the cycle before): dining 1,000.00 of a 2,500.00 limit.
    await add('o1', amount: 100000, when: at(10, 5), category: 'dining');
    // November: cash 1,000.00 withdrawn, 300.00 paid in cash (covered),
    // two card rows, one hidden-account row (never counted), rent.
    await add('w', amount: 100000, when: at(11, 2), category: 'sys:cash');
    await add(
      'p',
      amount: 30000,
      when: at(11, 3),
      account: 'cash',
      category: 'dining',
      norm: 'cafe',
    );
    await add(
      'd1',
      amount: 40000,
      when: at(11, 4),
      category: 'dining',
      norm: 'cafe',
    );
    await add(
      'd2',
      amount: 15000,
      when: at(11, 6),
      category: 'dining',
      norm: 'grill',
    );
    await add(
      'h',
      amount: 99900,
      when: at(11, 7),
      account: 'hid',
      category: 'dining',
    );
    await add('r', amount: 500000, when: at(11, 1), category: 'rent');
    await budget('b-dining', 'dining', 250000, rollover: true);
    await budget('b-rent', 'rent', 500000);
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWith((ref) async => db),
        clockProvider.overrideWithValue(() => DateTime.utc(2026, 11, 10, 10)),
        localZoneProvider.overrideWithValue(const FixedLocalZone(120)),
      ],
    );
  });
  tearDown(() async {
    container.dispose();
    await edb.close();
  });

  test(
    'S-22 figures are pinned (same before and after the refactor)',
    () async {
      final data = await container.read(budgetScreenDataProvider.future);
      final c = data.currencies.single;
      final rows = {for (final r in c.rows) r.categoryId: r.progress};
      expect(c.spent.minor, 655000);
      expect(rows['dining']!.spent.minor, 85000);
      expect(rows['dining']!.effectiveLimit.minor, 400000);
      expect(rows['dining']!.remaining.minor, 315000);
      expect(rows['rent']!.spent.minor, 500000);
      expect(rows['rent']!.remaining.minor, 0);
      expect(c.notBudgeted.minor, 70000);
    },
  );

  test('FU-540: budgetProgressFor, S-22 and the category page agree for a '
      'category with a cash-covered payment, rollover on', () async {
    final data = await container.read(budgetScreenDataProvider.future);
    final screen = data.currencies.single.rows
        .firstWhere((r) => r.categoryId == 'dining')
        .progress;
    final map = await container.read(_progressProvider(data.cycle).future);
    final p = map[('dining', Currency.of('EGP'))]!;
    expect(p.spent.minor, screen.spent.minor);
    expect(p.effectiveLimit.minor, screen.effectiveLimit.minor);
    expect(p.remaining.minor, screen.remaining.minor);

    const key = CategoryPageKey(
      'EGP',
      'dining',
      ChartPeriodSelection.thisCycle,
    );
    final sub = container.listen(categoryPageFiguresProvider(key), (_, _) {});
    addTearDown(sub.close);
    final page = await container.read(categoryPageFiguresProvider(key).future);
    // 300.00 paid from cash counts in Dining on both screens.
    expect(page.amount.minor, 85000);
    expect(page.amount.minor, screen.spent.minor);
    expect(page.leftOfBudget!.minor, screen.remaining.minor);
    expect(page.leftOfBudget!.minor, 315000);
  });
}

final _progressProvider =
    FutureProvider.family<Map<(String, Currency), BudgetProgress>, Cycle>(
      (ref, cycle) => budgetProgressFor(ref, cycle),
    );
