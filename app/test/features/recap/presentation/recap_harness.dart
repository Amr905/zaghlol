// T-395: shared harness of the recap UI tests. Synthetic figures only.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations.dart';
import 'package:zaghlol/core/settings/settings_providers.dart';
import 'package:zaghlol/core/theme/app_theme.dart';
import 'package:zaghlol/features/budget/application/budget_providers.dart';
import 'package:zaghlol/features/mascot/presentation/zaghlol_avatar.dart';
import 'package:zaghlol/features/recap/application/recap_view_providers.dart';
import 'package:zaghlol/features/recap/domain/recap_figures.dart';
import 'package:zaghlol/features/share_cards/application/share_providers.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../support/golden_matrix.dart';

const _slow = Duration(milliseconds: 100);
final egp = Currency.of('EGP');
final usd = Currency.of('USD');

RecapFigures goodFigures(Currency c) => RecapFigures(
  income: Money(c, 1000000),
  netSpend: Money(c, 700000),
  overBudget: false,
  daysWithData: 28,
  savedBps: 3000,
  previousBestSavedBps: 1500,
  topMerchantKey: 'n:Synthetic Mart',
  topMerchantVisits: 9,
  quietestWeekday: 2,
  categoryChangeId: 'food',
  categoryChangeBps: -2200,
  goalEntriesTotal: Money(c, 150000),
);

RecapFigures hardFigures(Currency c) => RecapFigures(
  income: Money(c, 1000000),
  netSpend: Money(c, 1200000),
  overBudget: true,
  daysWithData: 28,
  savedBps: -2000,
  topMerchantKey: 'n:Synthetic Mart',
  topMerchantVisits: 9,
  quietestWeekday: 2,
  categoryChangeId: 'food',
  categoryChangeBps: 2200,
  goalEntriesTotal: Money(c, 150000),
);

RecapEntry entryOf(
  RecapFigures f, {
  String start = '2026-11-01',
  int? seenAt,
}) => RecapEntry(
  periodStart: start,
  currency: f.income.currency,
  payload: RecapPayload(cycleEnd: CivilDate(2026, 11, 30), figures: f),
  seenAt: seenAt,
);

class _Still extends ReduceMotionNotifier {
  @override
  bool build() => true;
}

class _Moving extends ReduceMotionNotifier {
  @override
  bool build() => false;
}

class _Today extends TodayNotifier {
  _Today(this.day);
  final CivilDate day;
  @override
  CivilDate build() => day;
}

class FakeShare implements ShareSheet {
  final shared = <int>[];
  @override
  Future<void> sharePng(png) async => shared.add(png.length);
}

/// A host with the recap providers replaced.
Widget recapHost(
  GoldenVariant v,
  Widget child, {
  required List<RecapPeriod> periods,
  bool hidden = false,
  List<RecapEntry>? seenLog,
  FakeShare? share,
  CivilDate? today,
  bool asyncError = false,
  Future<List<RecapPeriod>>? loading,
  List<Override> extra = const [],
  bool reloadOnSeen = false,
  bool reduceMotion = true,
}) => ProviderScope(
  key: UniqueKey(), // a fresh scope on every pump
  overrides: [
    reduceMotionProvider.overrideWith(reduceMotion ? _Still.new : _Moving.new),
    hideAmountsProvider.overrideWithValue(hidden),
    if (loading != null)
      recapPeriodsProvider.overrideWith((ref) => loading)
    else if (asyncError)
      recapPeriodsProvider.overrideWith((ref) => throw StateError('x'))
    else
      recapPeriodsProvider.overrideWith((ref) async {
        // A real read takes time; the reload shows a loading state.
        if (reloadOnSeen) await Future<void>.delayed(_slow);
        return periods;
      }),
    recapMerchantNameProvider.overrideWith((ref, q) async => null),
    recapMarkSeenProvider.overrideWith(
      (ref) => (e) async {
        seenLog?.add(e);
        // The real one reloads the list; the story must survive that.
        if (reloadOnSeen) ref.invalidate(recapPeriodsProvider);
      },
    ),
    if (share != null) shareSheetProvider.overrideWithValue(share),
    ...extra,
    if (today != null) todayProvider.overrideWith(() => _Today(today)),
  ],
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: v.locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: ZaghlolTheme.light,
    darkTheme: ZaghlolTheme.dark,
    themeMode: v.dark ? ThemeMode.dark : ThemeMode.light,
    builder: (context, app) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(v.textScale)),
      child: app!,
    ),
    home: RepaintBoundary(key: const ValueKey('golden-root'), child: child),
  ),
);

Future<void> pumpRecap(
  WidgetTester tester,
  Widget host, {
  Size size = const Size(390, 844),
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(host);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}
