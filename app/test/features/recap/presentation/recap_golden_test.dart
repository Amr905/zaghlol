@Tags(['golden'])
library;

// T-395: goldens of the recap in ar / en, light (deep-green ground) and True
// Black (`surface`), plus 1.3x. No baselines are committed yet.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/features/recap/application/recap_view_providers.dart';
import 'package:zaghlol/features/recap/presentation/recap_card_text.dart';
import 'package:zaghlol/features/recap/presentation/recap_home_banner.dart';
import 'package:zaghlol/features/recap/presentation/recap_list_screen.dart';
import 'package:zaghlol/features/recap/presentation/recap_share_sheet.dart';
import 'package:zaghlol/features/recap/presentation/recap_viewer.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../support/golden_matrix.dart';
import 'recap_harness.dart';

RecapPeriod period(List<RecapEntry> e) => RecapPeriod(e.first.periodStart, e);

Future<void> next(WidgetTester tester, int n) async {
  for (var i = 0; i < n; i++) {
    await tester.tap(find.byKey(const ValueKey('recap-zone-next')));
    await tester.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  setUpAll(initDateFormatting);

  for (final v in [...goldenVariants, ...goldenVariantsScaled]) {
    for (final (name, figures) in [
      ('good', goodFigures(egp)),
      ('hard', hardFigures(egp)),
    ]) {
      for (final card in [0, 1, 4]) {
        testWidgets('recap $name card ${card + 1} golden ${v.name}', (
          tester,
        ) async {
          await pumpRecap(
            tester,
            recapHost(
              v,
              const RecapViewerScreen(periodStart: '2026-11-01'),
              periods: [
                period([entryOf(figures)]),
              ],
            ),
          );
          await next(tester, card);
          await expectLater(
            find.byKey(const ValueKey('golden-root')),
            matchesGoldenFile(
              'goldens/recap_${name}_card${card + 1}_${v.name}.png',
            ),
          );
        });
      }
    }

    testWidgets('recap share sheet golden ${v.name}', (tester) async {
      await pumpRecap(
        tester,
        recapHost(
          v,
          Builder(
            builder: (c) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => showRecapShareSheet(
                    c,
                    entry: entryOf(goodFigures(egp)),
                    slot: recapSlotsOf(entryOf(goodFigures(egp)))[1],
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
          periods: const [],
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const ValueKey('golden-root')),
        matchesGoldenFile('goldens/recap_share_${v.name}.png'),
      );
    });

    testWidgets('recap banner and list golden ${v.name}', (tester) async {
      await pumpRecap(
        tester,
        recapHost(
          v,
          Scaffold(
            body: Column(
              children: const [
                HomeRecapBanner(),
                Expanded(child: RecapsRow()),
              ],
            ),
          ),
          periods: [
            period([entryOf(goodFigures(egp))]),
          ],
          today: CivilDate(2026, 12, 1),
        ),
      );
      await expectLater(
        find.byKey(const ValueKey('golden-root')),
        matchesGoldenFile('goldens/recap_banner_${v.name}.png'),
      );
    });

    testWidgets('recap list golden ${v.name}', (tester) async {
      await pumpRecap(
        tester,
        recapHost(
          v,
          const RecapListScreen(),
          periods: [
            period([entryOf(goodFigures(egp)), entryOf(goodFigures(usd))]),
            period([entryOf(hardFigures(egp), start: '2026-10-01', seenAt: 1)]),
          ],
        ),
      );
      await expectLater(
        find.byKey(const ValueKey('golden-root')),
        matchesGoldenFile('goldens/recap_list_${v.name}.png'),
      );
    });
  }
}
