// T-427: "Coming up" shows an overdue bill as overdue (S-26 wording), first.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/features/insights/domain/overview_models.dart';
import 'package:zaghlol/features/insights/presentation/v2/coming_up_card.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../budget/presentation/budget_test_support.dart';
import 'v2_test_support.dart' as v2;

void main() {
  for (final locale in const [Locale('ar', 'EG'), Locale('en')]) {
    final lang = locale.languageCode;
    for (final dark in [false, true]) {
      testWidgets('overdue rent first, not "in N days" ($lang dark=$dark)', (
        tester,
      ) async {
        await initDateFormatting();
        await tester.binding.setSurfaceSize(const Size(390, 1500));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final egp = Currency.of('EGP');
        await tester.pumpWidget(
          harness(
            const SingleChildScrollView(child: ComingUpCard(code: 'EGP')),
            locale: locale,
            dark: dark,
            overrides: [
              ...v2.v2Overrides(
                dues: [
                  UpcomingDue(
                    itemId: 'n',
                    name: 'Netflix',
                    kind: 'subscription',
                    date: CivilDate(2026, 11, 13),
                    amount: Money(egp, 20000),
                  ),
                  UpcomingDue(
                    itemId: 'r',
                    name: 'Rent',
                    kind: 'bill',
                    date: CivilDate(2026, 11, 1),
                    amount: Money(egp, 800000),
                    overdue: true,
                  ),
                ],
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();
        final word = lang == 'ar' ? 'متأخر من' : 'Overdue since';
        final overdue = find.textContaining(word);
        expect(overdue, findsOneWidget);
        // Rent sits above Netflix.
        expect(
          tester.getTopLeft(find.text('Rent')).dy,
          lessThan(tester.getTopLeft(find.text('Netflix')).dy),
        );
        final day = lang == 'ar' ? '١' : '1';
        expect(
          (tester.widget<Text>(overdue)).data,
          allOf(contains(day), isNot(contains('26'))),
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
