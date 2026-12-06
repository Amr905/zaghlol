// T-415 (AC8): the three answer views on S-50 in ar (RTL) and en (LTR), with
// hide amounts on and off, and the pose of each. The engine is faked.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/features/ask/domain/ask_models.dart';
import 'package:zaghlol/features/forecast/domain/forecast_view.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol/features/mascot/presentation/zaghlol_avatar.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../support/hide_amounts_support.dart';
import '../../budget/presentation/budget_test_support.dart';
import 'ask_screen_test.dart' show FakeEngine, pump;

final _egp = Currency.of('EGP');
final _cycle = ChartPeriod(CivilDate(2026, 11, 25), CivilDate(2026, 12, 24));

AskAnswer pace() => AskPaceAnswer(
  cycle: _cycle,
  figures: [
    AskPaceFigure(
      state: PaceState.faster,
      bp: 800,
      day: 12,
      spent: Money(_egp, 518400),
      ideal: Money(_egp, 480000),
      compared: Money(_egp, 435400),
      comparedRange: ChartPeriod(
        CivilDate(2026, 10, 25),
        CivilDate(2026, 11, 5),
      ),
      drivers: [AskPaceDriver(categoryId: null, delta: Money(_egp, 62000))],
    ),
  ],
);

AskAnswer monthEnd() => AskMonthEndAnswer([
  AskMonthEndFigure(
    date: CivilDate(2026, 12, 24),
    left: Money(_egp, 135000),
    startSource: ForecastStartSource.balances,
    asOf: CivilDate(2026, 12, 6),
  ),
]);

AskAnswer topDay() => AskTopSpendDayAnswer(
  period: ChartPeriod.month(2026, 11),
  periodDefaulted: false,
  figures: [
    AskTopDayFigure(
      day: CivilDate(2026, 11, 13),
      amount: Money(_egp, 194000),
      categoryId: null,
    ),
  ],
);

void main() {
  final cases = <(String, AskAnswer Function(), ZaghlolMoment, String)>[
    ('pace', pace, ZaghlolMoment.professor, r'[8٨][%٪]'),
    ('month end', monthEnd, ZaghlolMoment.tourGuide, '≈'),
    ('top spend day', topDay, ZaghlolMoment.proud, r'[1١][3٣]'),
  ];
  for (final locale in const [Locale('ar', 'EG'), Locale('en')]) {
    final lang = locale.languageCode;
    for (final (name, make, moment, marker) in cases) {
      testWidgets('$name: text, pose and no overflow ($lang)', (tester) async {
        final e = FakeEngine((_, _) async => make());
        await pump(tester, e, locale: locale, scale: 1.3);
        await tester.tap(find.byType(ActionChip).first);
        await tester.pumpAndSettle();
        expect(
          find.byWidgetPredicate(
            (w) => w is Text && RegExp(marker).hasMatch(w.data ?? ''),
          ),
          findsWidgets,
        );
        final poses = tester
            .widgetList<ZaghlolAvatar>(find.byType(ZaghlolAvatar))
            .map((a) => a.moment);
        expect(poses, contains(moment));
        expect(poses, isNot(contains(ZaghlolMoment.shocked)));
        expect(
          Directionality.of(tester.element(find.byType(Scaffold).first)),
          lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('$name: hide amounts masks every amount ($lang)', (
        tester,
      ) async {
        final h = HideAmountsHarness(hidden: true);
        addTearDown(h.dispose);
        final e = FakeEngine((_, _) async => make());
        await pump(tester, e, locale: locale, hideAmounts: h);
        await tester.tap(find.byType(ActionChip).first);
        await tester.pumpAndSettle();
        expect(find.textContaining('****'), findsWidgets);
        // The day numbers and the percentage are not amounts; the lines may
        // carry them.
        await expectNoAmountDigits(
          tester,
          allowLines: RegExp(r'^[^\n]*(day|يوم|%|٪|Nov|نوفمبر)'),
        );
        for (final bad in [
          '5,184',
          '٥٬١٨٤',
          '1,350',
          '١٬٣٥٠',
          '1,940',
          '١٬٩٤٠',
        ]) {
          expect(find.textContaining(bad), findsNothing, reason: bad);
        }
      });
    }
  }
}
