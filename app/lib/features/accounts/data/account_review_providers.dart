// ignore_for_file: prefer_initializing_formals
// T-311 (D-99): providers and actions behind the one-by-one review after the
// SMS import. The screens only see [AccountReviewActions]; this file is the
// one place that touches the accounts repository, the transactions
// repository, the accounts DAO and the settings. Nothing here logs; labels,
// last-4 digits and amounts are financial data.

import 'package:drift/drift.dart' show TableUpdateQuery, Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/app_database_providers.dart';
import '../../../core/db/daos/accounts_dao.dart';
import '../../../core/db/app_database.dart' show AccountsCompanion;
import '../../../core/db/db_errors.dart' show DbWriteException;
import '../../../core/settings/setting_key.dart' show SettingsException;
import '../../../core/settings/settings_keys.dart';
import '../../../core/settings/settings_providers.dart';
import '../../capture/application/capture_providers.dart'
    show captureRegistryLoaderProvider;
import '../../transactions/data/transactions_providers.dart';
import '../../transactions/domain/transaction.dart';
import '../../transactions/domain/transaction_repository.dart';
import '../domain/account.dart';
import '../domain/account_review.dart';
import '../domain/accounts_repository.dart';
import 'accounts_providers.dart';

/// What the review screens may do. Faked in widget tests.
abstract interface class AccountReviewActions {
  /// Transaction count, last date and foreign purchases of [account].
  Future<ReviewFacts> factsOf(Account account);

  /// The accounts [card] could be linked to if it were [kind] in [currency],
  /// best first. Never links anything.
  Future<List<LinkTarget>> linkCandidates(
    Account card,
    AccountKind kind,
    Currency currency,
  );

  /// Whether the billing currency of [account] may be re-labelled.
  Future<bool> canChangeCurrency(Account account);

  /// Saves one step and marks the account reviewed. The currency is only
  /// re-labelled when it differs; stored amounts are never converted. Throws
  /// [AccountsException] (codes only).
  Future<void> save(Account account, ReviewDecision decision);

  /// "Not mine": hides the account (reversible, nothing deleted). Its
  /// transactions stay but no longer count in any total (D-100 2, T-373;
  /// the cycle cache follows the hidden set, see ExcludedAccountsWatcher).
  /// Marks it reviewed.
  Future<void> ignore(Account account);

  /// Undo of [ignore]: unhides the account. It stays reviewed.
  Future<void> restore(Account account);
}

/// A page of the newest transactions is enough to spot foreign purchases.
const int _factsPage = 200;

final class DriftAccountReviewActions implements AccountReviewActions {
  DriftAccountReviewActions({
    required AccountsRepository accounts,
    required TransactionRepository transactions,
    required AccountsDao dao,
    required Future<Set<String>> Function() readDone,
    required Future<void> Function(Set<String>) writeDone,
    required DateTime Function() clock,
    void Function(String id)? onRememberFailed,
  }) : _accounts = accounts,
       _txns = transactions,
       _dao = dao,
       _readDone = readDone,
       _writeDone = writeDone,
       _clock = clock,
       _onRememberFailed = onRememberFailed;

  final AccountsRepository _accounts;
  final TransactionRepository _txns;
  final AccountsDao _dao;
  final Future<Set<String>> Function() _readDone;
  final Future<void> Function(Set<String>) _writeDone;
  final DateTime Function() _clock;
  final void Function(String id)? _onRememberFailed;

  @override
  Future<ReviewFacts> factsOf(Account account) async {
    final filter = TransactionFilter(accountIds: {account.id});
    final count = await _txns.count(filter: filter);
    final page = count == 0
        ? const <TransactionRecord>[]
        : await _txns.query(
            filter: filter,
            page: PageRequest(limit: _factsPage),
          );
    return reviewFactsOf(
      txnCount: count,
      billing: account.defaultCurrency,
      recent: [
        for (final t in page)
          (
            at: t.occurredAt,
            billed: t.amount.currency,
            original: t.originalAmount?.currency,
          ),
      ],
    );
  }

  @override
  Future<List<LinkTarget>> linkCandidates(
    Account card,
    AccountKind kind,
    Currency currency,
  ) async {
    final all = await _accounts.list();
    return orderLinkTargets(card: asKind(card, kind, currency), accounts: all);
  }

  @override
  Future<bool> canChangeCurrency(Account account) async {
    final cards = await _accounts.cardsLinkedTo(account.id);
    return canRelabelCurrency(account, holdsLinkedCards: cards.isNotEmpty);
  }

