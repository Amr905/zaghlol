@Tags(['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/golden_matrix.dart';

import 'package:zaghlol/features/home/application/home_cards.dart';
import 'package:zaghlol/features/onboarding/application/contextual.dart';
import 'package:zaghlol/features/onboarding/application/setup_steps.dart';

import 'cards_harness.dart';

void main() {
  for (final v in [...goldenVariants, ...goldenVariantsScaled]) {
    testWidgets('home cards golden ${v.name}', (tester) async {
      await pumpCards(
        tester,
        locale: v.locale,
        dark: v.dark,
        cards: allCards,
        actions: FakeCardActions(),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/home_cards_${v.name}.png'),
      );
    });
  }

  // T-396: C-41 and the goal question.
  for (final v in goldenVariants) {
    testWidgets('finish setup card golden ${v.name}', (tester) async {
      await pumpCards(
        tester,
        locale: v.locale,
        dark: v.dark,
        cards: const HomeCards(
          steps: [
            SetupStep.sms,
            SetupStep.notifications,
            SetupStep.cards,
            SetupStep.lock,
          ],
          openSteps: [SetupStep.cards, SetupStep.lock],
        ),
        actions: FakeCardActions(),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/finish_setup_${v.name}.png'),
      );
    });

    testWidgets('goal question golden ${v.name}', (tester) async {
      await pumpCards(
        tester,
        locale: v.locale,
        dark: v.dark,
        cards: const HomeCards(
          suggestion: SetupSuggestion(SetupSuggestionKind.goal),
        ),
        actions: FakeCardActions(),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/goal_question_${v.name}.png'),
      );
    });
  }
}
