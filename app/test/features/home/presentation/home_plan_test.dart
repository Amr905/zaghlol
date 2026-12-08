// T-393: next-due strip, streak card, hero "after bills and goals" line.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/features/budget/application/budget_providers.dart';
import 'package:zaghlol/features/forecast/presentation/forecast_screen.dart';
import 'package:zaghlol/features/home/application/home_plan_providers.dart';
import 'package:zaghlol/features/home/application/home_read_model.dart';
import 'package:zaghlol/features/home/presentation/home_plan_cards.dart';
import 'package:zaghlol/features/insights/domain/overview_models.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../support/hide_amounts_support.dart';
import 'home_harness.dart';

const _ar = Locale('ar', 'EG');
const _en = Locale('en');

class _Today extends TodayNotifier {
  @override
  CivilDate build() => CivilDate(2026, 11, 10);
}

UpcomingDue due({int day = 13}) => UpcomingDue(
  itemId: 'i1',
  name: 'Synthetic instalment',
  kind: 'installment',
  date: CivilDate(2026, 11, day),
  amount: egpM(1250),
);

HomeStreak streak({int run = 5, int best = 9}) => HomeStreak(
  run: run,
  best: best,
  dots: const [
    StreakDot.kept,
    StreakDot.kept,
    StreakDot.kept,
    StreakDot.today,
    StreakDot.future,
    StreakDot.future,
    StreakDot.future,
  ],
  weekStart: CivilDate(2026, 11, 7),
);

List<Override> plan({
  UpcomingDue? next,
  HomeStreak? streakValue,
  bool afterGoals = false,
}) => [
  todayProvider.overrideWith(_Today.new),
  homeNextDueProvider.overrideWith((ref) async => next),
  homeStreakProvider.overrideWith((ref) async => streakValue),
  homeAfterGoalsProvider.overrideWith((ref) async => afterGoals),
];

Future<void> pump(
  WidgetTester tester, {
  Locale locale = _en,
  UpcomingDue? next,
  HomeStreak? streakValue,
  bool afterGoals = false,
  double scale = 1.0,
  bool hidden = false,
  bool dark = false,
  HomeModel? model0,
  Set<String> filter = const {},
}) => pumpHome(
  tester,
  locale: locale,
  platform: TargetPlatform.android,
  value: model0 ?? model(review: 1),
  textScale: scale,
  dark: dark,
  filter: filter,
  hideAmounts: HideAmountsHarness(hidden: hidden),
  extraOverrides: [
    ...plan(next: next, streakValue: streakValue, afterGoals: afterGoals),
  ],
);

