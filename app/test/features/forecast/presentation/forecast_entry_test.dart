// T-389: the two entry points of S-26 (UX §11.2), ar + en.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/features/forecast/presentation/forecast_screen.dart';
import 'package:zaghlol/features/insights/presentation/v2/coming_up_card.dart';
import 'package:zaghlol/features/recurring/presentation/bills_providers.dart';
import 'package:zaghlol/features/recurring/presentation/bills_screen.dart';

import '../../../features/budget/presentation/budget_test_support.dart';
import '../../insights/presentation/v2/v2_test_support.dart' as v2;
import '../../recurring/presentation/bills_screen_test.dart' as bills;
import 'forecast_test_support.dart';

void main() {
  for (final locale in const [Locale('ar', 'EG'), Locale('en')]) {
    final lang = locale.languageCode;
    testWidgets('Overview Coming up link row opens S-26 ($lang)', (
      tester,
    ) async {
      await initDateFormatting();
      await tester.binding.setSurfaceSize(const Size(390, 1500));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        harness(
          const SingleChildScrollView(child: ComingUpCard(code: 'EGP')),
          locale: locale,
          overrides: [...v2.v2Overrides(), ...forecastOverrides(null).skip(2)],
        ),
      );
      await tester.pumpAndSettle();
      final link = find.byKey(const ValueKey('forecast-link'));
      expect(link, findsOneWidget);
      expect(tester.getSize(link).height, greaterThanOrEqualTo(48));
      await tester.tap(link);
      await tester.pumpAndSettle();
      expect(find.byType(ForecastScreen), findsOneWidget);
    });

    testWidgets('Bills segment button opens S-26 ($lang)', (tester) async {
      await initDateFormatting();
      await tester.binding.setSurfaceSize(const Size(390, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        harness(
          const BillsScreen(),
          locale: locale,
          overrides: [
            billsDataProvider.overrideWith((ref) async => bills.full()),
            ...forecastOverrides(null),
          ],
        ),
      );
      await tester.pumpAndSettle();
      final button = find.widgetWithText(
        InkWell,
        lang == 'en' ? 'Days ahead' : 'الأيام الجاية',
      );
      expect(button, findsOneWidget);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.byType(ForecastScreen), findsOneWidget);
    });
  }
}