  @override
  Future<void> save(Account account, ReviewDecision decision) async {
    var current = account;
    if (decision.currency != account.defaultCurrency) {
      if (!await canChangeCurrency(account)) {
        throw AccountsException(AccountsException.invalid);
      }
      await _dao.updateById(
        account.id,
        AccountsCompanion(
          defaultCurrency: Value(decision.currency.code),
          updatedAt: Value(_clock().toUtc().millisecondsSinceEpoch),
        ),
      );
    }
    final label = decision.label.trim();
    final kindChanged = decision.kind != account.kind;
    if (label != account.label || kindChanged) {
      current = await _accounts.update(
        account.id,
        AccountEdit(
          label: label == account.label ? null : label,
          kind: kindChanged ? decision.kind : null,
        ),
      );
    }
    final link = decision.linkToId;
    if (link != null && current.kind.canBeLinked) {
      await _accounts.linkCard(cardId: account.id, accountId: link);
    }
    await _markDone(account.id);
  }

  @override
  Future<void> ignore(Account account) async {
    await _accounts.setHidden(account.id, hidden: true);
    await _markDone(account.id);
  }

  @override
  Future<void> restore(Account account) async {
    await _accounts.setHidden(account.id, hidden: false);
  }

  /// Remembers [id] as reviewed: the live done ids (deleted accounts
  /// dropped) plus [id]. T-378: the account's own changes are already saved
  /// here, so a failed remember never fails the step: [id] goes to
  /// [_onRememberFailed] (reviewed for this session, in memory) instead.
  Future<void> _markDone(String id) async {
    final all = await _accounts.list(includeHidden: true);
    final live = {for (final a in all) a.id};
    final next = {
      for (final d in await _readDone())
        if (live.contains(d)) d,
      id,
    };
    try {
      await _writeDone(next);
    } on Object catch (e) {
      final fallback = _onRememberFailed;
      // Without a session store the failure is the caller's to show.
      if (fallback == null ||
          (e is! SettingsException && e is! DbWriteException)) {
        rethrow;
      }
      fallback(id);
    }
  }
}

final accountReviewActionsProvider = FutureProvider<AccountReviewActions>((
  ref,
) async {
  final db = await ref.watch(appDatabaseProvider.future);
  final accounts = await ref.watch(accountsRepositoryProvider.future);
  final txns = await ref.watch(transactionRepositoryProvider.future);
  final settings = await ref.watch(settingsRepositoryProvider.future);
  return DriftAccountReviewActions(
    accounts: accounts,
    transactions: txns,
    dao: AccountsDao(db),
    readDone: () => settings.get(Settings.accountReviewDone),
    writeDone: (v) => settings.set(Settings.accountReviewDone, v),
    clock: ref.watch(clockProvider),
    onRememberFailed: ref.read(accountReviewSessionDoneProvider.notifier).add,
  );
}, name: 'accountReviewActionsProvider');

final accountReviewDoneProvider = settingProvider(Settings.accountReviewDone);

/// T-378: accounts reviewed in this app session whose "reviewed" mark could
/// not be stored. In memory only; they count as reviewed until the app
/// restarts (the step's changes themselves were saved).
final accountReviewSessionDoneProvider =
    NotifierProvider<AccountReviewSessionDone, Set<String>>(
      AccountReviewSessionDone.new,
      name: 'accountReviewSessionDoneProvider',
    );

class AccountReviewSessionDone extends Notifier<Set<String>> {
  @override
  Set<String> build() => const <String>{};

  void add(String id) {
    if (state.contains(id)) return;
    state = {...state, id};
  }
}

/// The accounts and cards still waiting for review. Re-reads when the
/// accounts table changes (ingestion created one) or the done set changes.
final pendingAccountReviewProvider = StreamProvider<List<Account>>((
  ref,
) async* {
  final db = await ref.watch(appDatabaseProvider.future);
  final repo = await ref.watch(accountsRepositoryProvider.future);
  final stored = await ref.watch(accountReviewDoneProvider.future);
  final done = {...stored, ...ref.watch(accountReviewSessionDoneProvider)};
  Future<List<Account>> read() async => pendingReview(await repo.list(), done);
  yield await read();
  await for (final _ in db.tableUpdates(
    TableUpdateQuery.onTable(db.accounts),
  )) {
    yield await read();
  }
}, name: 'pendingAccountReviewProvider');

/// How many are pending (0 while loading or on error): feeds the badge, the
/// Money tab banner and the Home tip.
final pendingAccountReviewCountProvider = Provider<int>(
  (ref) => ref.watch(pendingAccountReviewProvider).value?.length ?? 0,
  name: 'pendingAccountReviewCountProvider',
);

/// The registry's names of an institution code (null when unknown or the
/// registry cannot be read). Feeds the default name of a found account.
final institutionNamesProvider = Provider<InstitutionNames? Function(String)>((
  ref,
) {
  final load = ref.watch(captureRegistryLoaderProvider);
  return (code) {
    try {
      final i = load().byCode(code);
      return i == null ? null : (nameEn: i.nameEn, nameAr: i.nameAr);
    } on Object {
      return null;
    }
  };
}, name: 'institutionNamesProvider');