void main() {
  for (final locale in [_ar, _en]) {
    final l = locale.languageCode;
    for (final scale in [1.0, 1.3]) {
      testWidgets('strip and card show, no overflow ($l x$scale)', (
        tester,
      ) async {
        await pump(
          tester,
          locale: locale,
          next: due(),
          streakValue: streak(),
          scale: scale,
        );
        expect(find.byKey(const ValueKey('home-next-due')), findsOneWidget);
        expect(find.byKey(const ValueKey('home-streak')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('en copy: strip label with days, streak title and best', (
    tester,
  ) async {
    await pump(tester, next: due(), streakValue: streak());
    expect(find.text('Next: Synthetic instalment in 3 days'), findsOneWidget);
    expect(find.textContaining('1,250'), findsWidgets);
    expect(find.text('5 days in a row under your limit'), findsOneWidget);
    expect(find.text('Your best: 9'), findsOneWidget);
  });

  testWidgets('ar: strip and streak use Arabic-Indic digits', (tester) async {
    await pump(tester, locale: _ar, next: due(), streakValue: streak());
    expect(find.textContaining('٣'), findsWidgets);
    expect(find.textContaining('٢٥٠'), findsWidgets);
  });

  testWidgets('hide amounts masks the strip amount', (tester) async {
    await pump(tester, next: due(), streakValue: streak(), hidden: true);
    expect(find.textContaining('1,250'), findsNothing);
    final strip = find.byKey(const ValueKey('home-next-due'));
    expect(
      find.descendant(of: strip, matching: find.textContaining('****')),
      findsOneWidget,
    );
  });

  testWidgets('streak zero reads neutral, no best line', (tester) async {
    await pump(tester, streakValue: streak(run: 0, best: 0));
    expect(find.text('A new run starts today'), findsOneWidget);
    expect(find.textContaining('best'), findsNothing);
  });

  testWidgets('best equal to the run is still shown; only one best line', (
    tester,
  ) async {
    await pump(tester, streakValue: streak(run: 9, best: 9));
    expect(find.text('Your best: 9'), findsOneWidget);
  });

  testWidgets('dots carry weekday semantics, today is open', (tester) async {
    await pump(tester, streakValue: streak());
    final handle = tester.ensureSemantics();
    expect(find.bySemanticsLabel(RegExp('under your limit')), findsWidgets);
    expect(find.bySemanticsLabel(RegExp('today, still open')), findsOneWidget);
    handle.dispose();
  });

  testWidgets('targets are at least 48 dp tall', (tester) async {
    await pump(tester, next: due(), streakValue: streak());
    for (final k in ['home-next-due', 'home-streak']) {
      expect(
        tester.getSize(find.byKey(ValueKey(k))).height,
        greaterThanOrEqualTo(48),
      );
    }
  });

  testWidgets('tap on the card opens the rule sheet with a Preferences link', (
    tester,
  ) async {
    await pump(tester, streakValue: streak());
    await tester.tap(find.byKey(const ValueKey('home-streak')));
    await tester.pumpAndSettle();
    expect(
      find.text('A day counts when you spend at or under your daily limit.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('streak-open-prefs')), findsOneWidget);
  });

  testWidgets('streak card reads as a button with a hint', (tester) async {
    final h = tester.ensureSemantics();
    await pump(tester, streakValue: streak());
    final hinted = find.byWidgetPredicate(
      (w) =>
          w is Semantics &&
          w.properties.hint == 'Double tap to see how the streak works' &&
          w.properties.button == true,
    );
    expect(
      find.descendant(of: find.byType(StreakCardView), matching: hinted),
      findsOneWidget,
    );
    h.dispose();
  });

  group('hidden states', () {
    testWidgets('nothing due and streak off: neither shows', (tester) async {
      await pump(tester);
      expect(find.byKey(const ValueKey('home-next-due')), findsNothing);
      expect(find.byKey(const ValueKey('home-streak')), findsNothing);
    });

    testWidgets('scanning hides both', (tester) async {
      await pump(
        tester,
        next: due(),
        streakValue: streak(),
        model0: model(scanning: true),
      );
      expect(find.byKey(const ValueKey('home-next-due')), findsNothing);
      expect(find.byKey(const ValueKey('home-streak')), findsNothing);
    });

    testWidgets('empty state hides both', (tester) async {
      await pump(
        tester,
        next: due(),
        streakValue: streak(),
        model0: model(recent: const []),
      );
      expect(find.byKey(const ValueKey('home-next-due')), findsNothing);
      expect(find.byKey(const ValueKey('home-streak')), findsNothing);
    });

    testWidgets('a card filter hides both', (tester) async {
      await pump(
        tester,
        next: due(),
        streakValue: streak(),
        filter: {'a1'},
        model0: model(filter: {'a1'}),
      );
      expect(find.byKey(const ValueKey('home-next-due')), findsNothing);
      expect(find.byKey(const ValueKey('home-streak')), findsNothing);
    });

    testWidgets('no budget hides both', (tester) async {
      await pump(
        tester,
        next: due(),
        streakValue: streak(),
        model0: model(currencies: [figs(egp, safe: null)]),
      );
      expect(find.byKey(const ValueKey('home-next-due')), findsNothing);
      expect(find.byKey(const ValueKey('home-streak')), findsNothing);
    });
  });

  group('hero support line', () {
    testWidgets('says "after bills and goals" only when goals set aside', (
      tester,
    ) async {
      await pump(tester, afterGoals: true);
      expect(find.textContaining('After bills and goals · '), findsOneWidget);
    });

    testWidgets('unchanged without goals', (tester) async {
      await pump(tester);
      expect(find.textContaining('After bills and goals'), findsNothing);
      expect(find.textContaining('to payday'), findsOneWidget);
    });

    testWidgets('ar line', (tester) async {
      await pump(tester, locale: _ar, afterGoals: true);
      expect(find.textContaining('بعد الفواتير والحصّالة'), findsOneWidget);
    });
  });

  testWidgets('strip tap opens the forecast screen (S-26)', (tester) async {
    await pump(tester, next: due());
    await tester.tap(find.byKey(const ValueKey('home-next-due')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(ForecastScreen), findsOneWidget);
  });
}
