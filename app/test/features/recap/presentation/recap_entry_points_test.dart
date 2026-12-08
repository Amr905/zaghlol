// T-395 acceptance map (S-28 entry points and sharing):
//  AC share hides amounts, no account ...... 'share image has no amount'
//  AC OS share sheet only ................... 'share hands the PNG to the sheet'
//  AC Home banner: one time, first 3 days .. 'recapBannerPeriod', 'banner ...'
//  AC Trends row only when a recap exists ... 'recaps row'
//  AC list: new chip, states ................. 'list ...'
//  AC openRecap(period), primary first ....... 'openRecap ...'
//  AC marking seen does not restart the story  'the story keeps its place ...'
//  AC primary currency recap first (m-10) .... 'groupRecapPeriods'

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations.dart';
import 'package:zaghlol/features/mascot/presentation/zaghlol_avatar.dart';
import 'package:zaghlol/features/recap/application/recap_view_providers.dart';
import 'package:zaghlol/features/recap/presentation/recap_card_text.dart';
import 'package:zaghlol/features/recap/presentation/recap_home_banner.dart';
import 'package:zaghlol/features/recap/presentation/recap_list_screen.dart';
import 'package:zaghlol/features/recap/presentation/recap_open.dart';
import 'package:zaghlol/features/recap/presentation/recap_viewer.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../support/golden_matrix.dart';
import 'recap_harness.dart';

const _en = GoldenVariant(locale: Locale('en'), dark: false);
const _ar = GoldenVariant(locale: Locale('ar', 'EG'), dark: false);

RecapPeriod period(List<RecapEntry> e) => RecapPeriod(e.first.periodStart, e);

AppLocalizations l10n(WidgetTester t) =>
    AppLocalizations.of(t.element(find.byType(Scaffold).first));

final amountRe = RegExp('3[,٬]?000|٣[,٬]?٠٠٠|1[,٬]?500|١[,٬]?٥٠٠|7[,٬]?000');

