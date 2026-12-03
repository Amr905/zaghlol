// T-378: the review flow with the real actions and the real settings codec:
// ingestion-shaped ids (ULID) and odd `inst:` ids move through all 11
// steps, and a failed "reviewed" mark never traps the user. Synthetic data.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/daos/accounts_dao.dart';
import 'package:zaghlol/core/settings/setting_key.dart';
import 'package:zaghlol/core/settings/settings_keys.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations.dart';
import 'package:zaghlol/features/accounts/data/account_review_providers.dart';
import 'package:zaghlol/features/accounts/domain/account.dart';
import 'package:zaghlol/features/accounts/domain/accounts_repository.dart';
import 'package:zaghlol/features/accounts/presentation/review/account_review_screen.dart';
import 'package:zaghlol/features/transactions/domain/transaction.dart';
import 'package:zaghlol/features/transactions/domain/transaction_repository.dart';
import 'package:zaghlol/ingestion/ulid.dart';

import 'review_host.dart';

class _Accounts implements AccountsRepository {
  _Accounts(this.items);
  final List<Account> items;

  @override
  Future<List<Account>> list({bool includeHidden = false}) async => items;

  @override
  Future<List<Account>> cardsLinkedTo(String accountId) async => const [];

  @override
  Future<Account> update(String id, AccountEdit edit) async =>
      items.firstWhere((a) => a.id == id);

  @override
  Future<Account> setHidden(String id, {required bool hidden}) async =>
      items.firstWhere((a) => a.id == id);

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('$i');
}

class _Txns implements TransactionRepository {
  @override
  Future<int> count({
    TransactionFilter filter = const TransactionFilter(),
    String? text,
  }) async => 0;

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('$i');
}

/// Never touched: no step here re-labels a currency.
class _Dao implements AccountsDao {
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('$i');
}

final _ulids = UlidGenerator();

/// 11 accounts as the PO's phone holds them: ULID cards from the SMS import
/// (the HSBC credit card first), a UUID card and `inst:` bank accounts.
final List<Account> eleven = [
  account(
    _ulids.next(),
    label: 'بنك إتش إس بي سي مصر',
    inst: 'hsbc',
    last4: '9375',
    kind: AccountKind.credit,
  ),
  for (final l4 in ['1111', '2222', '3333', '4444', '5555'])
    account(_ulids.next(), label: 'CIB', last4: l4),
  account('0a1b2c3d-1111-4222-8333-444455556666', last4: '6666'),
  account('inst:nbe', label: 'NBE', last4: null, kind: AccountKind.account),
  account(
    'inst:com.example.egypt.retailbanking.mobile.app.notify',
    label: 'Bank',
    last4: null,
    kind: AccountKind.account,
  ),
  account('inst:a,b%2C=c', label: 'Bank', last4: null),
  account('inst:🏦💳', label: 'Bank', last4: null),
];

void main() {
  Future<void> open(WidgetTester t, AccountReviewActions actions) async {
    await t.binding.setSurfaceSize(const Size(390, 900));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      host(const AccountReviewScreen(), actions: actions, items: eleven),
    );
    await t.pumpAndSettle();
  }

  Future<void> next(WidgetTester t) async {
    final f = find.byKey(const ValueKey('review-next'));
    await t.ensureVisible(f);
    await t.tap(f);
    await t.pumpAndSettle();
  }

  testWidgets('11 steps: save -> next item every time, each remembered', (
    t,
  ) async {
    String? stored;
    final session = <String>{};
    final actions = DriftAccountReviewActions(
      accounts: _Accounts(eleven),
      transactions: _Txns(),
      dao: _Dao(),
      // The real codec, as SettingsRepository stores it.
      readDone: () async => Settings.accountReviewDone.parse(stored),
      writeDone: (v) async => stored = Settings.accountReviewDone.format(v),
      clock: () => DateTime.utc(2026, 12, 3),
      onRememberFailed: session.add,
    );
    await open(t, actions);
    for (var i = 0; i < eleven.length; i++) {
      expect(find.text('${i + 1} of 11'), findsOneWidget);
      expect(find.byKey(ValueKey('review-step-${eleven[i].id}')), findsOne);
      await next(t);
      expect(find.byKey(const ValueKey('review-save-error')), findsNothing);
      expect(Settings.accountReviewDone.parse(stored), {
        for (final a in eleven.take(i + 1)) a.id,
      }, reason: 'step ${i + 1}');
    }
    expect(find.byKey(const ValueKey('review-done')), findsOneWidget);
    expect(session, isEmpty);
  });

  testWidgets('a failing remember write still moves to the next item', (
    t,
  ) async {
    final session = <String>{};
    final actions = DriftAccountReviewActions(
      accounts: _Accounts(eleven),
      transactions: _Txns(),
      dao: _Dao(),
      readDone: () async => const <String>{},
      writeDone: (_) async =>
          throw SettingsException(SettingsException.invalidValue),
      clock: () => DateTime.utc(2026, 12, 3),
      onRememberFailed: session.add,
    );
    await open(t, actions);
    await next(t);
    expect(find.text('2 of 11'), findsOneWidget);
    expect(find.byKey(const ValueKey('review-save-error')), findsNothing);
    expect(session, {eleven.first.id});
    // "Not mine" too.
    final notMine = find.byKey(const ValueKey('review-not-mine'));
    await t.ensureVisible(notMine);
    await t.tap(notMine);
    await t.pumpAndSettle();
    expect(find.text('3 of 11'), findsOneWidget);
    final l = AppLocalizations.of(t.element(find.byType(Scaffold).first));
    expect(find.text(l.accountReviewSaveFailed), findsNothing);
  });
}
