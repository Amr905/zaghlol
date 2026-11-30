// T-310 (D-98): linking across currencies is refused by the repository, and a
// USD account with a USD card keeps its own USD balance next to an EGP one.
// In-memory database, synthetic data.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart';
import 'package:zaghlol/core/db/daos/accounts_dao.dart';
import 'package:zaghlol/core/db/daos/settings_dao.dart';
import 'package:zaghlol/core/db/daos/transactions_dao.dart';
import 'package:zaghlol/features/accounts/data/drift_accounts_repository.dart';
import 'package:zaghlol/features/accounts/domain/account.dart';
import 'package:zaghlol/features/wealth/data/net_worth_repository.dart';
import 'package:zaghlol/features/wealth/data/prices_repository.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/financial_fixtures.dart';

final egp = Currency.of('EGP');
final usd = Currency.of('USD');
const int hour = 3600 * 1000;

void main() {
  late AppDatabase db;
  late AccountsDao dao;
  late DriftAccountsRepository repo;
  late NetWorthRepository worth;
  final clock = DateTime.fromMillisecondsSinceEpoch(
    t0 + 100 * hour,
    isUtc: true,
  );
  var ids = 0;

  setUp(() async {
    ids = 0;
    db = AppDatabase(NativeDatabase.memory(), validateSchema: false);
    dao = AccountsDao(db);
    repo = DriftAccountsRepository(
      dao,
      settings: SettingsDao(db),
      clock: () => clock,
      newId: () => 'id${ids++}',
    );
    worth = NetWorthRepository(
      db: db,
      prices: PricesRepository(db: db, clock: () => clock),
      clock: () => clock,
      newId: () => 'n${ids++}',
    );
    await dao.insert(account('egp-acc', kind: 'account', last4: null));
    await dao.insert(account('egp-card', last4: '1111'));
    await dao.insert(
      account('usd-acc', kind: 'account', last4: null, currency: 'USD'),
    );
    await dao.insert(account('usd-card', last4: '2222', currency: 'USD'));
    await dao.insert(
      account('wise', kind: 'multi_currency', institution: 'WISE', last4: null),
    );
  });
  tearDown(() => db.close());

  Future<String?> code(Future<Object?> f) async {
    try {
      await f;
      return null;
    } on AccountsException catch (e) {
      return e.code;
    }
  }

  test('a card is refused an account in another currency, both ways; '
      'nothing is linked or moved', () async {
    expect(
      await code(repo.linkCard(cardId: 'egp-card', accountId: 'usd-acc')),
      AccountsException.currencyMismatch,
    );
    expect(
      await code(repo.linkCard(cardId: 'usd-card', accountId: 'egp-acc')),
      AccountsException.currencyMismatch,
    );
    expect(await dao.cardsLinkedTo('usd-acc'), isEmpty);
    expect(await dao.cardsLinkedTo('egp-acc'), isEmpty);
  });

  test(
    'same currency links; a multi-currency account takes any card',
    () async {
      await repo.linkCard(cardId: 'usd-card', accountId: 'usd-acc');
      await repo.linkCard(cardId: 'egp-card', accountId: 'wise');
      expect((await dao.cardsLinkedTo('usd-acc')).single.id, 'usd-card');
      expect((await dao.cardsLinkedTo('wise')).single.id, 'egp-card');
    },
  );

  test('linkTargets marks the other-currency account', () async {
    final ts = await repo.linkTargets('egp-card');
    final byId = {for (final t in ts) t.account.id: t};
    expect(byId['usd-acc']!.currencyMismatch, isTrue);
    expect(byId['egp-acc']!.currencyMismatch, isFalse);
    expect(byId['wise']!.currencyMismatch, isFalse);
  });

  test('USD salary in, USD card spending out: the USD account balance moves, '
      'the EGP account does not', () async {
    await repo.linkCard(cardId: 'usd-card', accountId: 'usd-acc');
    await repo.recordBalance(
      accountId: 'usd-acc',
      asOf: DateTime.fromMillisecondsSinceEpoch(t0, isUtc: true),
      balance: Money(usd, 100000),
    );
    await repo.recordBalance(
      accountId: 'egp-acc',
      asOf: DateTime.fromMillisecondsSinceEpoch(t0, isUtc: true),
      balance: Money(egp, 5000000),
    );
    final tx = TransactionsDao(db);
    await tx.insert(
      txn(
        'sal',
        accountId: 'usd-acc',
        direction: 'income',
        amountMinor: 20000,
        currency: 'USD',
        occurredAt: t0 + hour,
      ),
    );
    await tx.insert(
      txn(
        'buy',
        accountId: 'usd-card',
        amountMinor: 3550,
        currency: 'USD',
        occurredAt: t0 + 2 * hour,
      ),
    );
    final lines = (await worth.breakdown(
      goldCurrency: egp,
      includeAssets: false,
    )).lines;
    int? of(String id, String cur) => [
      for (final l in lines)
        if (l.refId == id && l.unit == cur) l.amount?.minor,
    ].single;
    expect(of('usd-acc', 'USD'), 100000 + 20000 - 3550);
    expect(of('egp-acc', 'EGP'), 5000000);
    expect(lines.where((l) => l.refId == 'usd-card'), isEmpty);
  });
}
