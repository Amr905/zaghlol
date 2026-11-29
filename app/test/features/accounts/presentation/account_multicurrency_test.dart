// T-310 (D-98), artboard 2b: the account detail of a USD account shows this
// cycle's in / out / left in USD; a card can't be linked to an account of
// another currency (the picker says why and links nothing). Arabic and
// English. Synthetic data.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations_ar.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations_en.dart';
import 'package:zaghlol/features/accounts/data/accounts_providers.dart'
    show accountsRepositoryProvider;
import 'package:zaghlol/features/accounts/domain/account.dart';
import 'package:zaghlol/features/accounts/domain/account_month.dart';
import 'package:zaghlol/features/accounts/domain/accounts_repository.dart';
import 'package:zaghlol/features/accounts/presentation/card_detail/account_month_provider.dart';
import 'package:zaghlol/features/accounts/presentation/card_detail/card_detail.dart';
import 'package:zaghlol/features/accounts/presentation/card_detail/card_detail_providers.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol/features/wealth/data/net_worth_repository.dart';
import 'package:zaghlol/features/wealth/presentation/net_worth_breakdown_providers.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import 'card_detail_test.dart' show host;

final egp = Currency.of('EGP');
final usd = Currency.of('USD');
final _t = DateTime.utc(2026, 11, 1);

Account acct(
  String id,
  AccountKind kind,
  Currency cur, {
  String label = 'Bank',
  String? last4,
  String? linked,
}) => Account(
  id: id,
  kind: kind,
  label: label,
  defaultCurrency: cur,
  isHidden: false,
  isDefaultCash: false,
  createdAt: _t,
  updatedAt: _t,
  institutionCode: 'nbe',
  last4: last4,
  linkedAccountId: linked,
);

class FakeAccountsRepo implements AccountsRepository {
  FakeAccountsRepo(this.accounts, this.targets);
  final Map<String, Account> accounts;
  final List<LinkTarget> targets;
  final calls = <String>[];

  @override
  Future<Account> linkCard({
    required String cardId,
    required String accountId,
  }) async {
    calls.add('link $cardId $accountId');
    return accounts[cardId]!;
  }

  @override
  Future<List<LinkTarget>> linkTargets(String cardId) async => targets;

