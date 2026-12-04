// T-387: shared harness for the goals UI tests. No database: the repository
// is a recording fake; views are built with the real `buildGoalView`.

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart';
import 'package:zaghlol/core/db/daos/goals_dao.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations.dart';
import 'package:zaghlol/core/theme/app_theme.dart';
import 'package:zaghlol/features/budget/application/budget_providers.dart';
import 'package:zaghlol/features/gold/application/gating.dart';
import 'package:zaghlol/features/goals/data/goals_providers.dart';
import 'package:zaghlol/features/goals/data/goals_repository.dart';
import 'package:zaghlol/features/goals/presentation/goal_view.dart';
import 'package:zaghlol/features/transactions/data/transactions_providers.dart'
    show clockProvider;
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../support/golden_matrix.dart';
import '../../../support/hide_amounts_support.dart';

final egp = Currency.of('EGP');
final today = CivilDate(2026, 12, 4);
final schedule = PaydaySchedule([PaydayEra(null, 25)]);

GoalRow row(
  String id,
  String name, {
  String icon = 'savings',
  String unit = GoalUnit.money,
  String? currency = 'EGP',
  int? karat,
  int? target,
  String? date,
  int planned = 0,
  int reserve = 1,
  String? linked,
  String status = GoalStatus.active,
}) => GoalRow(
  id: id,
  name: name,
  icon: icon,
  unit: unit,
  currency: currency,
  karat: karat,
  targetMinor: target,
  targetDate: date,
  plannedMinor: planned,
  reserve: reserve,
  linkedAccountId: linked,
  status: status,
  sortOrder: 0,
  reachedAt: null,
  createdAt: 0,
  updatedAt: 0,
);

GoalEntry deposit(int minor, [CivilDate? d]) => GoalEntry(
  date: d ?? CivilDate(2026, 11, 25),
  kind: GoalEntryKind.manual,
  minor: minor,
);

GoalView view(GoalRow r, List<GoalEntry> e) =>
    buildGoalView(row: r, entries: e, schedule: schedule, today: today);

/// Umrah on track, a phone behind, a gold-gram goal (Mockup plan-07).
List<GoalView> sampleGoals() => [
  view(
    row(
      'g1',
      'Umrah',
      icon: 'flight',
      target: 4500000,
      date: '2027-02-25',
      planned: 350000,
    ),
    [deposit(3200000)],
  ),
  view(
    row(
      'g2',
      'Phone',
      icon: 'phone',
      target: 3000000,
      date: '2027-01-25',
      planned: 100000,
    ),
    [deposit(950000)],
  ),
  view(
    row(
      'g3',
      'Gold pound',
      icon: 'gold',
      unit: GoalUnit.gold,
      currency: null,
      karat: 21,
      target: 8000,
      planned: 0,
    ),
    [deposit(5000)],
  ),
];

/// Records every call; throws [failWith] when set.
class FakeGoalsRepo implements GoalsRepository {
  final calls = <String>[];
  Object? failWith;

  Future<void> _rec(String c) async {
    calls.add(c);
    if (failWith != null) throw failWith!;
  }

  @override
  Future<String> createMoneyGoal({
    required String name,
    required String icon,
    Money? target,
    required Money planned,
    String? targetDate,
    bool reserve = true,
    String? linkedAccountId,
  }) async {
    await _rec('create:$name:${target?.minor}:${planned.minor}:$reserve');
    return 'new';
  }

  @override
  Future<String> createGoldGoal({
    required String name,
    required String icon,
    required int karat,
    int? targetMilligrams,
    int plannedMilligrams = 0,
    String? targetDate,
  }) async {
    await _rec('createGold:$name:$karat:$targetMilligrams');
    return 'newGold';
  }

  @override
  Future<void> editDetails(
    String id, {
    String? name,
    String? icon,
    Value<String?> targetDate = const Value.absent(),
    bool? reserve,
    Value<String?> linkedAccountId = const Value.absent(),
  }) => _rec('edit:$id:$name:$reserve');

  @override
  Future<void> setMoneyAmounts(
    String id, {
    Money? target,
    required Money planned,
  }) => _rec('amounts:$id:${target?.minor}:${planned.minor}');

  @override
  Future<void> setGoldAmounts(
    String id, {
    int? targetMilligrams,
    required int plannedMilligrams,
  }) => _rec('goldAmounts:$id:$targetMilligrams:$plannedMilligrams');

  @override
  Future<void> archive(String id) => _rec('archive:$id');

  @override
  Future<void> reactivate(String id) => _rec('reactivate:$id');

  @override
  Future<void> delete(String id) => _rec('delete:$id');

  @override
  Future<void> deleteEntry(String entryId) => _rec('deleteEntry:$entryId');

  @override
  Future<void> addManual(String goalId, Money amount, {CivilDate? date}) =>
      _rec('add:$goalId:${amount.minor}');

  @override
  Future<void> withdraw(String goalId, Money amount, {CivilDate? date}) =>
      _rec('withdraw:$goalId:${amount.minor}');

  @override
  Future<void> addGoldManual(
    String goalId,
    int milligrams, {
    CivilDate? date,
  }) => _rec('addGold:$goalId:$milligrams');

  @override
  Future<void> assignTransaction(String goalId, String txnId) =>
      _rec('assign:$goalId:$txnId');

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class GoldNotifier extends EntitlementNotifier {
  @override
  EntitlementState build() {
    Future.microtask(() => applyVerified(verified: true, status: 'active'));
    return EntitlementState.free;
  }
}

/// Pumps [child] with the goals providers faked. [paywall] collects the
/// capability names the app would open the paywall for.
Future<void> pumpGoals(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('en'),
  bool dark = false,
  double scale = 1.0,
  bool hidden = false,
  bool gold = false,
  FakeGoalsRepo? repo,
  List<String>? paywall,
  List<Override> overrides = const [],
  Size size = const Size(390, 1600),
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final fake = repo ?? FakeGoalsRepo();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...HideAmountsHarness(hidden: hidden).overrides,
        goalsEnabledProvider.overrideWithValue(true),
        goalsRepositoryProvider.overrideWith((ref) async => fake),
        paydayScheduleProvider.overrideWith((ref) async => schedule),
        clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 4, 10)),
        if (gold) entitlementStateProvider.overrideWith(GoldNotifier.new),
        if (paywall != null)
          paywallTriggerProvider.overrideWithValue((c) => paywall.add(c.name)),
        ...overrides,
      ],
      child: MaterialApp(
        locale: locale,
        theme: ZaghlolTheme.light,
        darkTheme: ZaghlolTheme.dark,
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (c, w) => MediaQuery(
          data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
          child: w!,
        ),
        home: child,
      ),
    ),
  );
  if (gold) {
    // Providers are lazy: build the entitlement now so it turns Gold.
    ProviderScope.containerOf(tester.element(find.byType(MaterialApp)))
        .read(entitlementStateProvider);
  }
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> pumpVariant(
  WidgetTester tester,
  Widget child,
  GoldenVariant v, {
  bool hidden = true,
  List<Override> overrides = const [],
}) => pumpGoals(
  tester,
  child,
  locale: v.locale,
  dark: v.dark,
  scale: v.textScale,
  hidden: hidden,
  overrides: overrides,
);
