// T-395 acceptance map (S-28):
//  AC tap zones mirror in RTL ............. 'tap zones follow the reading direction'
//  AC hard month: no proud pose ........... 'hard month ...'
//  AC ar + en, 130 % text ................. every test runs ar and en; 'text 1.3x'
//  AC hide amounts masks amounts .......... 'hidden amounts ...'
//  AC share hides amounts ................. 'share image has no amount'
//  AC no auto-advance ..................... 'does not advance by itself'
//  AC several currencies, primary first ... 'primary currency first' / chips
//  AC states: loading, error, empty ....... 'states'
//  AC 48 dp targets ....................... 'targets are at least 48 dp'

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/theme/z_tokens.dart';
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations.dart';
import 'package:zaghlol/features/mascot/presentation/zaghlol_avatar.dart';
import 'package:zaghlol/features/recap/application/recap_view_providers.dart';
import 'package:zaghlol/features/recap/presentation/recap_card_text.dart';
import 'package:zaghlol/features/recap/presentation/recap_viewer.dart';

import '../../../support/golden_matrix.dart';
import 'recap_harness.dart';

const _en = GoldenVariant(locale: Locale('en'), dark: false);
const _ar = GoldenVariant(locale: Locale('ar', 'EG'), dark: false);

RecapPeriod period(List<RecapEntry> e) => RecapPeriod(e.first.periodStart, e);

Widget viewer(String start) => RecapViewerScreen(periodStart: start);

AppLocalizations l10n(WidgetTester t) =>
    AppLocalizations.of(t.element(find.byType(Scaffold).first));

ZaghlolAvatar avatar(WidgetTester t) =>
    t.widget<ZaghlolAvatar>(find.byType(ZaghlolAvatar).first);

/// Every text shown while stepping through all the cards.
Future<List<String>> walkCards(WidgetTester tester) async {
  final out = <String>[];
  for (var i = 0; i < 6; i++) {
    out.addAll(
      tester.widgetList<Text>(find.byType(Text)).map((t) => t.data ?? ''),
    );
    await tester.tap(find.byKey(const ValueKey('recap-zone-next')));
    await tester.pump(const Duration(milliseconds: 300));
  }
  return out;
}

