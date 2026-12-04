// T-395 acceptance map (S-28 sharing and robustness):
//  AC share image never has an amount ... 'no card shares an amount'
//  AC OS share sheet only ................ 'share hands the PNG to the sheet'
//  AC marking seen keeps the story ....... 'the story keeps its place ...'
//  AC 130 % text, nothing cut off ........ 'text 1.3x keeps every card inside'

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations.dart';
import 'package:zaghlol/features/mascot/presentation/zaghlol_avatar.dart';
import 'package:zaghlol/features/recap/application/recap_view_providers.dart';
import 'package:zaghlol/features/recap/presentation/recap_viewer.dart';

import '../../../support/golden_matrix.dart';
import 'recap_harness.dart';

const _en = GoldenVariant(locale: Locale('en'), dark: false);
const _ar = GoldenVariant(locale: Locale('ar', 'EG'), dark: false);

RecapPeriod period(List<RecapEntry> e) => RecapPeriod(e.first.periodStart, e);

AppLocalizations l10n(WidgetTester t) =>
    AppLocalizations.of(t.element(find.byType(Scaffold).first));

// 3,000 saved; 7,000 spent; 1,500 to goals; 10,000 income (en and ar digits).
final amountRe = RegExp(
  '[37][,٬]?000|1[,٬]?500|10[,٬]?000|[٣٧][,٬]?٠٠٠|١[,٬]?٥٠٠|١٠[,٬]?٠٠٠',
);

Future<void> next(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('recap-zone-next')));
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  setUpAll(initDateFormatting);

  for (final v in [_en, _ar]) {
    group(v.name, () {
      testWidgets('no card shares an amount, even with amounts shown', (
        tester,
      ) async {
        await pumpRecap(
          tester,
          recapHost(
            v,
            const RecapViewerScreen(periodStart: '2026-11-01'),
            periods: [
              period([entryOf(goodFigures(egp))]),
            ],
            share: FakeShare(),
          ),
        );
        final l = l10n(tester);
        for (var i = 0; i < 5; i++) {
          await tester.tap(find.byKey(const ValueKey('recap-share')));
          await tester.pumpAndSettle();
          expect(find.text(l.insightsRecapShareNoAmount), findsOneWidget);
          final sheet = find.ancestor(
            of: find.text(l.insightsRecapShareNoAmount),
            matching: find.byType(Column),
          );
          final texts = tester
              .widgetList<Text>(
                find.descendant(of: sheet.first, matching: find.byType(Text)),
              )
              .map((t) => t.data ?? '')
              .toList();
          expect(texts, isNotEmpty);
          expect(
            texts.where(amountRe.hasMatch),
            isEmpty,
            reason: 'card $i of the share image',
          );
          await tester.tapAt(const Offset(5, 5)); // the barrier
          await tester.pumpAndSettle();
          await next(tester);
        }
      });

      testWidgets('share hands the PNG to the OS sheet', (tester) async {
        final share = FakeShare();
        await pumpRecap(
          tester,
          recapHost(
            v,
            const RecapViewerScreen(periodStart: '2026-11-01'),
            periods: [
              period([entryOf(goodFigures(egp))]),
            ],
            share: share,
          ),
        );
        final l = l10n(tester);
        await next(tester); // the saved card
        await tester.tap(find.byKey(const ValueKey('recap-share')));
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          await tester.tap(find.text(l.shareStudioShare));
          await Future<void>.delayed(const Duration(milliseconds: 500));
        });
        await tester.pump();
        expect(share.shared, hasLength(1));
        expect(share.shared.single, greaterThan(0));
      });

      testWidgets('the story keeps its place when marking seen reloads', (
        tester,
      ) async {
        await pumpRecap(
          tester,
          recapHost(
            v,
            const RecapViewerScreen(periodStart: '2026-11-01'),
            periods: [
              period([entryOf(goodFigures(egp)), entryOf(hardFigures(usd))]),
            ],
            reloadOnSeen: true,
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(find.text('USD'));
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 300));
        final a = tester.widget<ZaghlolAvatar>(find.byType(ZaghlolAvatar));
        expect(a.moment, isNot(ZaghlolMoment.proud), reason: 'still USD');
        await next(tester);
        await next(tester);
        expect(find.byType(CircularProgressIndicator), findsNothing);
      });

      testWidgets('text 1.3x keeps every card inside the screen', (
        tester,
      ) async {
        final scaled = GoldenVariant(
          locale: v.locale,
          dark: false,
          textScale: 1.3,
        );
        await pumpRecap(
          tester,
          recapHost(
            scaled,
            const RecapViewerScreen(periodStart: '2026-11-01'),
            periods: [
              period([entryOf(goodFigures(egp))]),
            ],
          ),
          size: const Size(360, 640),
        );
        final area = tester.getRect(
          find.byKey(const ValueKey('recap-zone-next')),
        );
        for (var i = 0; i < 6; i++) {
          for (final t in tester.widgetList<Text>(find.byType(Text))) {
            final r = tester.getRect(find.byWidget(t));
            if (r.top.isNaN || r.top >= area.bottom)
              continue; // the share block below
            expect(r.bottom, lessThanOrEqualTo(area.bottom), reason: '$i');
          }
          await next(tester);
        }
        expect(tester.takeException(), isNull);
      });
    });
  }
}
