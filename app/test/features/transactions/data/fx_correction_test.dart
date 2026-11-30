// T-309 (D-97): the user's own conversion of an estimated foreign purchase:
// «عندي المبلغ بالجنيه» (billed amount) and «غيّر السعر» (rate). Both make
// the amount exact with rate source `user`. All data synthetic.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/daos/accounts_dao.dart';
import 'package:zaghlol/core/db/daos/review_items_dao.dart';
import 'package:zaghlol/core/db/daos/transactions_dao.dart';
import 'package:zaghlol/features/transactions/data/drift_transaction_repository.dart';
import 'package:zaghlol/features/transactions/domain/transaction.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/financial_fixtures.dart';

final Currency egp = Currency.of('EGP');
final Currency usd = Currency.of('USD');
final Currency gbp = Currency.of('GBP');

Future<String?> txnCode(Future<Object?> f) async {
  try {
    await f;
    return null;
  } on TransactionsException catch (e) {
    return e.code;
  }
}

void main() {
  late EncryptedDb edb;
  late DriftTransactionRepository repo;

  setUp(() async {
    edb = await EncryptedDb.open();
    final dao = TransactionsDao(edb.db);
    repo = DriftTransactionRepository(
      dao,
      clock: () => DateTime.fromMillisecondsSinceEpoch(t0 + 1000, isUtc: true),
      newId: () => 'gen',
    );
    await AccountsDao(edb.db).insert(account('acc1'));
    // An estimate: USD 31.00 at 50.00 = EGP 1,550.00 (≈).
    await dao.insert(
      txn('est', amountMinor: 155000).copyWith(
        originalAmountMinor: const Value(3100),
        originalCurrency: const Value('USD'),
        amountEstimated: const Value(1),
        fxRateE9: const Value(50000000000),
        fxRateSource: const Value('daily'),
      ),
    );
    await dao.insert(txn('plain', amountMinor: 9900));
    // Kept in USD on the EGP card because no rate was known.
    await dao.insert(txn('kept', amountMinor: 3100, currency: 'USD'));
  });
  tearDown(() => edb.close());

  test('the record carries the estimate, rate and source', () async {
    final t = (await repo.byId('est'))!;
    expect(t.amountEstimated, isTrue);
    expect(t.fxRateE9, 50000000000);
    expect(t.fxRateSource, FxRateSource.daily);
    expect(t.originalAmount, Money(usd, 3100));
  });

  test('«عندي المبلغ بالجنيه»: the typed EGP amount is exact, source user, '
      'the implied rate', () async {
    final t = await repo.edit(
      'est',
      TransactionEdit(fx: FxBilledAmount(Money(egp, 156000))),
    );
    expect(t.amount, Money(egp, 156000));
    expect(t.amountEstimated, isFalse);
    expect(t.fxRateSource, FxRateSource.user);
    expect(t.fxRateE9, 50322580645);
    expect(t.originalAmount, Money(usd, 3100));
    expect(t.isUserVerified, isTrue);
  });

  test('«غيّر السعر»: the amount is recomputed at the typed rate', () async {
    final t = await repo.edit(
      'est',
      const TransactionEdit(fx: FxUserRate(49750000000)),
    );
    // 31.00 × 49.75 = 1,542.25.
    expect(t.amount, Money(egp, 154225));
    expect(t.amountEstimated, isFalse);
    expect(t.fxRateE9, 49750000000);
    expect(t.fxRateSource, FxRateSource.user);
  });

  test('a plain amount edit of an estimate also ends the ≈', () async {
    final t = await repo.edit(
      'est',
      TransactionEdit(amount: Money(egp, 155500)),
    );
    expect(t.amountEstimated, isFalse);
    expect(t.fxRateSource, FxRateSource.user);
  });

  test('a row kept in USD (no rate): the typed EGP amount becomes the '
      'amount and the USD the original', () async {
    final t = await repo.edit(
      'kept',
      TransactionEdit(fx: FxBilledAmount(Money(egp, 155000))),
    );
    expect(t.amount, Money(egp, 155000));
    expect(t.originalAmount, Money(usd, 3100));
    expect(t.fxRateE9, 50000000000);
    expect(t.fxRateSource, FxRateSource.user);
    expect(t.amountEstimated, isFalse);
  });

  test('refused: no foreign original, the wrong currency, zero', () async {
    expect(
      await txnCode(
        repo.edit('plain', TransactionEdit(fx: FxBilledAmount(Money(egp, 1)))),
      ),
      TransactionsException.invalid,
    );
    expect(
      await txnCode(
        repo.edit('est', TransactionEdit(fx: FxBilledAmount(Money(usd, 1)))),
      ),
      TransactionsException.invalid,
    );
    expect(
      await txnCode(
        repo.edit('est', TransactionEdit(fx: FxBilledAmount(Money(egp, 0)))),
      ),
      TransactionsException.invalid,
    );
    // Nothing changed.
    final t = (await repo.byId('est'))!;
    expect(t.amountEstimated, isTrue);
    expect(t.amount, Money(egp, 155000));
  });

  group('FU-418', () {
    Future<void> openItem() => ReviewItemsDao(edb.db).insert(
      id: 'rv1',
      kind: ReviewKind.lowConfidence,
      txnId: 'kept',
      payload: {'reason': ReviewReason.fxRateMissing, 'currency': 'EGP'},
      createdAt: t0,
    );

    test('«عندي المبلغ بالجنيه» on a kept row resolves its open '
        'fxRateMissing item in the same edit', () async {
      await openItem();
      await repo.edit(
        'kept',
        TransactionEdit(fx: FxBilledAmount(Money(egp, 155000))),
      );
      final item = (await ReviewItemsDao(edb.db).byId('rv1'))!;
      expect(item.resolvedAt, t0 + 1000);
      expect(item.resolution, ReviewReason.fxRateMissingUserResolution);
    });

    test('a typed amount not in the account\'s currency is refused and the '
        'item stays open', () async {
      await openItem();
      expect(
        await txnCode(
          repo.edit(
            'kept',
            TransactionEdit(fx: FxBilledAmount(Money(gbp, 2500))),
          ),
        ),
        TransactionsException.invalid,
      );
      final t = (await repo.byId('kept'))!;
      expect(t.amount, Money(usd, 3100));
      expect(t.originalAmount, isNull);
      expect((await ReviewItemsDao(edb.db).byId('rv1'))!.resolvedAt, isNull);
    });

    test('a plain EGP edit of an estimate stored in USD (original EGP 200, '
        'the M1 state) on the EGP account ends the ≈: EGP, exact, nothing '
        'converted any more', () async {
      await TransactionsDao(edb.db).insert(
        txn('m1', amountMinor: 400, currency: 'USD').copyWith(
          originalAmountMinor: const Value(20000),
          originalCurrency: const Value('EGP'),
          amountEstimated: const Value(1),
          fxRateE9: const Value(20000000),
          fxRateSource: const Value('daily'),
        ),
      );
      final t = await repo.edit(
        'm1',
        TransactionEdit(amount: Money(egp, 20000)),
      );
      expect(t.amount, Money(egp, 20000));
      expect(t.amountEstimated, isFalse);
      expect(t.originalAmount, isNull);
      expect(t.fxRateE9, isNull);
      expect(t.fxRateSource, isNull);
    });

    test(
      'a plain EGP edit of an estimate stored in USD with a GBP original '
      'is the user\'s billed amount: exact, source user, implied rate',
      () async {
        await TransactionsDao(edb.db).insert(
          txn('g1', amountMinor: 3100, currency: 'USD').copyWith(
            originalAmountMinor: const Value(2500),
            originalCurrency: const Value('GBP'),
            amountEstimated: const Value(1),
            fxRateE9: const Value(1240000000),
            fxRateSource: const Value('daily'),
          ),
        );
        final t = await repo.edit(
          'g1',
          TransactionEdit(amount: Money(egp, 162500)),
        );
        expect(t.amount, Money(egp, 162500));
        expect(t.amountEstimated, isFalse);
        expect(t.originalAmount, Money(gbp, 2500));
        expect(t.fxRateSource, FxRateSource.user);
        expect(t.fxRateE9, 65000000000); // 1,625.00 / 25.00
      },
    );
  });
}
