// T-311 (D-99): widget tests of the one-by-one review, per state, ar + en.
// Synthetic data only.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations.dart';
import 'package:zaghlol/features/accounts/domain/account.dart';
import 'package:zaghlol/features/accounts/domain/account_review.dart';
import 'package:zaghlol/features/accounts/domain/card_link.dart';
import 'package:zaghlol/core/settings/setting_key.dart';
import 'package:zaghlol/features/accounts/presentation/review/account_review_screen.dart';

import 'review_host.dart';

const _ar = Locale('ar', 'EG');

AppLocalizations _l(WidgetTester t) =>
    AppLocalizations.of(t.element(find.byType(Scaffold).first));

Future<FakeActions> _open(
  WidgetTester t,
  List<Account> items, {
  FakeActions? actions,
  Locale locale = const Locale('en'),
}) async {
  final a = actions ?? FakeActions();
  await t.binding.setSurfaceSize(const Size(390, 900));
  addTearDown(() => t.binding.setSurfaceSize(null));
  await t.pumpWidget(
    host(const AccountReviewScreen(), actions: a, items: items, locale: locale),
  );
  await t.pumpAndSettle();
  return a;
}

Future<void> _tap(WidgetTester t, String key) async {
  final f = find.byKey(ValueKey(key));
  await t.ensureVisible(f);
  await t.tap(f);
  await t.pumpAndSettle();
}