void main() {
  setUpAll(initDateFormatting);

  group('groupRecapPeriods', () {
    test('newest period first, primary currency first within a period', () {
      final a = entryOf(goodFigures(usd));
      final b = entryOf(goodFigures(egp));
      final c = entryOf(goodFigures(egp), start: '2026-10-01');
      final out = groupRecapPeriods([a, c, b], egp);
      expect(out.map((p) => p.periodStart), ['2026-11-01', '2026-10-01']);
      expect(out.first.entries.map((e) => e.currency), [egp, usd]);
      final other = groupRecapPeriods([b, a], usd);
      expect(other.single.entries.first.currency, usd);
    });
  });

  group('recapBannerPeriod', () {
    final p = period([entryOf(goodFigures(egp))]); // cycle ends 30 Nov
    test('shows on the first three days of the new cycle only', () {
      expect(recapBannerPeriod([p], CivilDate(2026, 11, 30)), isNull);
      expect(recapBannerPeriod([p], CivilDate(2026, 12, 1)), same(p));
      expect(recapBannerPeriod([p], CivilDate(2026, 12, 3)), same(p));
      expect(recapBannerPeriod([p], CivilDate(2026, 12, 4)), isNull);
    });
    test('never once the primary recap was seen', () {
      final seen = period([
        entryOf(goodFigures(egp), seenAt: 5),
        entryOf(goodFigures(usd)),
      ]);
      expect(recapBannerPeriod([seen], CivilDate(2026, 12, 1)), isNull);
    });
  });

  for (final v in [_en, _ar]) {
    group(v.name, () {
      testWidgets(
        'banner shows the month, opens the recap, dismiss marks seen',
        (tester) async {
          final seen = <RecapEntry>[];
          await pumpRecap(
            tester,
            recapHost(
              v,
              const Scaffold(body: HomeRecapBanner()),
              periods: [
                period([entryOf(goodFigures(egp)), entryOf(goodFigures(usd))]),
              ],
              seenLog: seen,
              today: CivilDate(2026, 12, 2),
            ),
          );
          final l = l10n(tester);
          final month = recapMonthName('2026-11-01', v.locale.languageCode);
          expect(
            find.text(l.notificationsAlertRecapReady(month)),
            findsOneWidget,
          );
          expect(avatar(tester).moment, ZaghlolMoment.proud);
          for (final k in ['home-recap-open', 'home-recap-dismiss']) {
            final s = tester.getSize(find.byKey(ValueKey(k)));
            expect(s.width, greaterThanOrEqualTo(48));
            expect(s.height, greaterThanOrEqualTo(48));
          }
          await tester.tap(find.byKey(const ValueKey('home-recap-dismiss')));
          await tester.pump();
          expect(seen.map((e) => e.currency), [egp, usd]);
        },
      );

      testWidgets('banner is empty with no recap, after day 3 and on error', (
        tester,
      ) async {
        for (final (periods, today, err) in [
          (<RecapPeriod>[], CivilDate(2026, 12, 2), false),
          (
            [
              period([entryOf(goodFigures(egp))]),
            ],
            CivilDate(2026, 12, 9),
            false,
          ),
          (<RecapPeriod>[], CivilDate(2026, 12, 2), true),
        ]) {
          await pumpRecap(
            tester,
            recapHost(
              v,
              Scaffold(key: UniqueKey(), body: const HomeRecapBanner()),
              periods: periods,
              today: today,
              asyncError: err,
            ),
          );
          expect(find.byKey(const ValueKey('home-recap-banner')), findsNothing);
        }
      });

      testWidgets('hard month banner has no proud pose', (tester) async {
        await pumpRecap(
          tester,
          recapHost(
            v,
            const Scaffold(body: HomeRecapBanner()),
            periods: [
              period([entryOf(hardFigures(egp))]),
            ],
            today: CivilDate(2026, 12, 1),
          ),
        );
        expect(avatar(tester).moment, isNot(ZaghlolMoment.proud));
      });

      testWidgets('recaps row appears only with a recap and opens the list', (
        tester,
      ) async {
        await pumpRecap(
          tester,
          recapHost(v, const Scaffold(body: RecapsRow()), periods: const []),
        );
        expect(find.byKey(const ValueKey('recaps-row')), findsNothing);
        await pumpRecap(
          tester,
          recapHost(
            v,
            Scaffold(key: UniqueKey(), body: const RecapsRow()),
            periods: [
              period([entryOf(goodFigures(egp))]),
            ],
          ),
        );
        final l = l10n(tester);
        expect(find.text(l.insightsRecapsRow), findsOneWidget);
        expect(
          tester.getSize(find.byKey(const ValueKey('recaps-row'))).height,
          greaterThanOrEqualTo(48),
        );
        await tester.tap(find.byKey(const ValueKey('recaps-row')));
        await tester.pumpAndSettle();
        expect(find.byType(RecapListScreen), findsOneWidget);
      });

      testWidgets('list: new chip on unseen, tap opens that period', (
        tester,
      ) async {
        await pumpRecap(
          tester,
          recapHost(
            v,
            const RecapListScreen(),
            periods: [
              period([entryOf(goodFigures(egp))]),
              period([
                entryOf(goodFigures(egp), start: '2026-10-01', seenAt: 3),
              ]),
            ],
          ),
        );
        final l = l10n(tester);
        expect(find.text(l.insightsRecapsNew), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('recap-2026-10-01')));
        await tester.pumpAndSettle();
        expect(find.byType(RecapViewerScreen), findsOneWidget);
        expect(
          tester
              .widget<RecapViewerScreen>(find.byType(RecapViewerScreen))
              .periodStart,
          '2026-10-01',
        );
      });

      testWidgets('list: empty, error and loading states', (tester) async {
        await pumpRecap(
          tester,
          recapHost(v, const RecapListScreen(), periods: const []),
        );
        final l = l10n(tester);
        expect(find.text(l.insightsRecapsEmpty), findsOneWidget);
        await pumpRecap(
          tester,
          recapHost(
            v,
            RecapListScreen(key: UniqueKey()),
            periods: const [],
            asyncError: true,
          ),
        );
        expect(find.text(l.commonErrorLoadFailed), findsOneWidget);
        expect(find.text(l.commonActionTryAgain), findsOneWidget);
      });

      testWidgets('openRecap from a nested navigator opens on the root one', (
        tester,
      ) async {
        late BuildContext ctx;
        await pumpRecap(
          tester,
          recapHost(
            v,
            Navigator(
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (_) => Scaffold(
                  body: Builder(
                    builder: (c) {
                      ctx = c;
                      return const SizedBox();
                    },
                  ),
                ),
              ),
            ),
            periods: [
              period([entryOf(goodFigures(egp))]),
            ],
          ),
        );
        unawaited(openRecap(ctx));
        await tester.pumpAndSettle();
        final viewerNav = Navigator.of(
          tester.element(find.byType(RecapViewerScreen)),
        );
        expect(viewerNav, Navigator.of(ctx, rootNavigator: true));
        expect(viewerNav, isNot(Navigator.of(ctx)));
        // Back returns to where it was opened.
        viewerNav.pop();
        await tester.pumpAndSettle();
        expect(find.byType(RecapViewerScreen), findsNothing);
        expect(find.byType(Scaffold), findsOneWidget);
      });

      testWidgets('openRecap picks the period, else the newest unseen', (
        tester,
      ) async {
        final periods = [
          period([entryOf(goodFigures(egp))]),
          period([entryOf(goodFigures(egp), start: '2026-10-01', seenAt: 3)]),
        ];
        late BuildContext ctx;
        Future<String?> openWith(String? p) async {
          await pumpRecap(
            tester,
            recapHost(
              v,
              Scaffold(
                key: UniqueKey(),
                body: Builder(
                  builder: (c) {
                    ctx = c;
                    return const SizedBox();
                  },
                ),
              ),
              periods: periods,
            ),
          );
          unawaited(openRecap(ctx, period: p));
          await tester.pumpAndSettle();
          final out = tester
              .widget<RecapViewerScreen>(find.byType(RecapViewerScreen))
              .periodStart;
          Navigator.of(ctx).pop();
          await tester.pumpAndSettle();
          return out;
        }

        expect(await openWith('2026-10-01'), '2026-10-01');
        expect(await openWith(null), '2026-11-01');
        expect(await openWith('1999-01-01'), '2026-11-01');
      });

      testWidgets('openRecap with no recap opens the empty list', (
        tester,
      ) async {
        late BuildContext ctx;
        await pumpRecap(
          tester,
          recapHost(
            v,
            Scaffold(
              body: Builder(
                builder: (c) {
                  ctx = c;
                  return const SizedBox();
                },
              ),
            ),
            periods: const [],
          ),
        );
        unawaited(openRecap(ctx));
        await tester.pumpAndSettle();
        expect(find.byType(RecapListScreen), findsOneWidget);
        expect(find.text(l10n(tester).insightsRecapsEmpty), findsOneWidget);
      });
    });
  }
}

ZaghlolAvatar avatar(WidgetTester t) =>
    t.widget<ZaghlolAvatar>(find.byType(ZaghlolAvatar).first);
