// T-431: a transfer into a savings goal (category `sys:savings`) is not a
// place you spend at. Places leave it out; every total keeps it. Synthetic.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart' hide Settings;
import 'package:zaghlol/features/insights/data/chart_repository.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/financial_fixtures.dart';

int at(int d) => DateTime.utc(2026, 11, d, 10).millisecondsSinceEpoch;

void main() {
  late EncryptedDb edb;
  late AppDatabase db;
  setUp(() async {
    edb = await EncryptedDb.open(background: false);
    db = edb.db;
  });
  tearDown(() => edb.close());

  Future<void> cat(String id, String bucket) => db
      .into(db.categories)
      .insert(
        CategoriesCompanion.insert(
          id: id,
          nameAr: id,
          nameEn: id,
          icon: 'x',
          color: '#000000',
          bucket: bucket,
          sort: 0,
        ),
      );

  Future<void> add(
    String id,
    int amount,
    int day,
    String category,
    String? norm,
  ) => db
      .into(db.transactions)
      .insert(
        txn(id, accountId: 'a1', amountMinor: amount).copyWith(
          direction: const Value('expense'),
          occurredAt: Value(at(day)),
          categoryId: Value(category),
          merchantNorm: Value(norm),
          merchantRaw: Value(norm),
        ),
      );

  test('savings transfers leave every place list, not the totals', () async {
    await db.into(db.accounts).insert(account('a1'));
    await cat('sys:savings', 'savings');
    await cat('shop', 'wants');
    await add('s1', 90000, 3, 'sys:savings', 'transfer to savings');
    await add('m1', 4000, 4, 'shop', 'mall');
    await add('m2', 1000, 5, 'shop', 'cafe');

    final repo = ChartRepository(db);
    final p = ChartPeriod(CivilDate(2026, 11, 1), CivilDate(2026, 11, 30));
    final f = ChartFilter(currency: Currency.of('EGP'));

    final top =
        (await repo.topMerchants(p, f) as ChartReady<List<MerchantSpend>>).data;
    expect(top.map((m) => m.merchantNorm), ['mall', 'cafe']);
    expect(
      (await repo.merchantTotals(p, f)).map((r) => r.key),
      isNot(contains('transfer to savings')),
    );
    expect(await repo.merchantTotals(p, f, categoryId: 'sys:savings'), isEmpty);
    final other = await repo.otherMerchants(p, f, shown: 1);
    expect(other?.amount.minor, 1000);

    // Totals and categories are unchanged.
    final donut =
        (await repo.categoryDonut(p, f) as ChartReady<CategoryDonut>).data;
    expect(donut.total.minor, 95000);
    expect(
      donut.slices
          .firstWhere((s) => s.categoryId == 'sys:savings')
          .amount
          .minor,
      90000,
    );
    final flow = (await repo.cashFlow([
      p,
    ], f) as ChartReady<List<CashFlowPoint>>).data.single;
    expect(flow.spend.minor, 95000);
  });
}
