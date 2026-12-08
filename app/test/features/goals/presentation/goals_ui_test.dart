// T-387: widget tests for S-47, S-48, S-49, the S-40 block and the S-12 goal
// action, in ar and en. Synthetic data; the repository is a recording fake.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/daos/goals_dao.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations.dart';
import 'package:zaghlol/core/ui/z_components.dart';
import 'package:zaghlol/features/transactions/domain/transaction.dart'
    show TxnDirection;
import 'package:zaghlol/features/goals/presentation/goal_card.dart'
    show GoalStatusChip;
import 'package:zaghlol/features/goals/presentation/goal_detail_screen.dart';
import 'package:zaghlol/features/goals/presentation/goal_entry_sheet.dart';
import 'package:zaghlol/features/goals/presentation/goal_form_sheet.dart';
import 'package:zaghlol/features/goals/presentation/goal_view.dart';
import 'package:zaghlol/features/goals/presentation/goals_block.dart';
import 'package:zaghlol/features/goals/presentation/goals_screen.dart';
import 'package:zaghlol/features/goals/presentation/goals_ui_providers.dart';
import 'package:zaghlol/features/goals/presentation/txn_goal_section.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../support/hide_amounts_support.dart';
import 'goals_ui_support.dart';

const _ar = Locale('ar', 'EG');

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 5; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
}

AppLocalizations _l(WidgetTester t, [Type of = Navigator]) =>
    AppLocalizations.of(t.element(find.byType(of).first));

List<Override> _lists(List<GoalView> list, {List<GoalView>? archived}) => [
  goalsOverviewProvider.overrideWith((ref) async => list),
  archivedGoalsProvider.overrideWith((ref) async => archived ?? const []),
];

List<Override> _detail(
  GoalView g, {
  List<GoalHistoryItem> history = const [],
}) => [
  goalViewProvider.overrideWith((ref, id) async => g),
  goalHistoryProvider.overrideWith((ref, id) async => history),
  goalAccountLabelProvider.overrideWith((ref, id) async => 'NBE savings'),
];

