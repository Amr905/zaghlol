// T-312: the review actions on real-shaped data: ids from the real
// generator, the real settings codec, registry-style Arabic labels.
// T-378: ingestion's generator is the ULID one (cards found by the SMS
// import), which T-312 missed. All data synthetic.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart' show AccountsCompanion;
import 'package:zaghlol/core/db/daos/accounts_dao.dart';
import 'package:zaghlol/core/db/daos/settings_dao.dart';
import 'package:zaghlol/core/settings/setting_key.dart';
import 'package:zaghlol/core/settings/settings_keys.dart';
import 'package:zaghlol/core/settings/settings_repository.dart';
import 'package:zaghlol/features/accounts/data/account_review_providers.dart';
import 'package:zaghlol/features/accounts/data/drift_accounts_repository.dart';
import 'package:zaghlol/features/accounts/domain/account.dart';
import 'package:zaghlol/features/accounts/domain/account_review.dart';
import 'package:zaghlol/features/transactions/domain/transaction.dart';
import 'package:zaghlol/features/transactions/domain/transaction_repository.dart';
import 'package:zaghlol/ingestion/ulid.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/financial_fixtures.dart';

final _egp = Currency.of('EGP');
final _usd = Currency.of('USD');

class _NoTxns implements TransactionRepository {
  @override
  Future<int> count({
    TransactionFilter filter = const TransactionFilter(),
    String? text,
  }) async => 0;

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('$i');
}