void main() {
  final three = [
    account('a', label: 'CIB', last4: '1111'),
    account(
      'b',
      label: 'NBE',
      inst: 'nbe',
      last4: '2222',
      kind: AccountKind.credit,
    ),
    account(
      'c',
      label: 'Wallet',
      inst: 'vf',
      kind: AccountKind.wallet,
      last4: null,
    ),
  ];

  testWidgets('flow order, progress and finish (en)', (t) async {
    final a = await _open(t, three);
    expect(find.text('1 of 3'), findsOneWidget);
    expect(find.byKey(const ValueKey('review-step-a')), findsOneWidget);
    await _tap(t, 'review-next');
    expect(find.text('2 of 3'), findsOneWidget);
    expect(find.byKey(const ValueKey('review-step-b')), findsOneWidget);
    await _tap(t, 'review-next');
    expect(find.text('3 of 3'), findsOneWidget);
    expect(find.text(_l(t).accountReviewFinish), findsOneWidget);
    await _tap(t, 'review-next');
    expect(find.byKey(const ValueKey('review-done')), findsOneWidget);
    expect([for (final s in a.saved) s.$1], ['a', 'b', 'c']);
  });

  testWidgets('progress renders Arabic-Indic digits (ar)', (t) async {
    await _open(t, three, locale: _ar);
    expect(find.text('١ من ٣'), findsOneWidget);
    await _tap(t, 'review-next');
    expect(find.text('٢ من ٣'), findsOneWidget);
  });

  testWidgets('guesses are prefilled: type, currency, name', (t) async {
    final a = await _open(t, [
      account('b', label: 'NBE', kind: AccountKind.credit),
    ]);
    expect(find.widgetWithText(TextField, 'NBE'), findsOneWidget);
    await _tap(t, 'review-next');
    final d = a.saved.single.$2;
    expect(d.kind, AccountKind.credit);
    expect(d.currency, egp);
    expect(d.label, 'NBE');
    expect(d.linkToId, isNull);
  });

  testWidgets('a guessed kind outside the three is still offered', (t) async {
    await _open(t, [account('w', kind: AccountKind.wallet)]);
    expect(find.byKey(const ValueKey('review-type-wallet')), findsOneWidget);
  });

  testWidgets('shows the bank, masked number and activity', (t) async {
    await _open(
      t,
      [account('a')],
      actions: FakeActions(
        facts: ReviewFacts(txnCount: 34, lastAt: DateTime.utc(2026, 12, 20)),
      ),
    );
    expect(find.textContaining('1234'), findsWidgets);
    expect(find.textContaining('34 transactions'), findsOneWidget);
  });

  testWidgets('EGP card with USD purchases shows the note; USD card does not', (
    t,
  ) async {
    final facts = ReviewFacts(txnCount: 3, foreignCodes: const {'USD'});
    await _open(t, [account('a')], actions: FakeActions(facts: facts));
    expect(find.byKey(const ValueKey('review-foreign-note')), findsOneWidget);
    await _tap(t, 'review-currency-usd');
    expect(find.byKey(const ValueKey('review-foreign-note')), findsNothing);
  });

  testWidgets('foreign note in ar names the dollar', (t) async {
    await _open(
      t,
      [account('a')],
      actions: FakeActions(
        facts: const ReviewFacts(txnCount: 3, foreignCodes: {'USD'}),
      ),
      locale: _ar,
    );
    expect(find.textContaining('بالدولار هتتحسب بالجنيه'), findsOneWidget);
  });

  group('suggested link', () {
    final bank = account(
      'bank',
      label: 'CIB account',
      kind: AccountKind.account,
      last4: '9999',
    );
    final other = account(
      'other',
      label: 'NBE account',
      kind: AccountKind.account,
      inst: 'nbe',
      last4: '8888',
    );
    List<LinkTarget> targets() => [
      LinkTarget(bank, sameBank: true),
      LinkTarget(other, sameBank: false),
    ];

    testWidgets('next without picking links nothing', (t) async {
      final a = await _open(t, [
        account('a'),
      ], actions: FakeActions(targets: targets()));
      expect(
        find.textContaining(_l(t).accountReviewLinkSuggested),
        findsOneWidget,
      );
      await _tap(t, 'review-next');
      expect(a.saved.single.$2.linkToId, isNull);
    });

    testWidgets('picking it, then next, links it', (t) async {
      final a = await _open(t, [
        account('a'),
      ], actions: FakeActions(targets: targets()));
      await _tap(t, 'review-link-bank');
      await _tap(t, 'review-next');
      expect(a.saved.single.$2.linkToId, 'bank');
    });

    for (final dark in [false, true]) {
      testWidgets('T-403 selected link uses primary fill (dark=$dark)', (
        t,
      ) async {
        await t.binding.setSurfaceSize(const Size(390, 900));
        addTearDown(() => t.binding.setSurfaceSize(null));
        await t.pumpWidget(
          host(
            const AccountReviewScreen(),
            actions: FakeActions(targets: targets()),
            items: [account('a')],
            dark: dark,
          ),
        );
        await t.pumpAndSettle();
        final cs = Theme.of(t.element(find.byType(AccountReviewScreen)))
            .colorScheme;
        Color fillOf(String key) {
          final ink = find.descendant(
            of: find.byKey(ValueKey(key)),
            matching: find.byType(Ink),
          );
          return ((t.widget<Ink>(ink).decoration! as BoxDecoration).color)!;
        }

        Color textOf(String key) => t
            .widget<Text>(
              find.descendant(
                of: find.byKey(ValueKey(key)),
                matching: find.byType(Text),
              ),
            )
            .style!
            .color!;

        expect(fillOf('review-link-none'), cs.primary);
        expect(textOf('review-link-none'), cs.onPrimary);
        expect(fillOf('review-link-other'), cs.primaryContainer);
        await _tap(t, 'review-link-bank');
        expect(fillOf('review-link-bank'), cs.primary);
        expect(textOf('review-link-bank'), cs.onPrimary);
        expect(fillOf('review-link-none'), cs.primaryContainer);
      });
    }

    testWidgets('a credit card has no link choice', (t) async {
      await _open(t, [
        account('a', kind: AccountKind.credit),
      ], actions: FakeActions(targets: targets()));
      expect(find.byKey(const ValueKey('review-link-bank')), findsNothing);
    });
  });

  group('T-312 specific failures, skip, default name', () {
    Future<void> failsWith(
      WidgetTester t,
      Object error,
      String Function(AppLocalizations) message, {
      String tapKey = 'review-next',
      Locale locale = const Locale('en'),
    }) async {
      final a = await _open(
        t,
        three,
        actions: FakeActions(failWith: error),
        locale: locale,
      );
      await _tap(t, tapKey);
      expect(find.byKey(const ValueKey('review-save-error')), findsOneWidget);
      expect(find.text(message(_l(t))), findsOneWidget);
      expect(
        find.text(_l(t).accountReviewSaveFailed),
        findsNothing,
        reason: 'never the generic message for a known failure',
      );
      expect(a.saved, isEmpty);
      expect(find.byKey(const ValueKey('review-step-a')), findsOneWidget);
    }

    for (final locale in [const Locale('en'), _ar]) {
      final lang = locale.languageCode;
      testWidgets('$lang linked account names the link', (t) async {
        await failsWith(
          t,
          AccountsException(AccountsException.linked),
          (l) => l.accountReviewLinkedBlocked,
          locale: locale,
        );
      });
      testWidgets('$lang currency mismatch is named', (t) async {
        await failsWith(
          t,
          AccountsException(AccountsException.currencyMismatch),
          (l) => l.accountReviewCurrencyMismatch,
          locale: locale,
        );
      });
      testWidgets('$lang a vanished account is named (not mine too)', (
        t,
      ) async {
        await failsWith(
          t,
          AccountsException(AccountsException.merged),
          (l) => l.accountReviewGone,
          tapKey: 'review-not-mine',
          locale: locale,
        );
      });
      // T-378: the reviewed mark no longer reaches the screen (the actions
      // keep it for the session), so a SettingsException here is a real
      // save step failing and shows the save failure, not "remember".
      testWidgets('$lang a settings failure is a save failure', (t) async {
        final a = await _open(
          t,
          three,
          locale: locale,
          actions: FakeActions(
            failWith: SettingsException(SettingsException.invalidValue),
          ),
        );
        await _tap(t, 'review-not-mine');
        expect(find.text(_l(t).accountReviewSaveFailed), findsOneWidget);
        expect(a.ignored, isEmpty);
      });
    }

    testWidgets('an unknown failure keeps the generic message', (t) async {
      final a = await _open(
        t,
        three,
        actions: FakeActions(failWith: StateError('x')),
      );
      await _tap(t, 'review-next');
      expect(find.text(_l(t).accountReviewSaveFailed), findsOneWidget);
      expect(a.saved, isEmpty);
    });

    testWidgets('Skip moves to the next without saving or marking', (t) async {
      final a = await _open(t, three);
      await _tap(t, 'review-skip');
      expect(find.text('2 of 3'), findsOneWidget);
      expect(a.saved, isEmpty);
      expect(a.ignored, isEmpty);
    });

    testWidgets('Skip on the last one closes the flow', (t) async {
      final a = await _open(t, [account('a')]);
      await _tap(t, 'review-skip');
      expect(find.byType(AccountReviewScreen), findsOneWidget);
      expect(a.saved, isEmpty);
    });

    testWidgets('the name starts as the English short name + last 4', (
      t,
    ) async {
      final a = FakeActions();
      await t.binding.setSurfaceSize(const Size(390, 900));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        host(
          const AccountReviewScreen(),
          actions: a,
          items: [
            account(
              'n',
              label: 'البنك الأهلي المصري',
              inst: 'nbe',
              last4: '4321',
            ),
          ],
          names: (_) =>
              (nameEn: 'National Bank of Egypt', nameAr: 'البنك الأهلي المصري'),
          locale: _ar,
        ),
      );
      await t.pumpAndSettle();
      final field = t.widget<TextField>(
        find.byKey(const ValueKey('review-name')),
      );
      expect(field.controller!.text, 'NBE ••4321');
      await _tap(t, 'review-next');
      expect(a.saved.single.$2.label, 'NBE ••4321');
    });
  });

  testWidgets('"not mine" hides it, moves on and Undo brings it back', (
    t,
  ) async {
    final a = await _open(t, three);
    await _tap(t, 'review-not-mine');
    expect(a.ignored, ['a']);
    expect(find.text('2 of 3'), findsOneWidget);
    expect(find.text(_l(t).accountReviewNotMineDone), findsOneWidget);
    await t.tap(find.text(_l(t).commonActionUndo));
    await t.pumpAndSettle();
    expect(a.restored, ['a']);
  });

  testWidgets('T-373: "not mine" message says it leaves the totals (ar, en)', (
    t,
  ) async {
    for (final locale in [_ar, const Locale('en')]) {
      await _open(t, three, locale: locale);
      await _tap(t, 'review-not-mine');
      final msg = _l(t).accountReviewNotMineDone;
      expect(find.text(msg), findsOneWidget);
      expect(
        msg,
        locale == _ar
            ? contains('مش هنحسب')
            : contains("won't count in your totals"),
      );
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets('Later closes the flow and marks nothing', (t) async {
    final a = FakeActions();
    await t.binding.setSurfaceSize(const Size(390, 900));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      host(
        Builder(
          builder: (c) => Scaffold(
            body: TextButton(
              key: const ValueKey('open'),
              onPressed: () => unawaited(openAccountReview(c)),
              child: const Text('open'),
            ),
          ),
        ),
        actions: a,
        items: three,
      ),
    );
    await t.tap(find.byKey(const ValueKey('open')));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('review-step-a')), findsOneWidget);
    await _tap(t, 'review-later');
    expect(find.byKey(const ValueKey('review-step-a')), findsNothing);
    expect(a.saved, isEmpty);
    expect(a.ignored, isEmpty);
  });

  group('currency change', () {
    testWidgets('with transactions it asks first; cancel changes nothing', (
      t,
    ) async {
      final a = await _open(t, [
        account('a'),
      ], actions: FakeActions(facts: const ReviewFacts(txnCount: 5)));
      await _tap(t, 'review-currency-usd');
      await _tap(t, 'review-next');
      expect(
        find.text(_l(t).accountReviewCurrencyConfirmTitle),
        findsOneWidget,
      );
      await t.tap(find.text(_l(t).commonActionCancel));
      await t.pumpAndSettle();
      expect(a.saved, isEmpty);
    });

    testWidgets('confirming saves the new currency', (t) async {
      final a = await _open(t, [
        account('a'),
      ], actions: FakeActions(facts: const ReviewFacts(txnCount: 5)));
      await _tap(t, 'review-currency-usd');
      await _tap(t, 'review-next');
      await _tap(t, 'review-currency-confirm');
      expect(a.saved.single.$2.currency, usd);
    });

    testWidgets('without transactions it saves straight away', (t) async {
      final a = await _open(t, [account('a')]);
      await _tap(t, 'review-currency-usd');
      await _tap(t, 'review-next');
      expect(a.saved.single.$2.currency, usd);
    });

    testWidgets('locked when the account has a limit or a link', (t) async {
      await _open(t, [account('a')], actions: FakeActions(canChange: false));
      expect(find.text(_l(t).accountReviewCurrencyLocked), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('review-currency-usd')));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('review-foreign-note')), findsNothing);
    });

    testWidgets('other currency opens the picker', (t) async {
      final a = await _open(t, [account('a')]);
      await _tap(t, 'review-currency-other');
      await _tap(t, 'review-currency-SAR');
      await _tap(t, 'review-next');
      expect(a.saved.single.$2.currency.code, 'SAR');
    });
  });

  testWidgets('empty name is refused', (t) async {
    final a = await _open(t, [account('a')]);
    await t.enterText(find.byKey(const ValueKey('review-name')), '  ');
    await _tap(t, 'review-next');
    expect(find.text(_l(t).accountReviewNameError), findsOneWidget);
    expect(a.saved, isEmpty);
  });

  testWidgets('a failed save shows an error and stays on the step', (t) async {
    final a = await _open(t, [
      account('a'),
      account('b'),
    ], actions: FakeActions(failSave: true));
    await _tap(t, 'review-next');
    expect(find.byKey(const ValueKey('review-save-error')), findsOneWidget);
    expect(find.text('1 of 2'), findsOneWidget);
    expect(a.saved, isEmpty);
  });

  testWidgets('loading state', (t) async {
    final c = StreamController<List<Account>>();
    addTearDown(c.close);
    await t.pumpWidget(
      host(
        const AccountReviewScreen(),
        actions: FakeActions(),
        pending: c.stream,
      ),
    );
    await t.pump();
    expect(find.byKey(const ValueKey('review-loading')), findsOneWidget);
  });

  testWidgets('error state offers a retry', (t) async {
    final c = StreamController<List<Account>>();
    addTearDown(c.close);
    await t.pumpWidget(
      host(
        const AccountReviewScreen(),
        actions: FakeActions(),
        pending: c.stream,
      ),
    );
    c.addError(StateError('x'));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('review-error')), findsOneWidget);
    expect(find.text(_l(t).commonActionTryAgain), findsOneWidget);
  });

  testWidgets('empty state: nothing to review', (t) async {
    await _open(t, const []);
    expect(find.byKey(const ValueKey('review-done')), findsOneWidget);
    expect(find.text(_l(t).accountReviewDoneTitle), findsOneWidget);
  });

  testWidgets('text scale 1.3 does not overflow (ar)', (t) async {
    await t.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      host(
        const AccountReviewScreen(),
        actions: FakeActions(
          facts: const ReviewFacts(txnCount: 34, foreignCodes: {'USD'}),
        ),
        items: three,
        locale: _ar,
        scale: 1.3,
      ),
    );
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });
}
