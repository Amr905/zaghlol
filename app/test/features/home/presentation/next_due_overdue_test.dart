// T-427: the Home strip shows an overdue unpaid bill as overdue.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/features/home/presentation/home_format.dart';
import 'package:zaghlol/features/home/presentation/home_plan_cards.dart';
import 'package:zaghlol/features/insights/domain/overview_models.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../budget/presentation/budget_test_support.dart';

void main() {
  for (final locale in const [Locale('ar', 'EG'), Locale('en')]) {
    final lang = locale.languageCode;
    for (final dark in [false, true]) {
      testWidgets('strip says overdue with the date ($lang dark=$dark)', (
        tester,
      ) async {
        await initDateFormatting();
        await tester.pumpWidget(
          harness(
            Consumer(
              builder: (context, ref, _) => NextDueStripView(
                due: UpcomingDue(
                  itemId: 'r',
                  name: 'Rent',
                  kind: 'bill',
                  date: CivilDate(2026, 12, 1),
                  amount: Money(Currency.of('EGP'), 800000),
                  overdue: true,
                ),
                days: -5,
                format: HomeFormat.of(context, ref),
                onTap: () {},
              ),
            ),
            locale: locale,
            dark: dark,
          ),
        );
        await tester.pumpAndSettle();
        final expected = lang == 'ar'
            ? 'متأخر عليك: Rent من ١ ديسمبر'
            : 'Overdue: Rent, since Dec 1';
        expect(find.text(expected), findsOneWidget);
        expect(find.textContaining('+'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