  @override
  Future<List<Account>> cardsLinkedTo(String accountId) async => [
    for (final a in accounts.values)
      if (a.linkedAccountId == accountId) a,
  ];

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

final _noData = CardDetailData(
  donut: const ChartNotEnoughData<CategoryDonut>(
    NotEnoughReason.noData,
    have: 0,
    need: 1,
  ),
  merchants: const ChartNotEnoughData<List<MerchantSpend>>(
    NotEnoughReason.noData,
    have: 0,
    need: 1,
  ),
  trend: const ChartNotEnoughData<List<CashFlowPoint>>(
    NotEnoughReason.noData,
    have: 0,
    need: 1,
  ),
  recent: const [],
  income: null,
  nextDue: null,
);

NetWorthBreakdown _worth(String id, Currency cur, int minor) {
  final line = resolveAccountLine(
    accountId: id,
    label: 'x',
    accountKind: 'account',
    currency: cur,
    isLiability: false,
    now: _t,
    anchor: BalanceAnchor(
      amount: Money(cur, minor),
      asOf: _t,
      userEntered: false,
    ),
  );
  return NetWorthBreakdown(
    lines: [line],
    units: buildUnitBreakdowns([line]),
    worth: computeNetWorth(money: moneyLinesOf([line])),
  );
}

/// Shared with the golden test.
Future<FakeAccountsRepo> pumpAccount(
  WidgetTester t,
  String id,
  Map<String, Account> accounts,
  Locale locale, {
  List<LinkTarget> targets = const [],
  bool dark = false,
  double scale = 1.0,
}) async {
  final repo = FakeAccountsRepo(accounts, targets);
  final acc = accounts[id]!;
  await t.binding.setSurfaceSize(const Size(390, 1700));
  addTearDown(() => t.binding.setSurfaceSize(null));
  await t.pumpWidget(
    host(
      CardDetailScreen(accountId: id),
      locale: locale,
      dark: dark,
      scale: scale,
      overrides: [
        accountsRepositoryProvider.overrideWith((ref) async => repo),
        cardDetailAccountProvider.overrideWith(
          (ref, i) async => AccountWithBalances(accounts[i]!, const []),
        ),
        cardDetailDataProvider.overrideWith((ref, key) async => _noData),
        netWorthBreakdownProvider.overrideWith(
          (ref) async => _worth(id, acc.defaultCurrency, 84450),
        ),
        accountMonthProvider.overrideWith(
          (ref, key) async => AccountMonth(
            moneyIn: Money(Currency.of(key.currency), 100000),
            moneyOut: Money(Currency.of(key.currency), 15550),
          ),
        ),
      ],
    ),
  );
  await t.pumpAndSettle();
  return repo;
}

/// Used by the golden test.
Future<void> pumpUsdAccount(
  WidgetTester t,
  Locale locale, {
  required bool dark,
  required double scale,
}) => pumpAccount(
  t,
  'usd',
  {
    'usd': acct('usd', AccountKind.account, usd, label: 'USD account'),
    'card': acct(
      'card',
      AccountKind.debit,
      usd,
      label: 'USD card',
      last4: '4321',
      linked: 'usd',
    ),
  },
  locale,
  dark: dark,
  scale: scale,
);

void main() {
  for (final locale in const [Locale('en'), Locale('ar')]) {
    final AppLocalizations l = locale.languageCode == 'ar'
        ? AppLocalizationsAr()
        : AppLocalizationsEn();

    group('T-310 ${locale.languageCode}', () {
      testWidgets('a USD account shows this month in / out / left in USD, '
          'its linked card and nothing converted', (t) async {
        await pumpUsdAccount(t, locale, dark: false, scale: 1.0);
        expect(find.byKey(const Key('account-month-card')), findsOneWidget);
        expect(find.text(l.accountsMonthTitle), findsOneWidget);
        expect(find.text(l.accountsMonthIn), findsOneWidget);
        expect(find.text(l.accountsMonthOut), findsOneWidget);
        expect(find.text(l.accountsMonthLeft), findsOneWidget);
        String text(String key) => t
            .widgetList<Text>(
              find.descendant(
                of: find.byKey(Key(key)),
                matching: find.byType(Text),
              ),
            )
            .map((x) => x.data ?? x.textSpan?.toPlainText() ?? '')
            .join(' ');
        // 1,000.00 in, 155.50 out, 844.50 left; all USD, no EGP anywhere.
        final all = [text('month-in'), text('month-out'), text('month-left')];
        expect(
          all.every((s) => s.contains('USD') || s.contains('\$')),
          isTrue,
          reason: all.join('|'),
        );
        expect(all.any((s) => s.contains('EGP') || s.contains('ج.م')), isFalse);
        // The linked card is listed (T-266 section).
        expect(
          find.byKey(const Key('account-linked-card-card')),
          findsOneWidget,
        );
        expect(t.takeException(), isNull);
      });

      testWidgets('a linked card has no month card of its own', (t) async {
        await pumpAccount(t, 'card', {
          'usd': acct('usd', AccountKind.account, usd),
          'card': acct(
            'card',
            AccountKind.debit,
            usd,
            last4: '4321',
            linked: 'usd',
          ),
        }, locale);
        expect(find.byKey(const Key('account-month-card')), findsNothing);
      });

      testWidgets('the picker marks an account in another currency with the '
          'reason and links nothing when tapped', (t) async {
        final accounts = {
          'card': acct('card', AccountKind.debit, egp, last4: '1234'),
          'usd': acct('usd', AccountKind.account, usd, label: 'Dollar'),
          'egp': acct('egp', AccountKind.account, egp, label: 'Pounds'),
        };
        final repo = await pumpAccount(
          t,
          'card',
          accounts,
          locale,
          targets: [
            LinkTarget(accounts['egp']!, sameBank: true),
            LinkTarget(
              accounts['usd']!,
              sameBank: true,
              currencyMismatch: true,
            ),
          ],
        );
        await t.ensureVisible(find.byKey(const Key('card-link-pick')));
        await t.tap(find.byKey(const Key('card-link-pick')));
        await t.pumpAndSettle();
        final reason = l.accountsLinkCurrencyMismatch(
          l.accountsCurrencyIs('EGP'),
          l.accountsCurrencyIs('USD'),
        );
        expect(find.byKey(const Key('card-link-mismatch-usd')), findsOneWidget);
        expect(find.text(reason), findsOneWidget);
        expect(find.byKey(const Key('card-link-mismatch-egp')), findsNothing);
        await t.tap(find.byKey(const Key('card-link-target-usd')));
        await t.pumpAndSettle();
        // Still open, reason shown as a message, nothing linked.
        expect(find.text(l.accountsLinkSheetTitle), findsOneWidget);
        expect(find.text(reason), findsNWidgets(2));
        expect(repo.calls, isEmpty);
        await t.tap(find.byKey(const Key('card-link-target-egp')));
        await t.pumpAndSettle();
        expect(repo.calls, ['link card egp']);
      });

      testWidgets('a mismatched same-bank account is not suggested', (t) async {
        final accounts = {
          'card': acct('card', AccountKind.debit, egp, last4: '1234'),
          'usd': acct('usd', AccountKind.account, usd),
        };
        await pumpAccount(
          t,
          'card',
          accounts,
          locale,
          targets: [
            LinkTarget(
              accounts['usd']!,
              sameBank: true,
              currencyMismatch: true,
            ),
          ],
        );
        expect(find.byKey(const Key('card-link-suggest')), findsNothing);
        expect(find.byKey(const Key('card-link-pick')), findsOneWidget);
      });
    });
  }
}
