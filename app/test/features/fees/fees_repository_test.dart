// T-391: the fees read model and the user's choices, on a real encrypted
// database. AC map: see docs/04-tasks/tasks/T-391.md.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart';
import 'package:zaghlol/core/db/cash_cover_sql.dart';
import 'package:zaghlol/core/db/daos/accounts_dao.dart';
import 'package:zaghlol/core/db/daos/fee_notes_dao.dart';
import 'package:zaghlol/core/db/daos/transactions_dao.dart';
import 'package:zaghlol/features/budget/data/cycle_repository.dart';
import 'package:zaghlol/features/fees/data/fees_repository.dart';
import 'package:zaghlol/features/ingestion/data/device_local_zone.dart';
import 'package:zaghlol/features/insights/data/chart_repository.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol/features/fees/domain/fees_models.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../core/db/financial_fixtures.dart';

final Currency egp = Currency.of('EGP');
final Currency usd = Currency.of('USD');
final CivilDate from = CivilDate(2026, 10, 25);
final CivilDate to = CivilDate(2026, 11, 24);

void main() {
  late EncryptedDb edb;
  late TransactionsDao txns;
  late FeeNotesDao notes;
  late FeesRepository repo;

  setUp(() async {
    edb = await EncryptedDb.open(background: false);
    txns = TransactionsDao(edb.db);
    notes = FeeNotesDao(edb.db);
    repo = FeesRepository(edb.db, nowMs: () => t0 + 1000);
    await AccountsDao(edb.db).insert(account('acc1'));
    await txns.insert(txn('p1', amountMinor: 100500, merchant: 'ATM'));
    await notes.upsert(
      txnId: 'p1',
      fee: Money(egp, 500),
      feeType: FeeTypeCode.atm,
    );
    await txns.insert(txn('f1', direction: 'fee', amountMinor: 1500));
    await txns.setFeeType('f1', FeeTypeCode.transfer);
    await txns.insert(
      txn('f2', direction: 'fee', amountMinor: 4650, currency: 'USD'),
    );
  });

  tearDown(() => edb.close());

  // M-1: the real spend figures, not a sum of rows. The cycle total
  // (CycleRepository, which applies the cash cover) and the daily chart
  // spend (ChartRepository), in EGP.
  final cycle = Cycle(
    start: CivilDate(2026, 10, 25),
    end: CivilDate(2026, 11, 24),
  );
  Future<List<int>> spend() async {
    final totals = await CycleRepository(
      edb.db,
      nowUtcMs: () => t0,
      zone: const FixedLocalZone(120),
    ).computeLive(cycle);
    final daily = await ChartRepository(edb.db)
        .dailySpend(ChartPeriod(from, to), ChartFilter(currency: egp));
    return [totals[egp]!.spend.minor, daily.fold(0, (a, b) => a + b)];
  }

  test('rows and notes, per currency, never summed across', () async {
    final e = await repo.entries(egp, from, to);
    expect(e.map((x) => (x.type, x.amount.minor, x.included)).toSet(), {
      ('atm', 500, true),
      ('transfer', 1500, false),
    });
    final s = summarizeFees(egp, e);
    expect(s.total.minor, 2000);
    expect(s.count, 2);
    expect((await repo.entries(usd, from, to)).single.amount.minor, 4650);
    expect((await repo.currencies(from, to)).map((c) => c.code), [
      'EGP',
      'USD',
    ]);
  });

  test('outside the period nothing shows; anyFee still knows', () async {
    final later = CivilDate(2027, 1, 1);
    expect(await repo.entries(egp, later, later), isEmpty);
    expect(await repo.anyFee(egp), isTrue);
    expect(await repo.anyFee(Currency.of('KWD')), isFalse);
  });

  test('an included fee never changes a spend total or adds a row', () async {
    final before = await spend();
    await repo.removeNote('p1');
    expect(await spend(), before);
    await notes.upsert(
      txnId: 'p1',
      fee: Money(egp, 500),
      feeType: FeeTypeCode.atm,
    );
    expect(await spend(), before);
    expect(
      (await edb.db
              .customSelect('SELECT count(*) AS n FROM transactions')
              .get())
          .single
          .read<int>('n'),
      3,
    );
  });

  test(
    'mark as a fee: same amount, type set, verified; not for a fee',
    () async {
      final before = await spend();
      expect(await repo.markAsFee('p1', FeeTypeCode.card), isTrue);
      expect(await spend(), before);
      final row = (await txns.byId('p1'))!;
      expect(row.direction, 'fee');
      expect(row.feeType, 'card');
      expect(row.isUserVerified, 1);
      expect(await repo.markAsFee('p1', FeeTypeCode.fx), isFalse);
      final info = await repo.infoOf('p1');
      expect(info, isA<TxnIsFee>());
    },
  );

  test('mark and unmark publish TransactionsChanged', () async {
    final bus = DomainEventBus();
    final seen = <TransactionsChanged>[];
    final sub = bus.on<TransactionsChanged>().listen(seen.add);
    final r = FeesRepository(
      edb.db,
      nowMs: () => t0 + 1000,
      loadSchedule: () async => PaydaySchedule.single(25),
      events: bus,
    );
    expect(await r.markAsFee('p1', FeeTypeCode.card), isTrue);
    await pumpEventQueue();
    expect(seen, hasLength(1));
    expect(seen.single.accountIds, {'acc1'});
    expect(await r.unmarkFee('p1'), isTrue);
    await pumpEventQueue();
    expect(seen, hasLength(2));
    expect(await r.markAsFee('nope', FeeTypeCode.card), isFalse);
    await pumpEventQueue();
    expect(seen, hasLength(2));
    await sub.cancel();
  });

  test('mark and unmark leave the spend figures identical', () async {
    final before = await spend();
    expect(await repo.markAsFee('p1', FeeTypeCode.card), isTrue);
    expect(await spend(), before);
    expect(await repo.unmarkFee('p1'), isTrue);
    expect(await spend(), before);
  });

  group('refused: marking would change what the readers see', () {
    Future<void> refused(String id) async {
      final before = await spend();
      expect(await repo.canMarkAsFee(id), isFalse);
      expect(await repo.markAsFee(id, FeeTypeCode.card), isFalse);
      expect((await txns.byId(id))!.direction, 'expense');
      expect(await spend(), before);
    }

    test('a cash payment', () async {
      await AccountsDao(
        edb.db,
      ).insert(account('cash1', kind: 'cash', institution: null, last4: null));
      await edb.db
          .into(edb.db.categories)
          .insert(
            CategoriesCompanion.insert(
              id: 'sys:cash',
              nameAr: 'c',
              nameEn: 'c',
              icon: 'x',
              color: '#000000',
              bucket: 'wants',
              sort: 0,
            ),
          );
      await txns.insert(txn('w1', accountId: 'acc1', amountMinor: 50000));
      await txns.updateById(
        'w1',
        const TransactionsCompanion(categoryId: Value('sys:cash')),
      );
      await txns.insert(txn('c1', accountId: 'cash1', amountMinor: 30000));
      await refused('c1');
    });

    test('a cash withdrawal (sys:cash)', () async {
      await AccountsDao(
        edb.db,
      ).insert(account('cash1', kind: 'cash', institution: null, last4: null));
      await edb.db
          .into(edb.db.categories)
          .insert(
            CategoriesCompanion.insert(
              id: 'sys:cash',
              nameAr: 'c',
              nameEn: 'c',
              icon: 'x',
              color: '#000000',
              bucket: 'wants',
              sort: 0,
            ),
          );
      await txns.insert(txn('w1', accountId: 'acc1', amountMinor: 50000));
      await txns.updateById(
        'w1',
        const TransactionsCompanion(categoryId: Value('sys:cash')),
      );
      await txns.insert(txn('c1', accountId: 'cash1', amountMinor: 30000));
      await refused('w1');
      // The cover is intact: the payment is still covered by the withdrawal.
      final covered = await edb.db
          .customSelect(
            'WITH $cashCoverCte SELECT sum(covered) AS c FROM cash_cover',
          )
          .get();
      expect(covered.single.read<int>('c'), 30000);
    });

    test('a pending expense', () async {
      await txns.insert(txn('pe1', amountMinor: 700));
      await txns.updateById(
        'pe1',
        const TransactionsCompanion(status: Value('pending')),
      );
      await refused('pe1');
    });

    test('an internal row and a split expense', () async {
      await txns.insert(txn('i1', amountMinor: 700));
      await txns.updateById(
        'i1',
        const TransactionsCompanion(isInternal: Value(1)),
      );
      await refused('i1');
      await txns.insert(txn('s1', amountMinor: 900));
      await edb.db.customStatement(
        'INSERT INTO split_participants (id, expense_txn_id, name, '
        'share_minor, created_at) VALUES (\'sp1\', \'s1\', \'A\', 300, 0)',
      );
      await refused('s1');
    });
  });

  test('not a fee: the row is an expense again with the same amount', () async {
    final before = await spend();
    expect(await repo.unmarkFee('f1'), isTrue);
    final row = (await txns.byId('f1'))!;
    expect(row.direction, 'expense');
    expect(row.feeType, isNull);
    expect(row.amountMinor, 1500);
    expect(await spend(), before);
    expect(await repo.infoOf('f1'), isNull);
    expect(await repo.unmarkFee('f1'), isFalse);
  });

  test('retype a fee row and a note; both are the user\'s choice', () async {
    expect(await repo.setType('f1', FeeTypeCode.wallet), isTrue);
    expect((await txns.byId('f1'))!.feeType, 'wallet');
    expect((await txns.byId('f1'))!.isUserVerified, 1);
    expect(await repo.setType('p1', FeeTypeCode.card), isTrue);
    expect((await notes.byTxn('p1'))!.feeType, 'card');
    expect((await txns.byId('p1'))!.isUserVerified, 1);
    expect(await repo.setType('nope', FeeTypeCode.card), isFalse);
  });

  test('remove a note: the transaction stays, marked as the user\'s', () async {
    expect(await repo.removeNote('p1'), isTrue);
    expect(await notes.byTxn('p1'), isNull);
    expect((await txns.byId('p1'))!.isUserVerified, 1);
    expect(await repo.infoOf('p1'), isNull);
    expect(await repo.removeNote('p1'), isFalse);
  });

  test('a deleted transaction drops its fee from the radar', () async {
    await txns.softDelete('f1', at: t0);
    await txns.softDelete('p1', at: t0);
    expect(await repo.entries(egp, from, to), isEmpty);
  });

  // T-434 (FR-FEE-06): a fee counts under Fees; "Not a fee" puts back the
  // category the row had before the mark.
  group('the Fees category (T-434)', () {
    Future<void> category(String id, {bool archived = false}) => edb.db
        .into(edb.db.categories)
        .insert(
          CategoriesCompanion.insert(
            id: id,
            nameAr: id,
            nameEn: id,
            icon: 'x',
            color: '#000000',
            bucket: 'wants',
            isArchived: Value(archived ? 1 : 0),
            sort: 1,
          ),
        );

    Future<void> setCategory(String id, String? cat, String source) =>
        txns.updateById(
          id,
          TransactionsCompanion(
            categoryId: Value(cat),
            categorySource: Value(source),
          ),
        );

    Future<(String?, String, String?, String?)> cat(String id) async {
      final r = (await txns.byId(id))!;
      return (
        r.categoryId,
        r.categorySource,
        r.preFeeCategoryId,
        r.preFeeCategorySource,
      );
    }

    Future<Map<String, int>> byCategory() =>
        ChartRepository(edb.db)
            .categoryTotals(ChartPeriod(from, to), ChartFilter(currency: egp));

    setUp(() async {
      await category('sys:fees');
      await category('sys:food');
    });

    test('mark → Fees, old category kept; unmark → exactly the old one '
        '(negative proof: unmark restores)', () async {
      await setCategory('p1', 'sys:food', 'catalog');
      expect(await repo.markAsFee('p1', FeeTypeCode.card), isTrue);
      expect(await cat('p1'), ('sys:fees', 'user', 'sys:food', 'catalog'));
      expect(await repo.unmarkFee('p1'), isTrue);
      expect(await cat('p1'), ('sys:food', 'catalog', null, null));
      expect((await txns.byId('p1'))!.isUserVerified, 1);
    });

    test('an uncategorised row goes back to uncategorised', () async {
      expect(await cat('p1'), (null, 'none', null, null));
      expect(await repo.markAsFee('p1', FeeTypeCode.atm), isTrue);
      expect(await cat('p1'), ('sys:fees', 'user', null, 'none'));
      expect(await repo.unmarkFee('p1'), isTrue);
      expect(await cat('p1'), (null, 'none', null, null));
    });

    test('a category archived since the mark is still put back', () async {
      await category('cus:gym');
      await setCategory('p1', 'cus:gym', 'user');
      expect(await repo.markAsFee('p1', FeeTypeCode.card), isTrue);
      await edb.db.customUpdate(
        "UPDATE categories SET is_archived = 1 WHERE id = 'cus:gym'",
      );
      expect(await repo.unmarkFee('p1'), isTrue);
      expect(await cat('p1'), ('cus:gym', 'user', null, null));
    });

    test('a parser fee nobody marked becomes uncategorised', () async {
      await setCategory('f1', 'sys:fees', 'heuristic');
      expect(await repo.unmarkFee('f1'), isTrue);
      expect(await cat('f1'), (null, 'none', null, null));
    });

    test('a later move out of Fees wins over the kept category', () async {
      await setCategory('p1', 'sys:food', 'catalog');
      expect(await repo.markAsFee('p1', FeeTypeCode.card), isTrue);
      await category('cus:bank');
      await setCategory('p1', 'cus:bank', 'user');
      expect(await repo.unmarkFee('p1'), isTrue);
      expect(await cat('p1'), ('cus:bank', 'user', null, null));
    });

    test('a kept category that no longer exists → uncategorised', () async {
      await setCategory('p1', 'sys:food', 'catalog');
      expect(await repo.markAsFee('p1', FeeTypeCode.card), isTrue);
      // Only a broken file can lose a category: simulate it without FKs.
      await edb.db.customStatement('PRAGMA foreign_keys = OFF');
      await edb.db.customUpdate("DELETE FROM categories WHERE id = 'sys:food'");
      await edb.db.customStatement('PRAGMA foreign_keys = ON');
      expect(await repo.unmarkFee('p1'), isTrue);
      expect(await cat('p1'), (null, 'none', null, null));
    });

    test('mark again after unmark keeps the newest old category', () async {
      await setCategory('p1', 'sys:food', 'catalog');
      expect(await repo.markAsFee('p1', FeeTypeCode.card), isTrue);
      expect(await repo.unmarkFee('p1'), isTrue);
      expect(await repo.markAsFee('p1', FeeTypeCode.atm), isTrue);
      expect(await cat('p1'), ('sys:fees', 'user', 'sys:food', 'catalog'));
    });

    test('spend identical; category totals move to Fees and back '
        '(negative proof: spend unchanged)', () async {
      await setCategory('p1', 'sys:food', 'catalog');
      await setCategory('f1', 'sys:fees', 'heuristic');
      final spendBefore = await spend();
      final catsBefore = await byCategory();
      expect(catsBefore['sys:food'], 100500);
      expect(catsBefore['sys:fees'], 1500);

      expect(await repo.markAsFee('p1', FeeTypeCode.card), isTrue);
      expect(await spend(), spendBefore);
      final marked = await byCategory();
      expect(marked['sys:food'], isNull);
      expect(marked['sys:fees'], 1500 + 100500);

      expect(await repo.unmarkFee('p1'), isTrue);
      expect(await spend(), spendBefore);
      expect(await byCategory(), catsBefore);
    });
  });

  test('without a Fees category the mark leaves the category alone '
      '(T-434)', () async {
    expect(await repo.markAsFee('p1', FeeTypeCode.card), isTrue);
    final r = (await txns.byId('p1'))!;
    expect(
      (r.categoryId, r.categorySource, r.preFeeCategorySource),
      (null, 'none', null),
    );
    expect(r.direction, 'fee');
  });
}
