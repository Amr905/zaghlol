// T-401 (FU-523): the S-12 "Mark as a fee" menu entry, and the offset-linked
// refusal, on a real encrypted database. Synthetic data only.
//
//  - widget: the "More" menu offers the entry only when the expense is
//    markable and has no fee yet; picking a type calls the repository.
//  - data: an expense with an offset link (refund / reimbursement), on
//    either side of the link, is refused and nothing changes.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show AsyncData;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/daos/fee_notes_dao.dart' show FeeTypeCode;
import 'package:zaghlol/core/db/daos/accounts_dao.dart';
import 'package:zaghlol/core/db/daos/transactions_dao.dart';
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/features/fees/data/fees_providers.dart';
import 'package:zaghlol/features/fees/data/fees_repository.dart';
import 'package:zaghlol/features/fees/domain/fees_models.dart';
import 'package:zaghlol/features/transactions/data/transaction_detail_reader.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../core/db/financial_fixtures.dart';
import '../transactions/presentation/detail_edit_harness.dart';
import '../transactions/presentation/list/list_harness.dart';
import 'fees_ui_support.dart';

void main() {
  setUpAll(initDateFormatting);

  group('S-12 "More" menu', () {
    Future<void> openMenu(
      WidgetTester tester, {
      required bool markable,
      TxnFeeInfo? info,
      FakeFeesRepo? repo,
      Locale locale = const Locale('en'),
      double scale = 1.0,
    }) async {
      await pumpDetail(
        tester,
        Harness(FakeRepo([txnRec('a')])),
        detail: AsyncData(detailOf(txnRec('a'))),
        locale: locale,
        textScale: scale,
        overrides: [
          feeMarkableProvider.overrideWith((ref, id) async => markable),
          txnFeeInfoProvider.overrideWith((ref, id) async => info),
          feesRepositoryProvider.overrideWith(
            (ref) async => repo ?? FakeFeesRepo(),
          ),
        ],
      );
      await tester.tap(find.byTooltip(l10n(tester).commonActionMoreA11y));
      await tester.pumpAndSettle();
    }

    for (final locale in const [en, ar]) {
      final lang = locale.languageCode;

      testWidgets('markable expense: entry shown at 130% text, picks a type, '
          'marks ($lang)', (tester) async {
        final repo = FakeFeesRepo();
        await openMenu(
          tester,
          markable: true,
          repo: repo,
          locale: locale,
          scale: 1.3,
        );
        final l = l10n(tester);
        final entry = find.text(l.transactionsDetailFeeMark);
        expect(entry, findsOneWidget);
        expect(find.text(l.commonActionDelete), findsOneWidget);
        // The menu row is a 48 dp target.
        final row = find.ancestor(of: entry, matching: find.byType(InkWell));
        expect(tester.getSize(row.first).height, greaterThanOrEqualTo(48));
        await tester.tap(entry);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('fee-type-card')));
        await tester.pumpAndSettle();
        expect(repo.calls, ['mark:a:card']);
        expect(tester.takeException(), isNull);
      });

      testWidgets('not markable (offset-linked, cash, pending...): no entry '
          '($lang)', (tester) async {
        await openMenu(tester, markable: false, locale: locale);
        final l = l10n(tester);
        expect(find.text(l.transactionsDetailFeeMark), findsNothing);
        expect(find.text(l.commonActionDelete), findsOneWidget);
      });

      testWidgets('already has a fee note: no entry ($lang)', (tester) async {
        await openMenu(
          tester,
          markable: true,
          info: TxnHasFeeNote(FeeTypeCode.atm, Money(Currency.of('EGP'), 500)),
          locale: locale,
        );
        expect(find.text(l10n(tester).transactionsDetailFeeMark), findsNothing);
      });
    }
  });

  group('offset-linked refusal (real database)', () {
    late EncryptedDb edb;
    late TransactionsDao txns;
    late FeesRepository repo;
    final egp = Currency.of('EGP');

    setUp(() async {
      edb = await EncryptedDb.open(background: false);
      txns = TransactionsDao(edb.db);
      repo = FeesRepository(edb.db, nowMs: () => t0 + 1000);
      await AccountsDao(edb.db).insert(account('acc1'));
      await txns.insert(txn('p1', amountMinor: 100000, merchant: 'SHOP'));
      await txns.insert(txn('p2', amountMinor: 50000, merchant: 'SHOP2'));
      await txns.insert(
        txn('r1', direction: 'income', amountMinor: 20000, merchant: 'SHOP'),
      );
    });
    tearDown(() => edb.close());

    Future<void> link(String expense, String source, String kind) =>
        edb.db.customStatement(
          'INSERT INTO offset_links (id, kind, expense_txn_id, source_txn_id, '
          'amount_minor, created_at) VALUES (?, ?, ?, ?, 20000, 0)',
          ['l-$expense-$source', kind, expense, source],
        );

    Future<int> spendOf(String id) async => (await txns.byId(id))!.amountMinor;

    test('control: a plain expense can be marked', () async {
      expect(await repo.canMarkAsFee('p2'), isTrue);
    });

    test('a refunded expense is refused and unchanged', () async {
      await link('p1', 'r1', 'refund');
      expect(await repo.canMarkAsFee('p1'), isFalse);
      expect(await repo.markAsFee('p1', FeeTypeCode.card), isFalse);
      final row = (await txns.byId('p1'))!;
      expect(row.direction, 'expense');
      expect(row.feeType, isNull);
      expect(row.isUserVerified, 0);
      expect(await spendOf('p1'), 100000);
    });

    test(
      'an expense that is the source of a reimbursement is refused too',
      () async {
        await link('p1', 'p2', 'reimbursement');
        expect(await repo.canMarkAsFee('p2'), isFalse);
        expect(await repo.markAsFee('p2', FeeTypeCode.card), isFalse);
        expect((await txns.byId('p2'))!.direction, 'expense');
      },
    );

    test('once the link is gone the expense can be marked again', () async {
      await link('p1', 'r1', 'refund');
      expect(await repo.markAsFee('p1', FeeTypeCode.card), isFalse);
      await edb.db.customStatement('DELETE FROM offset_links');
      expect(await repo.markAsFee('p1', FeeTypeCode.card), isTrue);
      expect((await txns.byId('p1'))!.direction, 'fee');
      expect(egp.code, 'EGP');
    });
  });
}
