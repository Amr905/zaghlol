@Tags(['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/features/budget/application/budget_providers.dart';
import 'package:zaghlol/features/home/application/home_plan_providers.dart';
import 'package:zaghlol/features/insights/domain/overview_models.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../support/golden_matrix.dart';
import 'home_harness.dart';

class _Today extends TodayNotifier {
  @override
  CivilDate build() => CivilDate(2026, 11, 10);
}

void main() {
  for (final v in [...goldenVariants, ...goldenVariantsScaled]) {
    testWidgets('home strip, streak card and hero line golden ${v.name}', (
      tester,
    ) async {
      await pumpHome(
        tester,
        locale: v.locale,
        platform: TargetPlatform.android,
        dark: v.dark,
        textScale: v.textScale,
        value: model(review: 1),
        extraOverrides: <Override>[
          todayProvider.overrideWith(_Today.new),
          homeAfterGoalsProvider.overrideWith((ref) async => true),
          homeNextDueProvider.overrideWith(
            (ref) async => UpcomingDue(
              itemId: 'i1',
              name: 'Synthetic instalment',
              kind: 'installment',
              date: CivilDate(2026, 11, 13),
              amount: egpM(1250),
            ),
          ),
          homeStreakProvider.overrideWith(
            (ref) async => HomeStreak(
              run: 5,
              best: 9,
              dots: const [
                StreakDot.kept,
                StreakDot.kept,
                StreakDot.missed,
                StreakDot.today,
                StreakDot.future,
                StreakDot.future,
                StreakDot.future,
              ],
              weekStart: CivilDate(2026, 11, 7),
            ),
          ),
        ],
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/home_plan_${v.name}.png'),
      );
    });
  }
}