void main() {
  late EncryptedDb edb;
  late DriftAccountsRepository repo;
  late SettingsRepository settings;
  late DriftAccountReviewActions actions;

  setUp(() async {
    edb = await EncryptedDb.open();
    final dao = AccountsDao(edb.db);
    repo = DriftAccountsRepository(dao);
    settings = SettingsRepository(SettingsDao(edb.db));
    actions = DriftAccountReviewActions(
      accounts: repo,
      transactions: _NoTxns(),
      dao: dao,
      readDone: () => settings.get(Settings.accountReviewDone),
      writeDone: (v) => settings.set(Settings.accountReviewDone, v),
      clock: () => DateTime.utc(2026, 12, 2),
    );
  });
  tearDown(() => edb.close());

  Future<Account> seed({
    required String inst,
    required String label,
    String? last4,
    AccountKind? kind,
    Currency? currency,
  }) async => (await repo.resolve(
    AccountHint(
      institutionCode: inst,
      last4: last4,
      currency: currency ?? _egp,
      label: label,
      kind: kind,
    ),
  )).account;

  test('bank account inst:<code>, Arabic label', () async {
    final a = await seed(inst: 'nbe', label: 'البنك الأهلي المصري');
    expect(a.id, 'inst:nbe');
    await actions.save(
      a,
      ReviewDecision(label: a.label, kind: a.kind, currency: a.defaultCurrency),
    );
  });

  test('debit card uuid id, Arabic label', () async {
    final a = await seed(
      inst: 'cib',
      label: 'البنك التجاري الدولي',
      last4: '4321',
      kind: AccountKind.debit,
    );
    await actions.save(
      a,
      ReviewDecision(label: a.label, kind: a.kind, currency: a.defaultCurrency),
    );
  });

  test('long Arabic label, rename with bullets', () async {
    final a = await seed(
      inst: 'souhoola',
      label: 'سهولة / شهري / أمان / فرصة',
      last4: '0912',
    );
    await actions.save(
      a,
      ReviewDecision(
        label: 'سهولة / شهري / أمان / فرصة •• 0912',
        kind: a.kind,
        currency: a.defaultCurrency,
      ),
    );
  });

  test('bank account -> credit retype, USD relabel', () async {
    final a = await seed(inst: 'hsbc', label: 'HSBC', last4: '0912');
    await actions.save(
      a,
      ReviewDecision(label: a.label, kind: AccountKind.credit, currency: _usd),
    );
  });

  test('not mine with linked cards', () async {
    final bank = await seed(inst: 'nbe', label: 'البنك الأهلي المصري');
    final card = await seed(
      inst: 'nbe',
      label: 'البنك الأهلي المصري',
      last4: '4321',
      kind: AccountKind.debit,
    );
    await repo.linkCard(cardId: card.id, accountId: bank.id);
    await actions.ignore(bank);
  });

  // Root cause (T-312): the reviewed-ids setting only accepted
  // `inst:[A-Za-z0-9_]{2,32}`, so an account created from a sender-derived
  // code (CIB-EG, bank.misr, one letter, Arabic, a comma) could never be
  // marked reviewed: save and "not mine" threw SettingsException, which the
  // screen showed as the generic failure.
  for (final code in ['CIB-EG', 'bank.misr', 'x', 'بنك', 'a,b', '100%']) {
    test('sender-derived institution code "$code" saves and ignores', () async {
      final a = await seed(inst: code, label: 'Some bank');
      await actions.save(
        a,
        ReviewDecision(label: a.label, kind: a.kind, currency: _egp),
      );
      expect(await settings.get(Settings.accountReviewDone), {a.id});
      final b = await seed(inst: code, label: 'Some bank', last4: '5555');
      await actions.ignore(b);
      expect(await settings.get(Settings.accountReviewDone), {a.id, b.id});
      expect((await repo.byId(b.id))!.isHidden, isTrue);
    });
  }

  test('credit card with a limit saves; its currency stays locked', () async {
    final a = await seed(
      inst: 'cib',
      label: 'CIB ••4321',
      last4: '4321',
      kind: AccountKind.credit,
    );
    await repo.update(a.id, AccountEdit(creditLimit: Money(_egp, 5000000)));
    final limited = (await repo.byId(a.id))!;
    await actions.save(
      limited,
      ReviewDecision(
        label: 'My card',
        kind: AccountKind.credit,
        currency: _egp,
      ),
    );
    expect((await repo.byId(a.id))!.label, 'My card');
    await expectLater(
      actions.save(
        limited,
        ReviewDecision(
          label: 'My card',
          kind: AccountKind.credit,
          currency: _usd,
        ),
      ),
      throwsA(
        isA<AccountsException>().having(
          (e) => e.code,
          'code',
          AccountsException.invalid,
        ),
      ),
    );
  });

  test('a USD account saves', () async {
    final a = await seed(
      inst: 'hsbc',
      label: 'HSBC ••0912',
      last4: '0912',
      currency: _usd,
    );
    await actions.save(
      a,
      ReviewDecision(label: 'HSBC USD', kind: a.kind, currency: _usd),
    );
    expect((await repo.byId(a.id))!.defaultCurrency, _usd);
  });

  test('a linked debit card saves with its account', () async {
    final bank = await seed(inst: 'nbe', label: 'NBE');
    final card = await seed(
      inst: 'nbe',
      label: 'NBE ••4321',
      last4: '4321',
      kind: AccountKind.debit,
    );
    await actions.save(
      card,
      ReviewDecision(
        label: card.label,
        kind: card.kind,
        currency: _egp,
        linkToId: bank.id,
      ),
    );
    expect((await repo.byId(card.id))!.linkedAccountId, bank.id);
  });

  test('the done codec round-trips ids with commas and percent signs', () {
    const ids = {'inst:a,b', 'inst:100%', 'inst:nbe', 'inst:2%2C'};
    final text = Settings.accountReviewDone.format(ids);
    expect(Settings.accountReviewDone.parse(text), ids);
    expect(text.split(',').length, ids.length);
  });

  group('T-378: ingestion ids (ULID) and any stored id shape', () {
    late DriftAccountsRepository ingestRepo;
    setUp(() {
      // The generator capture_providers / ingestion_runner pass in.
      ingestRepo = DriftAccountsRepository(
        AccountsDao(edb.db),
        newId: UlidGenerator().next,
      );
    });

    // Root cause (T-378): before the fix this threw SETTING_INVALID_VALUE
    // (the PO's «اتحفظ، بس معرفتش أفتكر إنك راجعته»), because a ULID is
    // neither a v4 UUID nor `inst:`.
    test('HSBC credit card found by ingestion (ULID id) saves', () async {
      final a = (await ingestRepo.resolve(
        AccountHint(
          institutionCode: 'hsbc',
          last4: '9375',
          currency: _egp,
          label: 'بنك إتش إس بي سي مصر',
          kind: AccountKind.credit,
        ),
      )).account;
      expect(a.id, matches(ulidPattern));
      await actions.save(
        a,
        ReviewDecision(
          label: 'HSBC ••9375',
          kind: AccountKind.credit,
          currency: _egp,
        ),
      );
      expect(await settings.get(Settings.accountReviewDone), {a.id});
      expect(pendingReview(await repo.list(), {a.id}), isEmpty);
    });

    test('11 mixed accounts: save -> next, every step remembered', () async {
      final dao = AccountsDao(edb.db);
      final ids = <String>[];
      // Five ULID cards as ingestion makes them.
      for (final last4 in ['9375', '1111', '2222', '3333', '4444']) {
        ids.add(
          (await ingestRepo.resolve(
            AccountHint(
              institutionCode: 'hsbc',
              last4: last4,
              currency: _egp,
              label: 'HSBC',
              kind: AccountKind.credit,
            ),
          )).account.id,
        );
      }
      // A UUID card and an inst: bank account through the UI generator.
      ids.add((await seed(inst: 'cib', label: 'CIB', last4: '5555')).id);
      ids.add((await seed(inst: 'بنك مصر', label: 'بنك مصر')).id);
      // Shapes an older build or another path could have stored.
      const odd = [
        'inst:com.example.egypt.retailbanking.mobile.app.notify',
        'inst:a,b%2C=c%25',
        'inst:🏦💳',
        'inst:البنك الأهلي المصري - خدمة الرسائل القصيرة للعملاء',
      ];
      for (final id in odd) {
        await dao.insert(
          AccountsCompanion.insert(
            id: id,
            institutionCode: const Value('x'),
            kind: AccountKind.account.code,
            label: 'Bank',
            defaultCurrency: 'EGP',
            createdAt: 0,
            updatedAt: 0,
          ),
        );
        ids.add(id);
      }
      expect(ids, hasLength(11));
      final all = {for (final a in await repo.list()) a.id: a};
      final reviewed = <String>{};
      for (var i = 0; i < ids.length; i++) {
        final a = all[ids[i]]!;
        await actions.save(
          a,
          ReviewDecision(
            label: a.label,
            kind: a.kind,
            currency: a.defaultCurrency,
          ),
        );
        reviewed.add(a.id);
        final done = await settings.get(Settings.accountReviewDone);
        expect(done, reviewed, reason: 'step ${i + 1}');
        expect(
          pendingReview(await repo.list(), done),
          hasLength(ids.length - i - 1),
          reason: 'step ${i + 1}',
        );
      }
    });

    test('an old stored value keeps its ids after the next save', () async {
      final old = await seed(inst: 'cib', label: 'CIB');
      final dao = SettingsDao(edb.db);
      await dao.write(Settings.accountReviewDone.name, old.id, at: 0);
      final card = (await ingestRepo.resolve(
        AccountHint(
          institutionCode: 'nbe',
          last4: '4321',
          currency: _egp,
          label: 'NBE',
        ),
      )).account;
      await actions.ignore(card);
      expect(await settings.get(Settings.accountReviewDone), {old.id, card.id});
    });

    test('a failed remember keeps the step: session fallback', () async {
      final session = <String>{};
      final failing = DriftAccountReviewActions(
        accounts: repo,
        transactions: _NoTxns(),
        dao: AccountsDao(edb.db),
        readDone: () => settings.get(Settings.accountReviewDone),
        writeDone: (_) async =>
            throw SettingsException(SettingsException.invalidValue),
        clock: () => DateTime.utc(2026, 12, 3),
        onRememberFailed: session.add,
      );
      final a = await seed(inst: 'cib', label: 'CIB', last4: '7777');
      await failing.save(
        a,
        ReviewDecision(label: 'Mine', kind: a.kind, currency: _egp),
      );
      expect((await repo.byId(a.id))!.label, 'Mine');
      expect(session, {a.id});
    });

    test('without a session store the failure still surfaces', () async {
      final failing = DriftAccountReviewActions(
        accounts: repo,
        transactions: _NoTxns(),
        dao: AccountsDao(edb.db),
        readDone: () async => <String>{},
        writeDone: (_) async =>
            throw SettingsException(SettingsException.invalidValue),
        clock: () => DateTime.utc(2026, 12, 3),
      );
      final a = await seed(inst: 'cib', label: 'CIB', last4: '8888');
      await expectLater(failing.ignore(a), throwsA(isA<SettingsException>()));
    });
  });
}
