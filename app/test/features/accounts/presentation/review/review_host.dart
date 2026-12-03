// T-311: shared test host for the account review. Synthetic data only.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations.dart';
import 'package:zaghlol/core/theme/app_theme.dart';
import 'package:zaghlol/features/accounts/data/account_review_providers.dart';
import 'package:zaghlol/features/accounts/domain/account.dart';
import 'package:zaghlol/features/accounts/domain/account_review.dart';
import 'package:zaghlol/features/accounts/domain/card_link.dart';
import 'package:zaghlol/features/mascot/presentation/zaghlol_avatar.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

final egp = Currency.of('EGP');
final usd = Currency.of('USD');
final created = DateTime.utc(2026, 12, 1);

Account account(
  String id, {
  String label = 'CIB',
  AccountKind kind = AccountKind.debit,
  Currency? currency,
  String inst = 'cib',
  String? last4 = '1234',
}) => Account(
  id: id,
  kind: kind,
  label: label,
  defaultCurrency: currency ?? egp,
  isHidden: false,
  isDefaultCash: false,
  createdAt: created,
  updatedAt: created,
  institutionCode: inst,
  last4: last4,
);

class FakeActions implements AccountReviewActions {
  FakeActions({
    this.facts = const ReviewFacts(),
    this.targets = const [],
    this.canChange = true,
    this.failSave = false,
    this.failWith,
  });

  ReviewFacts facts;
  List<LinkTarget> targets;
  bool canChange;
  bool failSave;

  /// Thrown by save and ignore when set (a specific failure).
  Object? failWith;
  final saved = <(String, ReviewDecision)>[];
  final ignored = <String>[];
  final restored = <String>[];

  @override
  Future<ReviewFacts> factsOf(Account account) async => facts;

  @override
  Future<List<LinkTarget>> linkCandidates(
    Account card,
    AccountKind kind,
    Currency currency,
  ) async => kind == AccountKind.debit ? targets : const [];

  @override
  Future<bool> canChangeCurrency(Account account) async => canChange;

  @override
  Future<void> save(Account account, ReviewDecision decision) async {
    if (failWith != null) throw failWith!;
    if (failSave) throw StateError('x');
    saved.add((account.id, decision));
  }

  @override
  Future<void> ignore(Account account) async {
    if (failWith != null) throw failWith!;
    ignored.add(account.id);
  }

  @override
  Future<void> restore(Account account) async => restored.add(account.id);
}

Widget host(
  Widget child, {
  required AccountReviewActions actions,
  Stream<List<Account>>? pending,
  List<Account> items = const [],
  Locale locale = const Locale('en'),
  bool dark = false,
  InstitutionNames? Function(String)? names,
  double scale = 1.0,
}) => ProviderScope(
  overrides: [
    pendingAccountReviewProvider.overrideWith(
      (ref) => pending ?? Stream.value(items),
    ),
    accountReviewActionsProvider.overrideWith((ref) async => actions),
    institutionNamesProvider.overrideWithValue(names ?? (_) => null),
    // The still pose: a looping animation would keep pumpAndSettle waiting.
    reduceMotionProvider.overrideWith(_Still.new),
  ],
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ZaghlolTheme.light,
    darkTheme: ZaghlolTheme.dark,
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: locale,
    builder: (context, app) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: app!,
    ),
    home: child,
  ),
);

class _Still extends ReduceMotionNotifier {
  @override
  bool build() => true;
}
