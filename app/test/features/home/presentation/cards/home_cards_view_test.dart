import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/features/accounts/presentation/review/account_review_entries.dart';
import 'package:zaghlol/features/home/application/home_cards.dart';
import 'package:zaghlol/features/onboarding/application/contextual.dart';
import 'package:zaghlol/features/onboarding/application/setup_steps.dart';
import 'package:zaghlol/features/security/domain/app_lock_controller.dart';

import 'cards_harness.dart';

const _ar = Locale('ar', 'EG');
const _en = Locale('en');

void main() {
  for (final locale in [_ar, _en]) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('all cards, no overflow (${locale.languageCode} x$scale)', (
        tester,
      ) async {
        await pumpCards(
          tester,
          locale: locale,
          cards: allCards,
          actions: FakeCardActions(),
          textScale: scale,
        );
        expect(tester.takeException(), isNull);
        expect(find.byKey(const ValueKey('home-card-suggestion')), findsOne);
        // T-430 (UX-D-09): two prompt cards at most; the lock offer waits.
        expect(find.byKey(const ValueKey('home-card-app-lock')), findsNothing);
        expect(find.byKey(const ValueKey('home-card-finish-setup')), findsOne);
        final dir = Directionality.of(
          tester.element(find.byKey(const ValueKey('home-card-finish-setup'))),
        );
        expect(
          dir,
          locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        );
      });
    }
  }

  testWidgets('T-430: never more than two prompt cards', (tester) async {
    await pumpCards(
      tester,
      locale: _en,
      cards: allCards,
      actions: FakeCardActions(),
    );
    final keys = [
      'home-card-suggestion',
      'home-card-finish-setup',
      'home-card-app-lock',
    ];
    final shown = [
      for (final k in keys)
        if (find.byKey(ValueKey(k)).evaluate().isNotEmpty) k,
    ];
    expect(shown, ['home-card-suggestion', 'home-card-finish-setup']);
  });

  for (final locale in [_ar, _en]) {
    testWidgets(
      'T-430: review tip stays beside two prompts; goal question after '
      'finish-setup (${locale.languageCode})',
      (tester) async {
        await pumpCards(
          tester,
          locale: locale,
          cards: const HomeCards(
            suggestion: SetupSuggestion(SetupSuggestionKind.goal),
            steps: [SetupStep.sms, SetupStep.cards],
            openSteps: [SetupStep.cards],
          ),
          actions: FakeCardActions(),
          reviewPending: 2,
        );
        expect(find.byType(AccountReviewHomeTip), findsOne);
        expect(find.byKey(const ValueKey('home-card-finish-setup')), findsOne);
        expect(find.byKey(const ValueKey('home-card-suggestion')), findsOne);
        expect(
          tester
              .getTopLeft(find.byKey(const ValueKey('home-card-finish-setup')))
              .dy,
          lessThan(
            tester
                .getTopLeft(find.byKey(const ValueKey('home-card-suggestion')))
                .dy,
          ),
        );
      },
    );

    testWidgets('T-430: pinned-only keeps the review tip, hides prompts '
        '(${locale.languageCode})', (tester) async {
      await pumpCards(
        tester,
        locale: locale,
        cards: allCards,
        actions: FakeCardActions(),
        reviewPending: 1,
        pinnedOnly: true,
      );
      expect(find.byType(AccountReviewHomeTip), findsOne);
      expect(find.byKey(const ValueKey('home-card-suggestion')), findsNothing);
      expect(
        find.byKey(const ValueKey('home-card-finish-setup')),
        findsNothing,
      );
    });
  }

  testWidgets('empty model renders nothing', (tester) async {
    await pumpCards(
      tester,
      locale: _en,
      cards: const HomeCards(),
      actions: FakeCardActions(),
    );
    expect(find.byKey(const ValueKey('home-card-suggestion')), findsNothing);
    expect(find.byKey(const ValueKey('home-card-app-lock')), findsNothing);
  });

  testWidgets('budget card: yes opens set budget, no only dismisses', (
    tester,
  ) async {
    final a = FakeCardActions();
    var opened = 0;
    await pumpCards(
      tester,
      locale: _en,
      cards: const HomeCards(
        suggestion: SetupSuggestion(SetupSuggestionKind.budget),
      ),
      actions: a,
      openSetBudget: () => opened++,
    );
    await tester.tap(find.byKey(const ValueKey('suggestion-no')));
    await tester.pump();
    expect(a.calls, ['handle:budget']);
    expect(opened, 0);
    await tester.tap(find.byKey(const ValueKey('suggestion-yes')));
    await tester.pump();
    expect(opened, 1);
  });

  testWidgets('backup card: yes opens backup', (tester) async {
    var opened = 0;
    await pumpCards(
      tester,
      locale: _ar,
      cards: const HomeCards(
        suggestion: SetupSuggestion(SetupSuggestionKind.backup),
      ),
      actions: FakeCardActions(),
      openBackup: () => opened++,
    );
    await tester.tap(find.byKey(const ValueKey('suggestion-yes')));
    await tester.pump();
    expect(opened, 1);
  });

  testWidgets('app lock toggle enables, failure shows the message', (
    tester,
  ) async {
    final a = FakeCardActions()..lockResult = EnableLockResult.notSecure;
    await pumpCards(
      tester,
      locale: _en,
      cards: const HomeCards(offerAppLock: true),
      actions: a,
    );
    await tester.tap(find.byKey(const ValueKey('app-lock-switch')));
    await tester.pump();
    await tester.pump();
    expect(a.calls, ['lock']);
    expect(find.byKey(const ValueKey('app-lock-error')), findsOneWidget);
  });

  testWidgets('finish setup card shows the count and opens', (tester) async {
    var opened = 0;
    await pumpCards(
      tester,
      locale: _en,
      cards: const HomeCards(
        steps: [SetupStep.sms, SetupStep.notifications, SetupStep.lock],
        openSteps: [SetupStep.sms],
      ),
      actions: FakeCardActions(),
      openFinishSetup: () => opened++,
    );
    expect(find.text('2 of 3'), findsOneWidget);
    expect(find.byKey(const ValueKey('finish-setup-action')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('finish-setup-action')));
    expect(opened, 1);
  });

  testWidgets('semantics: lock switch labelled, 48dp targets', (tester) async {
    await pumpCards(
      tester,
      locale: _en,
      cards: const HomeCards(
        offerAppLock: true,
        steps: [SetupStep.lock],
        openSteps: [SetupStep.lock],
      ),
      actions: FakeCardActions(),
    );
    expect(
      find.bySemanticsLabel(RegExp('Lock Zaghlol with your phone lock')),
      findsWidgets,
    );
    final h = tester.getSize(
      find.byKey(const ValueKey('home-card-finish-setup')),
    );
    expect(h.height, greaterThanOrEqualTo(48));
  });

  for (final locale in [_ar, _en]) {
    testWidgets('finish setup: done ticks, dismiss (${locale.languageCode})', (
      tester,
    ) async {
      final a = FakeCardActions();
      await pumpCards(
        tester,
        locale: locale,
        cards: const HomeCards(
          steps: [SetupStep.shortcuts, SetupStep.cards, SetupStep.lock],
          openSteps: [SetupStep.cards],
        ),
        actions: a,
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
      expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
      expect(find.byKey(const ValueKey('finish-setup-action')), findsOneWidget);
      final d = tester.getSize(
        find.byKey(const ValueKey('finish-setup-dismiss')),
      );
      expect(d.shortestSide, greaterThanOrEqualTo(48));
      await tester.tap(find.byKey(const ValueKey('finish-setup-dismiss')));
      await tester.pump();
      expect(a.calls, ['dismiss-setup']);
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets(
      'goal question: chips prefill S-49, dismiss (${locale.languageCode})',
      (tester) async {
        final a = FakeCardActions();
        await pumpCards(
          tester,
          locale: locale,
          cards: const HomeCards(
            suggestion: SetupSuggestion(SetupSuggestionKind.goal),
          ),
          actions: a,
          textScale: 1.3,
        );
        expect(tester.takeException(), isNull);
        expect(
          find.byKey(const ValueKey('goal-question-card')),
          findsOneWidget,
        );
        expect(find.byType(ActionChip), findsNWidgets(5));
        await tester.tap(find.byType(ActionChip).first);
        await tester.pump();
        expect(a.calls, [
          'handle:goal',
        ], reason: 'a choice spends the question');
      },
    );

    testWidgets(
      'goal question: dismiss is remembered (${locale.languageCode})',
      (tester) async {
        final a = FakeCardActions();
        await pumpCards(
          tester,
          locale: locale,
          cards: const HomeCards(
            suggestion: SetupSuggestion(SetupSuggestionKind.goal),
          ),
          actions: a,
        );
        await tester.tap(find.byKey(const ValueKey('goal-question-dismiss')));
        await tester.pump();
        expect(a.calls, ['handle:goal']);
      },
    );
  }
}
