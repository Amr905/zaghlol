// T-311 (D-99): the review actions on a real encrypted database. All data
// synthetic.

import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/daos/accounts_dao.dart';
import 'package:zaghlol/features/accounts/data/account_review_providers.dart';
import 'package:zaghlol/features/accounts/data/drift_accounts_repository.dart';
import 'package:zaghlol/features/accounts/domain/account.dart';
import 'package:zaghlol/features/accounts/domain/account_review.dart';
import 'package:zaghlol/features/transactions/domain/transaction.dart';
import 'package:zaghlol/features/transactions/domain/transaction_repository.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/financial_fixtures.dart';

final _egp = Currency.of('EGP');
final _usd = Currency.of('USD');

class _Txns implements TransactionRepository {
  _Txns(this.rows);
  final List<TransactionRecord> rows;

  @override
  Future<int> count({
    TransactionFilter filter = const TransactionFilter(),
    String? text,
  }) async => rows.length;

  @override
  Future<List<TransactionRecord>> query({
    TransactionFilter filter = const TransactionFilter(),
    String? text,
    PageRequest page = const PageRequest(),
  }) async => rows;

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('$i');
}

TransactionRecord _txn(String id, {Money? original, int day = 5}) =>
    TransactionRecord(
      id: id,
      accountId: 'a',
      source: TxnSource.sms,
      direction: TxnDirection.expense,
      status: TxnStatus.posted,
      amount: Money(_egp, 15000),
      originalAmount: original,
      occurredAt: DateTime.utc(2026, 12, day),
      occurredTzOffsetMin: 120,
      categorySource: CategorySource.heuristic,
      isUserVerified: false,
      isInternal: false,
      createdAt: DateTime.utc(2026, 12, day),
      updatedAt: DateTime.utc(2026, 12, day),
    );

void main() {
  late EncryptedDb edb;
  late AccountsDao dao;
  late DriftAccountsRepository repo;
  late Set<String> done;
  late DriftAccountReviewActions actions;
  var n = 0;

  DriftAccountReviewActions make(List<TransactionRecord> txns) =>
      DriftAccountReviewActions(
        accounts: repo,
        transactions: _Txns(txns),
        dao: dao,
        readDone: () async => done,
        writeDone: (v) async => done = v,
        clock: () => DateTime.utc(2026, 12, 2),
      );

  Future<Account> newAccount({
    String inst = 'cib',
    String last4 = '1111',
    AccountKind kind = AccountKind.debit,
    Currency? currency,
  }) async => (await repo.resolve(
    AccountHint(
      institutionCode: inst,
      last4: last4,
      currency: currency ?? _egp,
      label: 'Card $last4',
      kind: kind,
    ),
  )).account;

  setUp(() async {
    edb = await EncryptedDb.open();
    dao = AccountsDao(edb.db);
    n = 0;
    repo = DriftAccountsRepository(
      dao,
      clock: () => DateTime.utc(2026, 12, 1),
      newId: () => 'id-${n++}',
    );
    done = {};
    actions = make(const []);
  });

  tearDown(() => edb.close());

  test('facts: count, last date, foreign purchases on an EGP card', () async {
    final a = await newAccount();
    final f = await make([
      _txn('t1', original: Money(_usd, 1000), day: 9),
      _txn('t2'),
    ]).factsOf(a);
    expect(f.txnCount, 2);
    expect(f.lastAt, DateTime.utc(2026, 12, 9));
    expect(f.foreignCodes, {'USD'});
  });

  test('save renames, retypes and marks reviewed; nothing is linked', () async {
    final a = await newAccount();
    await actions.save(
      a,
      ReviewDecision(label: 'My CIB', kind: AccountKind.credit, currency: _egp),
    );
    final back = (await repo.byId(a.id))!;
    expect(back.label, 'My CIB');
    expect(back.kind, AccountKind.credit);
    expect(back.linkedAccountId, isNull);
    expect(done, {a.id});
  });

  test('a link is made only when the decision carries one', () async {
    final bank = await newAccount(last4: '2222', kind: AccountKind.account);
    final card = await newAccount();
    await actions.save(
      card,
      ReviewDecision(label: card.label, kind: card.kind, currency: _egp),
    );
    expect((await repo.byId(card.id))!.linkedAccountId, isNull);
    final card2 = await newAccount(last4: '3333');
    await actions.save(
      card2,
      ReviewDecision(
        label: card2.label,
        kind: card2.kind,
        currency: _egp,
        linkToId: bank.id,
      ),
    );
    expect((await repo.byId(card2.id))!.linkedAccountId, bank.id);
  });

  test('a currency change re-labels the account only', () async {
    final a = await newAccount();
    await actions.save(
      a,
      ReviewDecision(label: a.label, kind: a.kind, currency: _usd),
    );
    expect((await repo.byId(a.id))!.defaultCurrency, _usd);
  });

  test('a currency change is refused with a credit limit', () async {
    final a = await newAccount(kind: AccountKind.credit);
    await repo.update(a.id, AccountEdit(creditLimit: Money(_egp, 5000000)));
    final limited = (await repo.byId(a.id))!;
    expect(await actions.canChangeCurrency(limited), isFalse);
    await expectLater(
      actions.save(
        limited,
        ReviewDecision(label: a.label, kind: a.kind, currency: _usd),
      ),
      throwsA(isA<AccountsException>()),
    );
    expect((await repo.byId(a.id))!.defaultCurrency, _egp);
    expect(done, isEmpty);
  });

  test(
    'ignore hides (reversible), keeps it reviewed and deletes nothing',
    () async {
      final a = await newAccount();
      await actions.ignore(a);
      expect((await repo.byId(a.id))!.isHidden, isTrue);
      expect(done, {a.id});
      await actions.restore(a);
      final back = (await repo.byId(a.id))!;
      expect(back.isHidden, isFalse);
      expect(done, {a.id}, reason: 'stays reviewed, no second prompt');
      expect(
        pendingReview([back], done, since: DateTime.utc(2026, 1, 1)),
        isEmpty,
      );
    },
  );

  test('done ids of accounts that no longer exist are pruned', () async {
    done = {'gone'};
    final a = await newAccount();
    await actions.ignore(a);
    expect(done, {a.id});
  });
}