void main() {
  group('goal view rules', () {
    test('m-1: saved comes from the repository state when given', () {
      final v = buildGoalView(
        row: row('a', 'A', target: 1000000, linked: 'acc'),
        entries: [deposit(100)],
        schedule: schedule,
        today: today,
        savedOverride: 250000,
      );
      expect(v.saved, 250000);
      expect(v.percent, 25);
      expect(v.counted, isTrue);
    });

    test('status: on track, behind, reached, date passed', () {
      final onTrack = view(
        row('a', 'A', target: 1000000, date: '2027-06-25', planned: 100000),
        [deposit(200000)],
      );
      expect(onTrack.standing, GoalStanding.onTrack);
      final behind = view(
        row('b', 'B', target: 3000000, date: '2027-01-25', planned: 100000),
        [deposit(950000)],
      );
      expect(behind.standing, GoalStanding.behind);
      expect(behind.catchUp, isNotNull);
      final reached = view(row('c', 'C', target: 1000), [deposit(1000)]);
      expect(reached.standing, GoalStanding.reached);
      expect(reached.percent, 100);
      final passed = view(row('d', 'D', target: 1000000, date: '2026-11-01'), [
        deposit(1000),
      ]);
      expect(passed.standing, GoalStanding.datePassed);
      expect(view(row('e', 'E'), const []).standing, GoalStanding.none);
    });

    test('grams parse in integer milligrams', () {
      expect(parseGramsToMg('5'), 5000);
      expect(parseGramsToMg('1.25'), 1250);
      expect(parseGramsToMg('0'), isNull);
      expect(parseGramsToMg('1.2345'), isNull);
      expect(parseGramsToMg('x'), isNull);
      expect(gramsText(1250), '1.25');
      expect(gramsText(5000), '5');
    });
  });

  for (final locale in [const Locale('en'), _ar]) {
    final tag = locale.languageCode;

    group('S-47 list ($tag)', () {
      testWidgets('m-1: a goal on a hidden account says not counted', (
        tester,
      ) async {
        final g = buildGoalView(
          row: row('a', 'Linked', target: 1000000, linked: 'acc'),
          entries: const [],
          schedule: schedule,
          today: today,
          savedOverride: 0,
          counted: false,
        );
        await pumpGoals(
          tester,
          const GoalsScreen(),
          locale: locale,
          overrides: _lists([g]),
        );
        expect(find.text(_l(tester).moneyGoalNotCounted), findsOneWidget);
      });

      testWidgets('shows every goal with status chips and the footer', (
        tester,
      ) async {
        await pumpGoals(
          tester,
          const GoalsScreen(),
          locale: locale,
          overrides: _lists(sampleGoals()),
        );
        final l = _l(tester);
        expect(find.text(l.moneyGoalsTitle), findsOneWidget);
        expect(find.text('Umrah'), findsOneWidget);
        expect(find.text('Phone'), findsOneWidget);
        expect(find.text(l.moneyGoalsStatusOnTrack), findsWidgets);
        expect(find.text(l.moneyGoalsStatusBehind), findsOneWidget);
        expect(find.text(l.moneyGoalsGoldNote), findsWidgets);
        expect(find.text(l.moneyGoalsFooter), findsOneWidget);
        expect(find.text(l.commonGoldBadge), findsNothing);
      });

      testWidgets('empty state offers a new goal', (tester) async {
        await pumpGoals(
          tester,
          const GoalsScreen(),
          locale: locale,
          overrides: _lists(const []),
        );
        final l = _l(tester);
        expect(find.text(l.moneyGoalsEmptyTitle), findsOneWidget);
        expect(find.text(l.moneyGoalsNew), findsWidgets);
      });

      testWidgets('loading shows skeleton cards', (tester) async {
        final never = Completer<List<GoalView>>();
        await pumpGoals(
          tester,
          const GoalsScreen(),
          locale: locale,
          overrides: [goalsOverviewProvider.overrideWith((r) => never.future)],
        );
        expect(find.byKey(const Key('goals-loading')), findsOneWidget);
      });

      testWidgets('error shows the calm banner', (tester) async {
        await pumpGoals(
          tester,
          const GoalsScreen(),
          locale: locale,
          overrides: [
            goalsOverviewProvider.overrideWith(
              (r) async => throw StateError('x'),
            ),
          ],
        );
        expect(find.text(_l(tester).commonErrorLoadFailed), findsOneWidget);
      });

      testWidgets('hidden amounts show **** and keep percentages', (
        tester,
      ) async {
        await pumpGoals(
          tester,
          const GoalsScreen(),
          locale: locale,
          hidden: true,
          overrides: _lists(sampleGoals()),
        );
        // Month counts are not amounts.
        await expectNoAmountDigits(
          tester,
          allowLines: RegExp(r'months left|فاضل'),
        );
        expect(find.textContaining('****'), findsWidgets);
        expect(
          find.textContaining(tag == 'ar' ? '٧١٪' : '71%'),
          findsOneWidget,
        );
      });

      testWidgets('1.3x text scale does not overflow', (tester) async {
        await pumpGoals(
          tester,
          const GoalsScreen(),
          locale: locale,
          scale: 1.3,
          overrides: _lists(sampleGoals()),
          size: const Size(360, 900),
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('touch targets are at least 48 dp', (tester) async {
        await pumpGoals(
          tester,
          const GoalsScreen(),
          locale: locale,
          overrides: _lists(sampleGoals()),
        );
        for (final k in const ['goals-add', 'goals-menu']) {
          final s = tester.getSize(find.byKey(Key(k)));
          expect(s.width, greaterThanOrEqualTo(48));
          expect(s.height, greaterThanOrEqualTo(48));
        }
      });
    });

    group('S-48 detail ($tag)', () {
      final g = sampleGoals().first;

      testWidgets('shows progress, needed vs planned and history', (
        tester,
      ) async {
        await pumpGoals(
          tester,
          GoalDetailScreen(goalId: g.id),
          locale: locale,
          overrides: _detail(
            g,
            history: [
              GoalHistoryItem(
                id: 'e1',
                kind: GoalEntryKind.manual,
                minor: 350000,
                date: CivilDate(2026, 11, 25),
              ),
              GoalHistoryItem(
                id: 'e2',
                kind: GoalEntryKind.withdraw,
                minor: 100000,
                date: CivilDate(2026, 10, 2),
              ),
            ],
          ),
        );
        final l = _l(tester);
        expect(find.byKey(const Key('goal-detail-needed')), findsOneWidget);
        expect(find.text(l.moneyGoalDetailNeeded), findsOneWidget);
        expect(find.text(l.moneyGoalDetailPlanned), findsOneWidget);
        expect(find.text(l.moneyGoalDetailEntryManual), findsOneWidget);
        expect(find.text(l.moneyGoalDetailEntryWithdraw), findsOneWidget);
        expect(find.text(l.moneyGoalDetailAdd), findsOneWidget);
      });

      testWidgets('no entries yet', (tester) async {
        await pumpGoals(
          tester,
          GoalDetailScreen(goalId: g.id),
          locale: locale,
          overrides: _detail(
            view(row('g1', 'Umrah', target: 100000), const []),
          ),
        );
        expect(
          find.text(_l(tester).moneyGoalDetailHistoryEmpty),
          findsOneWidget,
        );
        // Nothing saved: take out is disabled.
        final takeOut = tester.widget<ZButton>(
          find.byKey(const Key('goal-detail-takeout')),
        );
        expect(takeOut.onPressed, isNull);
      });

      testWidgets('linked goal hides manual add and take out', (tester) async {
        final linked = view(row('g1', 'Umrah', target: 100000, linked: 'acc'), [
          deposit(1000),
        ]);
        await pumpGoals(
          tester,
          const GoalDetailScreen(goalId: 'g1'),
          locale: locale,
          overrides: _detail(linked),
        );
        expect(find.byKey(const Key('goal-detail-add')), findsNothing);
        expect(find.textContaining('NBE savings'), findsOneWidget);
      });

      testWidgets('archived is read-only with Restore', (tester) async {
        final repo = FakeGoalsRepo();
        final archived = view(
          row('g1', 'Umrah', target: 100000, status: GoalStatus.archived),
          const [],
        );
        await pumpGoals(
          tester,
          const GoalDetailScreen(goalId: 'g1'),
          locale: locale,
          repo: repo,
          overrides: _detail(archived),
        );
        expect(find.byKey(const Key('goal-detail-add')), findsNothing);
        await tester.tap(find.byKey(const Key('goal-detail-restore')));
        await tester.pump();
        expect(repo.calls, ['reactivate:g1']);
      });

      testWidgets('Free user adding to a gold goal meets the paywall', (
        tester,
      ) async {
        final paywall = <String>[];
        final gold = sampleGoals()[2];
        await pumpGoals(
          tester,
          GoalDetailScreen(goalId: gold.id),
          locale: locale,
          paywall: paywall,
          overrides: _detail(gold),
        );
        await tester.tap(find.byKey(const Key('goal-detail-add')));
        await _settle(tester);
        expect(paywall, ['investmentAssets']);
        expect(find.byKey(const Key('goal-entry-amount')), findsNothing);
      });

      testWidgets('m-6: Free user cannot delete a gold goal entry', (
        tester,
      ) async {
        final gold = sampleGoals()[2];
        final items = [
          GoalHistoryItem(
            id: 'e1',
            kind: GoalEntryKind.manual,
            minor: 5000,
            date: CivilDate(2026, 11, 25),
          ),
        ];
        await pumpGoals(
          tester,
          GoalDetailScreen(goalId: gold.id),
          locale: locale,
          overrides: _detail(gold, history: items),
        );
        expect(find.byType(Dismissible), findsNothing);
      });

      testWidgets('m-6: Gold user can still delete it', (tester) async {
        final gold = sampleGoals()[2];
        final items = [
          GoalHistoryItem(
            id: 'e1',
            kind: GoalEntryKind.manual,
            minor: 5000,
            date: CivilDate(2026, 11, 25),
          ),
        ];
        await pumpGoals(
          tester,
          GoalDetailScreen(goalId: gold.id),
          locale: locale,
          gold: true,
          overrides: _detail(gold, history: items),
        );
        await tester.pump();
        expect(find.byType(Dismissible), findsOneWidget);
      });

      testWidgets('hidden amounts mask the figures', (tester) async {
        await pumpGoals(
          tester,
          GoalDetailScreen(goalId: g.id),
          locale: locale,
          hidden: true,
          overrides: _detail(g),
        );
        await expectNoAmountDigits(tester);
      });

      testWidgets('not found shows the calm banner', (tester) async {
        await pumpGoals(
          tester,
          const GoalDetailScreen(goalId: 'zz'),
          locale: locale,
          overrides: [goalViewProvider.overrideWith((r, i) async => null)],
        );
        expect(find.text(_l(tester).commonErrorLoadFailed), findsOneWidget);
      });
    });

    group('put-aside and take-out sheet ($tag)', () {
      final g = sampleGoals().first;

      Future<FakeGoalsRepo> open(WidgetTester tester, GoalEntryAction a) async {
        final repo = FakeGoalsRepo();
        await pumpGoals(
          tester,
          Builder(
            builder: (c) => TextButton(
              onPressed: () =>
                  unawaited(showGoalEntrySheet(c, goal: g, action: a)),
              child: const Text('open'),
            ),
          ),
          locale: locale,
          repo: repo,
        );
        await tester.tap(find.text('open'));
        await _settle(tester);
        return repo;
      }

      testWidgets('put aside: save stays disabled until valid, then records', (
        tester,
      ) async {
        final repo = await open(tester, GoalEntryAction.putAside);
        Finder save() =>
            find.widgetWithText(ZButton, _l(tester).commonActionSave);
        expect(tester.widget<ZButton>(save()).onPressed, isNull);
        await tester.enterText(
          find.byKey(const Key('goal-entry-amount')),
          '500',
        );
        await tester.pump();
        await tester.tap(save());
        await _settle(tester);
        expect(repo.calls, ['add:g1:50000']);
      });

      testWidgets('take out more than saved is refused before saving', (
        tester,
      ) async {
        final repo = await open(tester, GoalEntryAction.takeOut);
        await tester.enterText(
          find.byKey(const Key('goal-entry-amount')),
          '99999',
        );
        await tester.pump();
        expect(find.text(_l(tester).moneyGoalDetailTooMuch), findsOneWidget);
        expect(repo.calls, isEmpty);
      });

      testWidgets('a repository refusal shows a calm message', (tester) async {
        final repo = await open(tester, GoalEntryAction.putAside);
        repo.failWith = GoalWriteException(GoalWriteException.notFound);
        await tester.enterText(find.byKey(const Key('goal-entry-amount')), '5');
        await tester.pump();
        await tester.tap(
          find.widgetWithText(ZButton, _l(tester).commonActionSave),
        );
        await _settle(tester);
        expect(find.text(_l(tester).moneyGoalDetailFailed), findsOneWidget);
      });
    });

    group('S-49 form ($tag)', () {
      Future<FakeGoalsRepo> open(
        WidgetTester tester, {
        GoalView? goal,
        bool gold = false,
        List<String>? paywall,
      }) async {
        final repo = FakeGoalsRepo();
        await pumpGoals(
          tester,
          Builder(
            builder: (c) => TextButton(
              onPressed: () => unawaited(showGoalFormSheet(c, goal: goal)),
              child: const Text('open'),
            ),
          ),
          locale: locale,
          repo: repo,
          gold: gold,
          paywall: paywall,
          size: const Size(390, 1400),
        );
        await tester.tap(find.text('open'));
        await _settle(tester);
        return repo;
      }

      Finder save(WidgetTester t) =>
          find.widgetWithText(ZButton, _l(t).commonActionSave);

      testWidgets('save is disabled until name and target are valid', (
        tester,
      ) async {
        final repo = await open(tester);
        expect(tester.widget<ZButton>(save(tester)).onPressed, isNull);
        await tester.enterText(find.byKey(const Key('goal-form-name')), 'Trip');
        await tester.pump();
        expect(tester.widget<ZButton>(save(tester)).onPressed, isNull);
        await tester.enterText(
          find.byKey(const Key('goal-form-target')),
          '1000',
        );
        await tester.pump();
        expect(tester.widget<ZButton>(save(tester)).onPressed, isNotNull);
        await tester.ensureVisible(save(tester));
        await tester.tap(save(tester));
        await _settle(tester);
        expect(repo.calls, ['create:Trip:100000:0:true']);
      });

      testWidgets('name length is capped at 30 and an empty name is invalid', (
        tester,
      ) async {
        await open(tester);
        await tester.enterText(
          find.byKey(const Key('goal-form-name')),
          'x' * 40,
        );
        await tester.pump();
        final field = tester.widget<TextField>(
          find.byKey(const Key('goal-form-name')),
        );
        expect(field.controller!.text.length, 30);
        await tester.enterText(find.byKey(const Key('goal-form-name')), '   ');
        await tester.pump();
        expect(find.text(_l(tester).moneyGoalFormNameInvalid), findsOneWidget);
      });

      testWidgets('zero target shows the validation line', (tester) async {
        await open(tester);
        await tester.enterText(find.byKey(const Key('goal-form-name')), 'Trip');
        await tester.enterText(find.byKey(const Key('goal-form-target')), '0');
        await tester.pump();
        expect(
          find.text(_l(tester).moneyGoalFormTargetInvalid),
          findsOneWidget,
        );
        expect(tester.widget<ZButton>(save(tester)).onPressed, isNull);
      });

      testWidgets('a name already in use shows the typed refusal', (
        tester,
      ) async {
        final repo = await open(tester);
        repo.failWith = GoalWriteException(GoalWriteException.nameTaken);
        await tester.enterText(find.byKey(const Key('goal-form-name')), 'Trip');
        await tester.enterText(
          find.byKey(const Key('goal-form-target')),
          '1000',
        );
        await tester.pump();
        await tester.ensureVisible(save(tester));
        await tester.tap(save(tester));
        await _settle(tester);
        expect(find.text(_l(tester).moneyGoalFormNameTaken), findsOneWidget);
      });

      testWidgets('Free user choosing gold grams meets the paywall', (
        tester,
      ) async {
        final paywall = <String>[];
        await open(tester, paywall: paywall);
        await tester.tap(find.textContaining(_l(tester).moneyGoalFormTypeGold));
        await _settle(tester);
        expect(paywall, ['investmentAssets']);
        expect(find.text(_l(tester).moneyGoalFormTypeAmount), findsOneWidget);
      });

      testWidgets('Gold user creates a gold-gram goal', (tester) async {
        final repo = await open(tester, gold: true);
        await tester.tap(find.textContaining(_l(tester).moneyGoalFormTypeGold));
        await _settle(tester);
        await tester.enterText(
          find.byKey(const Key('goal-form-name')),
          'Pound',
        );
        await tester.enterText(find.byKey(const Key('goal-form-target')), '8');
        await tester.pump();
        await tester.ensureVisible(save(tester));
        await tester.tap(save(tester));
        await _settle(tester);
        expect(repo.calls, ['createGold:Pound:21:8000']);
      });

      testWidgets('m-2: editing a gold goal saves a changed grams plan', (
        tester,
      ) async {
        final repo = await open(tester, goal: sampleGoals()[2], gold: true);
        await tester.enterText(
          find.byKey(const Key('goal-form-planned')),
          '0.5',
        );
        await tester.pump();
        await tester.ensureVisible(save(tester));
        await tester.tap(save(tester));
        await _settle(tester);
        expect(repo.calls, contains('goldAmounts:g3:8000:500'));
      });

      testWidgets('edit mode offers archive and delete; delete confirms', (
        tester,
      ) async {
        final repo = await open(tester, goal: sampleGoals().first);
        final l = _l(tester);
        expect(find.text(l.moneyGoalFormEditTitle), findsOneWidget);
        await tester.ensureVisible(find.text(l.moneyGoalFormDelete));
        await tester.tap(find.text(l.moneyGoalFormDelete));
        await _settle(tester);
        expect(find.text(l.moneyGoalFormDeleteBody), findsOneWidget);
        await tester.tap(find.text(l.moneyGoalFormDelete).last);
        await _settle(tester);
        expect(repo.calls, ['delete:g1']);
      });

      testWidgets('a goal with savings keeps its currency', (tester) async {
        await open(tester, goal: sampleGoals().first);
        expect(
          find.textContaining(
            _l(tester).moneyGoalFormCurrencyLocked('X').split('X').first.trim(),
          ),
          findsOneWidget,
        );
      });
    });
  }

  group('T-428 goal fixes', () {
    for (final locale in const [Locale('en'), _ar]) {
      final tag = locale.languageCode;

      testWidgets('$tag: gold goal has no tier badge and one sentence', (
        tester,
      ) async {
        final g = view(
          row(
            'g',
            'Ring',
            unit: GoalUnit.gold,
            currency: null,
            karat: 21,
            target: 8000,
          ),
          [deposit(5000)],
        );
        await pumpGoals(
          tester,
          const GoalsScreen(),
          locale: locale,
          overrides: _lists([g]),
        );
        final l = _l(tester);
        expect(find.text(l.commonGoldBadge), findsNothing);
        final digits = tag == 'ar' ? '٢١' : '21';
        final line = l.moneyGoalGoldLine(
          digits,
          l.commonUnitGrams(tag == 'ar' ? '٥' : '5'),
        );
        expect(find.text(line), findsOneWidget);
        if (tag == 'ar') expect(line, contains('دهب'));
      });

      testWidgets('$tag: target date shows the year when not this year', (
        tester,
      ) async {
        final g = view(row('g', 'Car', target: 100000, date: '2027-12-31'), [
          deposit(1000),
        ]);
        await pumpGoals(
          tester,
          const GoalDetailScreen(goalId: 'g'),
          locale: locale,
          overrides: _detail(g),
        );
        await tester.scrollUntilVisible(
          find.textContaining(tag == 'ar' ? 'الميعاد' : 'Target'),
          100,
          scrollable: find.byType(Scrollable).first,
        );
        final text = tester
            .widgetList<Text>(
              find.textContaining(tag == 'ar' ? 'الميعاد' : 'Target'),
            )
            .first
            .data!;
        expect(text, contains(tag == 'ar' ? '٢٠٢٧' : '2027'));
      });

      testWidgets('$tag: same-year target date stays short', (tester) async {
        final g = view(row('g', 'Car', target: 100000, date: '2026-12-31'), [
          deposit(1000),
        ]);
        await pumpGoals(
          tester,
          const GoalDetailScreen(goalId: 'g'),
          locale: locale,
          overrides: _detail(g),
        );
        final text = tester
            .widgetList<Text>(
              find.textContaining(tag == 'ar' ? 'الميعاد' : 'Target'),
            )
            .first
            .data!;
        expect(text, isNot(contains(tag == 'ar' ? '٢٠٢٦' : '2026')));
      });

      testWidgets('$tag: edit sheet pre-fills grouped, in user digits', (
        tester,
      ) async {
        final g = view(
          row(
            'g',
            'Car',
            target: 10000000,
            date: '2027-11-30',
            planned: 300000,
          ),
          [deposit(1000)],
        );
        await pumpGoals(
          tester,
          Builder(
            builder: (c) => TextButton(
              onPressed: () => unawaited(showGoalFormSheet(c, goal: g)),
              child: const Text('open'),
            ),
          ),
          locale: locale,
          size: const Size(390, 1400),
        );
        await tester.tap(find.text('open'));
        await _settle(tester);
        String field(String k) =>
            tester.widget<TextField>(find.byKey(Key(k))).controller!.text;
        final target = field('goal-form-target');
        final planned = field('goal-form-planned');
        if (tag == 'ar') {
          expect(target, '١٠٠\u066C٠٠٠');
          expect(planned, '٣\u066C٠٠٠');
        } else {
          expect(target, '100,000');
          expect(planned, '3,000');
        }
        // The currency shows once (the menu), not as a field suffix.
        expect(
          tester
              .widget<TextField>(find.byKey(const Key('goal-form-target')))
              .decoration!
              .suffixText,
          isNull,
        );
      });
    }

    testWidgets('edit sheet saves a pre-filled amount unchanged', (
      tester,
    ) async {
      final repo = FakeGoalsRepo();
      final g = view(row('g1', 'Car', target: 10000000, planned: 300000), [
        deposit(1000),
      ]);
      await pumpGoals(
        tester,
        Builder(
          builder: (c) => TextButton(
            onPressed: () => unawaited(showGoalFormSheet(c, goal: g)),
            child: const Text('open'),
          ),
        ),
        repo: repo,
        size: const Size(390, 1400),
      );
      await tester.tap(find.text('open'));
      await _settle(tester);
      await tester.enterText(
        find.byKey(const Key('goal-form-planned')),
        '4,000',
      );
      await _settle(tester);
      final l = _l(tester);
      await tester.tap(find.widgetWithText(ZButton, l.commonActionSave));
      await _settle(tester);
      expect(repo.calls, contains('amounts:g1:10000000:400000'));
    });

    test('archived goals carry no pace standing', () {
      final v = view(
        row(
          'a',
          'A',
          target: 3000000,
          date: '2027-01-25',
          planned: 100000,
          status: GoalStatus.archived,
        ),
        [deposit(950000)],
      );
      expect(v.standing, GoalStanding.none);
    });

    testWidgets('archived goal shows no status badge', (tester) async {
      final g = view(
        row(
          'g1',
          'Car',
          target: 100000,
          date: '2027-06-25',
          status: GoalStatus.archived,
        ),
        [deposit(1000)],
      );
      await pumpGoals(
        tester,
        const GoalDetailScreen(goalId: 'g1'),
        overrides: _detail(g),
      );
      expect(find.byType(GoalStatusChip), findsNothing);
    });
  });

  group('S-40 block', () {
    testWidgets('no goals: one row that starts a goal', (tester) async {
      await pumpGoals(
        tester,
        const Scaffold(body: GoalsBlock()),
        overrides: _lists(const []),
      );
      expect(find.byKey(const Key('goals-block-empty')), findsOneWidget);
      expect(find.text(_l(tester).moneyGoalsBlockStart), findsOneWidget);
    });

    testWidgets('with goals: total, two rows and See all', (tester) async {
      await pumpGoals(
        tester,
        const Scaffold(body: GoalsBlock()),
        locale: _ar,
        overrides: _lists(sampleGoals()),
      );
      expect(find.byKey(const Key('goals-block')), findsOneWidget);
      expect(find.text('Umrah'), findsOneWidget);
      expect(find.text('Phone'), findsOneWidget);
      expect(find.text('Gold pound'), findsNothing);
      expect(find.text(_l(tester).moneyGoalsSeeAll), findsOneWidget);
    });

    testWidgets('m-3: one gold line per karat, never summed', (tester) async {
      GoalView gold(String id, int karat, int mg) => view(
        row(
          id,
          'G$id',
          unit: GoalUnit.gold,
          currency: null,
          karat: karat,
          target: 8000,
        ),
        [deposit(mg)],
      );
      await pumpGoals(
        tester,
        const Scaffold(body: GoalsBlock()),
        overrides: _lists([gold('1', 21, 5000), gold('2', 24, 2000)]),
      );
      final l = _l(tester);
      // T-428: the metal's own wording, never the Gold tier badge.
      expect(find.text(l.commonGoldBadge), findsNothing);
      expect(
        find.textContaining(l.moneyGoalFormKarat('21'), findRichText: true),
        findsOneWidget,
      );
      expect(
        find.textContaining(l.moneyGoalFormKarat('24'), findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('shows nothing while loading', (tester) async {
      final never = Completer<List<GoalView>>();
      await pumpGoals(
        tester,
        const Scaffold(body: GoalsBlock()),
        overrides: [goalsOverviewProvider.overrideWith((r) => never.future)],
      );
      expect(find.byKey(const Key('goals-block')), findsNothing);
      expect(find.byKey(const Key('goals-block-empty')), findsNothing);
    });
  });

  group('S-12 goal action', () {
    Widget section({TxnDirection d = TxnDirection.transferOut, String? cat}) =>
        Scaffold(
          body: TxnGoalSection(
            transactionId: 't1',
            currency: egp,
            direction: d,
            categoryId: cat,
          ),
        );

    testWidgets('put towards a goal lists same-currency goals and assigns', (
      tester,
    ) async {
      final repo = FakeGoalsRepo();
      final usdGoal = view(
        row('u', 'Dollars', currency: 'USD', target: 100000),
        const [],
      );
      await pumpGoals(
        tester,
        section(),
        repo: repo,
        overrides: [
          ..._lists([...sampleGoals(), usdGoal]),
          txnGoalProvider.overrideWith((r, id) async => null),
        ],
      );
      await tester.tap(find.byKey(const Key('txn-goal-put')));
      await _settle(tester);
      expect(find.text('Umrah'), findsOneWidget);
      expect(find.text('Dollars'), findsNothing);
      expect(find.text('Gold pound'), findsNothing);
      await tester.tap(find.text('Umrah'));
      await _settle(tester);
      expect(repo.calls, ['assign:g1:t1']);
    });

    testWidgets('m-4: a failing goals read shows the calm message', (
      tester,
    ) async {
      await pumpGoals(
        tester,
        section(),
        overrides: [
          goalsOverviewProvider.overrideWith(
            (ref) async => throw StateError('x'),
          ),
          txnGoalProvider.overrideWith((r, id) async => null),
        ],
      );
      await tester.tap(find.byKey(const Key('txn-goal-put')));
      await _settle(tester);
      expect(tester.takeException(), isNull);
      expect(
        find.text(_l(tester).transactionsDetailGoalFailed),
        findsOneWidget,
      );
    });

    testWidgets('a refusal says nothing changed', (tester) async {
      final repo = FakeGoalsRepo()..failWith = StateError('already in a goal');
      await pumpGoals(
        tester,
        section(),
        repo: repo,
        overrides: [
          ..._lists(sampleGoals()),
          txnGoalProvider.overrideWith((r, id) async => null),
        ],
      );
      await tester.tap(find.byKey(const Key('txn-goal-put')));
      await _settle(tester);
      await tester.tap(find.text('Umrah'));
      await _settle(tester);
      expect(
        find.text(_l(tester).transactionsDetailGoalFailed),
        findsOneWidget,
      );
    });

    testWidgets('no goal in this currency says so', (tester) async {
      await pumpGoals(
        tester,
        section(),
        overrides: [
          ..._lists(const []),
          txnGoalProvider.overrideWith((r, id) async => null),
        ],
      );
      await tester.tap(find.byKey(const Key('txn-goal-put')));
      await _settle(tester);
      expect(find.text(_l(tester).transactionsDetailGoalNone), findsOneWidget);
    });

    testWidgets('a plain expense shows no goal section (M-1)', (tester) async {
      await pumpGoals(
        tester,
        section(d: TxnDirection.expense, cat: 'food'),
        overrides: [
          ..._lists(sampleGoals()),
          txnGoalProvider.overrideWith((r, id) async => null),
        ],
      );
      expect(find.byKey(const Key('txn-goal-section')), findsNothing);
    });

    testWidgets('a Savings expense and a transfer out show the action', (
      tester,
    ) async {
      await pumpGoals(
        tester,
        section(d: TxnDirection.expense, cat: 'sys:savings'),
        overrides: [
          ..._lists(sampleGoals()),
          txnGoalProvider.overrideWith((r, id) async => null),
        ],
      );
      expect(find.byKey(const Key('txn-goal-put')), findsOneWidget);
    });

    testWidgets('an assigned transaction shows the chip and can be removed', (
      tester,
    ) async {
      final repo = FakeGoalsRepo();
      final g = sampleGoals().first;
      await pumpGoals(
        tester,
        section(),
        repo: repo,
        overrides: [
          ..._lists(sampleGoals()),
          txnGoalProvider.overrideWith(
            (r, id) async => const TxnGoalLink(entryId: 'e9', goalId: 'g1'),
          ),
          goalViewProvider.overrideWith((r, id) async => g),
        ],
      );
      expect(find.byKey(const Key('txn-goal-chip')), findsOneWidget);
      await tester.tap(find.byKey(const Key('txn-goal-remove')));
      await tester.pump();
      expect(repo.calls, ['deleteEntry:e9']);
    });

    testWidgets('an income transaction shows nothing', (tester) async {
      await pumpGoals(
        tester,
        section(d: TxnDirection.income),
        overrides: _lists(sampleGoals()),
      );
      expect(find.byKey(const Key('txn-goal-section')), findsNothing);
    });
  });
}