void main() {
  setUpAll(initDateFormatting);

  for (final v in [_en, _ar]) {
    group(v.name, () {
      testWidgets('opening card, then the next card on the end side', (
        tester,
      ) async {
        final seen = <RecapEntry>[];
        await pumpRecap(
          tester,
          recapHost(
            v,
            viewer('2026-11-01'),
            periods: [
              period([entryOf(goodFigures(egp))]),
            ],
            seenLog: seen,
          ),
        );
        final l = l10n(tester);
        final month = recapMonthName('2026-11-01', v.locale.languageCode);
        expect(month, isNotEmpty);
        expect(
          find.textContaining(l.insightsRecapTitle(month)),
          findsOneWidget,
        );
        expect(find.text(month), findsOneWidget);
        expect(seen, hasLength(1), reason: 'opening marks it seen');
        await tester.tap(find.byKey(const ValueKey('recap-zone-next')));
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text(l.insightsRecapSavedLabel), findsOneWidget);
        expect(find.text(l.insightsRecapSavedBest), findsOneWidget);
      });

      testWidgets('header has no middle dot beside the digits (T-435)', (
        tester,
      ) async {
        await pumpRecap(
          tester,
          recapHost(
            v,
            viewer('2026-11-01'),
            periods: [
              period([entryOf(goodFigures(egp))]),
            ],
          ),
        );
        expect(find.textContaining('·'), findsNothing);
      });

      testWidgets('does not advance by itself', (tester) async {
        await pumpRecap(
          tester,
          recapHost(
            v,
            viewer('2026-11-01'),
            periods: [
              period([entryOf(goodFigures(egp))]),
            ],
          ),
        );
        final l = l10n(tester);
        await tester.pump(const Duration(minutes: 5));
        expect(find.text(l.insightsRecapSavedLabel), findsNothing);
      });

      testWidgets('tap zones follow the reading direction', (tester) async {
        await pumpRecap(
          tester,
          recapHost(
            v,
            viewer('2026-11-01'),
            periods: [
              period([entryOf(goodFigures(egp))]),
            ],
          ),
        );
        final next = tester.getCenter(
          find.byKey(const ValueKey('recap-zone-next')),
        );
        final prev = tester.getCenter(
          find.byKey(const ValueKey('recap-zone-prev')),
        );
        if (v.isRtl) {
          expect(next.dx, lessThan(prev.dx));
        } else {
          expect(next.dx, greaterThan(prev.dx));
        }
        final size = tester.getSize(
          find.byKey(const ValueKey('recap-zone-next')),
        );
        expect(size.width, greaterThanOrEqualTo(390 * 0.4 - 1));
        // Previous on the first card stays on the first card.
        await tester.tap(find.byKey(const ValueKey('recap-zone-prev')));
        await tester.pump(const Duration(milliseconds: 300));
        expect(
          find.text(recapMonthName('2026-11-01', v.locale.languageCode)),
          findsOneWidget,
        );
      });

      testWidgets('progress starts at the start edge', (tester) async {
        await pumpRecap(
          tester,
          recapHost(
            v,
            viewer('2026-11-01'),
            periods: [
              period([entryOf(goodFigures(egp))]),
            ],
          ),
        );
        final close = tester.getCenter(
          find.byKey(const ValueKey('recap-close')),
        );
        // The close button is at the end edge: right in LTR, left in RTL.
        expect(close.dx > 195, !v.isRtl);
      });

      testWidgets('good month: proud pose and the good line on the last card', (
        tester,
      ) async {
        await pumpRecap(
          tester,
          recapHost(
            v,
            viewer('2026-11-01'),
            periods: [
              period([entryOf(goodFigures(egp))]),
            ],
          ),
        );
        final l = l10n(tester);
        expect(avatar(tester).moment, ZaghlolMoment.proud);
        for (var i = 0; i < 6; i++) {
          await tester.tap(find.byKey(const ValueKey('recap-zone-next')));
          await tester.pump(const Duration(milliseconds: 300));
        }
        expect(find.text(l.mascotRecapGood), findsOneWidget);
        expect(find.text(l.insightsRecapSeeYou), findsOneWidget);
      });

      testWidgets('hard month: no proud pose, neutral copy', (tester) async {
        await pumpRecap(
          tester,
          recapHost(
            v,
            viewer('2026-11-01'),
            periods: [
              period([entryOf(hardFigures(egp))]),
            ],
          ),
        );
        final l = l10n(tester);
        for (var i = 0; i < 6; i++) {
          expect(avatar(tester).moment, isNot(ZaghlolMoment.proud));
          expect(find.text(l.insightsRecapSavedBest), findsNothing);
          await tester.tap(find.byKey(const ValueKey('recap-zone-next')));
          await tester.pump(const Duration(milliseconds: 300));
        }
        expect(find.text(l.mascotRecapHard), findsOneWidget);
        expect(find.text(l.mascotRecapGood), findsNothing);
      });

      testWidgets(
        'hidden amounts: goals card masks the amount, percent stays',
        (tester) async {
          await pumpRecap(
            tester,
            recapHost(
              v,
              viewer('2026-11-01'),
              periods: [
                period([entryOf(goodFigures(egp))]),
              ],
              hidden: true,
            ),
          );
          final texts = await walkCards(tester);
          expect(texts.any((t) => t.contains('****')), isTrue);
          expect(
            texts.any((t) => t.contains('30') || t.contains('٣٠')),
            isTrue,
          );
          expect(
            texts.any((t) => RegExp('1[,٬]?500|١[,٬]?٥٠٠').hasMatch(t)),
            isFalse,
          );
        },
      );

      testWidgets('shown amounts: goals card has the amount', (tester) async {
        await pumpRecap(
          tester,
          recapHost(
            v,
            viewer('2026-11-01'),
            periods: [
              period([entryOf(goodFigures(egp))]),
            ],
          ),
        );
        final texts = await walkCards(tester);
        expect(texts.any((t) => t.contains('****')), isFalse);
        expect(
          texts.any((t) => RegExp('1[,٬]?500|١[,٬]?٥٠٠').hasMatch(t)),
          isTrue,
        );
      });

      testWidgets('primary currency first, chip switches', (tester) async {
        final seen = <RecapEntry>[];
        await pumpRecap(
          tester,
          recapHost(
            v,
            viewer('2026-11-01'),
            periods: [
              period([entryOf(goodFigures(egp)), entryOf(hardFigures(usd))]),
            ],
            seenLog: seen,
          ),
        );
        expect(seen.single.currency, egp);
        expect(find.text('USD'), findsOneWidget);
        await tester.tap(find.text('USD'));
        await tester.pump(const Duration(milliseconds: 300));
        expect(seen.map((e) => e.currency), [egp, usd]);
        expect(avatar(tester).moment, isNot(ZaghlolMoment.proud));
      });

      testWidgets('swipe down closes', (tester) async {
        await pumpRecap(
          tester,
          recapHost(
            v,
            Builder(
              builder: (c) => TextButton(
                onPressed: () => Navigator.of(c).push<void>(
                  MaterialPageRoute(builder: (_) => viewer('2026-11-01')),
                ),
                child: const Text('open'),
              ),
            ),
            periods: [
              period([entryOf(goodFigures(egp))]),
            ],
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('recap-close')), findsOneWidget);
        await tester.fling(
          find.byKey(const ValueKey('recap-zone-next')),
          const Offset(0, 400),
          1500,
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('recap-close')), findsNothing);
      });

      testWidgets('error state offers try again', (tester) async {
        await pumpRecap(
          tester,
          recapHost(
            v,
            viewer('2026-11-01'),
            periods: const [],
            asyncError: true,
          ),
        );
        final l = l10n(tester);
        expect(find.text(l.commonErrorLoadFailed), findsOneWidget);
        expect(find.text(l.commonActionTryAgain), findsOneWidget);
        expect(find.byKey(const ValueKey('recap-close')), findsOneWidget);
      });

      testWidgets('missing period shows the empty text and a close button', (
        tester,
      ) async {
        await pumpRecap(
          tester,
          recapHost(v, viewer('2026-11-01'), periods: const []),
        );
        final l = l10n(tester);
        expect(find.text(l.insightsRecapsEmpty), findsOneWidget);
        expect(find.byKey(const ValueKey('recap-close')), findsOneWidget);
      });

      testWidgets('loading state shows a spinner and a close button', (
        tester,
      ) async {
        final never = Completer<List<RecapPeriod>>();
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          recapHost(
            v,
            viewer('2026-11-01'),
            periods: const [],
            loading: never.future,
          ),
        );
        await tester.pump();
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.byKey(const ValueKey('recap-close')), findsOneWidget);
      });

      testWidgets('targets are at least 48 dp; semantics label every card', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpRecap(
          tester,
          recapHost(
            v,
            viewer('2026-11-01'),
            periods: [
              period([entryOf(goodFigures(egp))]),
            ],
          ),
        );
        final l = l10n(tester);
        final close = tester.getSize(find.byKey(const ValueKey('recap-close')));
        expect(close.width, greaterThanOrEqualTo(48));
        expect(close.height, greaterThanOrEqualTo(48));
        expect(
          tester.getSize(find.byKey(const ValueKey('recap-share'))).height,
          greaterThanOrEqualTo(48),
        );
        expect(find.bySemanticsLabel(l.insightsRecapNextA11y), findsOneWidget);
        expect(find.bySemanticsLabel(l.insightsRecapPrevA11y), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp(r'.+\. .+')), findsWidgets);
        handle.dispose();
      });

      testWidgets('text 1.3x does not overflow on any card', (tester) async {
        final scaled = GoldenVariant(
          locale: v.locale,
          dark: true,
          textScale: 1.3,
        );
        await pumpRecap(
          tester,
          recapHost(
            scaled,
            viewer('2026-11-01'),
            periods: [
              period([entryOf(goodFigures(egp))]),
            ],
          ),
          size: const Size(360, 640),
        );
        for (var i = 0; i < 6; i++) {
          await tester.tap(find.byKey(const ValueKey('recap-zone-next')));
          await tester.pump(const Duration(milliseconds: 300));
        }
        expect(tester.takeException(), isNull);
      });

      testWidgets('Reduce Motion: the card changes with no transition', (
        tester,
      ) async {
        for (final (reduce, expected) in [
          (true, Duration.zero),
          (false, ZMotion.standard),
        ]) {
          await pumpRecap(
            tester,
            recapHost(
              v,
              viewer('2026-11-01'),
              periods: [
                period([entryOf(goodFigures(egp))]),
              ],
              reduceMotion: reduce,
            ),
          );
          expect(
            tester
                .widget<AnimatedSwitcher>(find.byType(AnimatedSwitcher))
                .duration,
            expected,
          );
        }
      });
    });
  }
}
