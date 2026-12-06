// T-409: pins every existing chart figure on a seeded encrypted database, so
// the move of the SQL fragments into `counted_spend_sql.dart` and the new
// value rule inside a category change nothing outside a category. The
// expected text was recorded from `main` before the change. Synthetic data.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart' hide Settings;
import 'package:zaghlol/features/insights/data/chart_repository.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/financial_fixtures.dart';

int at(int d, [int h = 10]) =>
    DateTime.utc(2026, 11, d, h).millisecondsSinceEpoch;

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
    String id, {
    required int amount,
    required int day,
    String account = 'a1',
    String direction = 'expense',
    String status = 'posted',
    String currency = 'EGP',
    bool internal = false,
    String? category,
    String? norm,
    String? raw,
  }) => db
      .into(db.transactions)
      .insert(
        txn(
          id,
          accountId: account,
          amountMinor: amount,
          currency: currency,
        ).copyWith(
          direction: Value(direction),
          status: Value(status),
          occurredAt: Value(at(day)),
          isInternal: Value(internal ? 1 : 0),
          categoryId: Value(category),
          merchantNorm: Value(norm),
          merchantRaw: Value(raw ?? norm),
        ),
      );

  test('existing figures on a seeded database', () async {
    await db.into(db.accounts).insert(account('a1'));
    await db
        .into(db.accounts)
        .insert(
          account('hid', last4: '9999').copyWith(isHidden: const Value(1)),
        );
    await db
        .into(db.accounts)
        .insert(account('cash', kind: 'cash', last4: null));
    await cat('sys:cash', 'needs');
    await cat('dining', 'wants');
    await cat('shop', 'wants');
    await add('w', amount: 5000, day: 2, category: 'sys:cash');
    await add(
      'p1',
      amount: 3000,
      day: 3,
      account: 'cash',
      category: 'dining',
      norm: 'cafe',
    );
    await add('d1', amount: 4000, day: 4, category: 'dining', norm: 'cafe');
    await add('d2', amount: 1500, day: 4, category: 'dining', norm: 'grill');
    await add('d3', amount: 700, day: 5, category: 'dining');
    await add('s1', amount: 9000, day: 5, category: 'shop', norm: 'mall');
    await add('s2', amount: 800, day: 6, norm: null, raw: 'Corner Shop');
    await add('u1', amount: 600, day: 6);
    await add(
      'rf',
      amount: 1000,
      day: 7,
      direction: 'refund',
      category: 'shop',
    );
    await add('inc', amount: 50000, day: 1, direction: 'income');
    await add(
      'in-t',
      amount: 7000,
      day: 8,
      direction: 'transfer_out',
      internal: true,
    );
    await add('dec', amount: 7000, day: 8, status: 'declined', norm: 'cafe');
    await add('hid1', amount: 7000, day: 8, account: 'hid', norm: 'cafe');
    await add('gbp', amount: 1234, day: 8, currency: 'GBP', norm: 'cafe');
    await db
        .into(db.offsetLinks)
        .insert(link('l1', expense: 's1', source: 'rf', amountMinor: 1000));

    final repo = ChartRepository(db);
    final p = ChartPeriod(CivilDate(2026, 11, 1), CivilDate(2026, 11, 30));
    final f = ChartFilter(currency: Currency.of('EGP'));
    final out = StringBuffer();
    final flow = (await repo.cashFlow([
      p,
    ], f) as ChartReady<List<CashFlowPoint>>).data.single;
    out.writeln('flow ${flow.income.minor} ${flow.spend.minor}');
    final donut =
        (await repo.categoryDonut(p, f) as ChartReady<CategoryDonut>).data;
    out.writeln('donut ${donut.total.minor} ${donut.coveredEarlier?.minor}');
    for (final s in donut.slices) {
      out.writeln('slice ${s.categoryId} ${s.amount.minor} ${s.count}');
    }
    final top =
        (await repo.topMerchants(p, f) as ChartReady<List<MerchantSpend>>).data;
    for (final m in top) {
      out.writeln('top ${m.merchantNorm} ${m.amount.minor} ${m.count}');
    }
    final other = await repo.otherMerchants(p, f, shown: 1);
    out.writeln('other ${other?.amount.minor} ${other?.count}');
    for (final c in [null, 'dining', 'shop', 'sys:cash']) {
      final s = await repo.scopedSpend(p, f, categoryId: c);
      out.writeln('scoped $c ${s.amount.minor} ${s.count}');
    }
    final su = await repo.scopedSpend(p, f, includeUncategorized: true);
    out.writeln('scopedUncat ${su.amount.minor} ${su.count}');
    final sm = await repo.scopedSpend(p, f, merchantNorm: 'cafe');
    out.writeln('scopedMerch ${sm.amount.minor} ${sm.count}');
    out.writeln('daily ${(await repo.dailySpend(p, f)).where((x) => x != 0)}');
    out.writeln(
      'everyday ${(await repo.dailyEverydaySpend(p, f)).where((x) => x != 0)}',
    );
    out.writeln(
      'cur ${(await repo.currenciesWithActivity(p)).map((c) => c.code)}',
    );
    expect(out.toString(), _expected);
  });
}

/// Recorded on `main` before T-409, with one deliberate change: inside a
/// category the drill header now uses the donut's value (FR-CHT-17), so
/// `scoped dining` is 9200 (= the slice) where `main` gave 6200 (the cash
/// cover of the Dining payment subtracted twice). Every other line is
/// byte-for-byte what `main` printed.
const _expected = '''flow 50000 20600
donut 20600 0
slice dining 9200 4
slice shop 8000 1
slice sys:cash 2000 1
slice null 1400 2
top mall 8000 1
top cafe 4000 2
top grill 1500 1
top corner shop 800 1
other 6300 4
scoped null 20600 8
scoped dining 9200 4
scoped shop 8000 1
scoped sys:cash 5000 1
scopedUncat 1400 2
scopedMerch 4000 2
daily (5000, 5500, 8700, 1400)
everyday (5000, 5500, 8700, 1400)
cur (EGP, GBP)
''';
