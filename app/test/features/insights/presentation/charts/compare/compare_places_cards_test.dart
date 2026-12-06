// T-420: compare on Top places and Cards & wallets, and the "Other" rule.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/features/accounts/domain/account.dart';
import 'package:zaghlol/features/accounts/presentation/card_detail/card_detail.dart';
import 'package:zaghlol/features/accounts/presentation/card_detail/card_detail_providers.dart';
import 'package:zaghlol/features/insights/domain/chart_compare_periods.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol/features/insights/presentation/charts/chart_bodies.dart';
import 'package:zaghlol/features/insights/presentation/charts/gold_chart_bodies.dart';
import 'package:zaghlol/features/insights/presentation/charts/compare/compare_columns.dart';
import 'package:zaghlol/features/insights/presentation/charts/charts_providers.dart';
import 'package:zaghlol/features/transactions/presentation/list/transactions_list_screen.dart';

import 'compare_test_support.dart';

Finder _group(int i) => find.byKey(Key('compare-group-$i'));

final _t = DateTime.utc(2026, 11, 1);

Account _card() => Account(
  id: 'a1',
  kind: AccountKind.credit,
  label: 'CIB Credit',
  defaultCurrency: egp,
  isHidden: false,
  isDefaultCash: false,
  createdAt: _t,
  updatedAt: _t,
  institutionCode: 'cib',
  last4: '1234',
);

List<Override> _places() => compareOverrides(
  chart: ChartId.topMerchants,
  options: [CompareBasis.previous],
  data: {
    CompareBasis.previous: compareData(
      chart: ChartId.topMerchants,
      now: {'carrefour': p(900), 'talabat': p(760), 'uber': p(300)},
      then: {'carrefour': p(500), 'talabat': p(740), 'uber': p(310)},
      names: {'carrefour': 'Carrefour', 'talabat': 'Talabat', 'uber': 'Uber'},
      maxNamed: 5,
    ),
  },
);

void main() {
  for (final locale in [enLocale, arLocale]) {
    final tag = locale.languageCode;
    final ar = tag == 'ar';

    testWidgets('places: block above the list, button opens the place '
        'drill ($tag)', (tester) async {
      await pumpCompare(
        tester,
        chart: ChartId.topMerchants,
        locale: locale,
        overrides: _places(),
      );
      expect(find.byType(CompareColumns), findsOneWidget);
      expect(find.byType(MerchantsBody), findsOneWidget);
      expect(
        tester.getTopLeft(find.byType(CompareColumns)).dy,
        lessThan(tester.getTopLeft(find.byType(MerchantsBody)).dy),
      );
      // The changed-most place is Carrefour (+400).
      expect(tipText(tester).l1, contains('Carrefour'));
      final l = lOf(tester);
      final label = l.insightsCompareOpenPlace(iso('Carrefour'));
      expect(find.text(label), findsOneWidget);
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await tester.pump();
      await tester.pump();
      expect(find.byType(TransactionsListScreen), findsOneWidget);
    });

    testWidgets('cards: block above the card body, button opens S-41 '
        '($tag)', (tester) async {
      await pumpCompare(
        tester,
        chart: ChartId.cardsSplit,
        locale: locale,
        overrides: [
          ...compareOverrides(
            chart: ChartId.cardsSplit,
            options: [CompareBasis.previous],
            data: {
              CompareBasis.previous: compareData(
                chart: ChartId.cardsSplit,
                now: {'a1': p(700), 'a2': p(300)},
                then: {'a1': p(400), 'a2': p(310)},
                names: {'a1': 'CIB 1234', 'a2': 'Cash wallet'},
              ),
            },
          ),
          cardsChartProvider.overrideWith(
            (ref, code) async => ChartReady(cardsData()),
          ),
          cardDetailAccountProvider.overrideWith(
            (ref, id) async => AccountWithBalances(_card(), const []),
          ),
        ],
      );
      expect(find.byType(CompareColumns), findsOneWidget);
      expect(
        tester.getTopLeft(find.byType(CompareColumns)).dy,
        lessThan(tester.getTopLeft(find.byType(CardsBody)).dy),
      );
      final line = lineText(tester);
      expect(line, contains('CIB'));
      final button = find.byKey(const Key('zaghlol-note-button'));
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();
      await tester.pump();
      expect(
        tester
            .widget<CardDetailScreen>(find.byType(CardDetailScreen))
            .accountId,
        'a1',
      );
    });

    testWidgets('"Other" is never what changed most and opens nothing '
        '($tag)', (tester) async {
      // Eight small items fold into Other, whose total change is the biggest.
      final now = {
        'eat': p(1000),
        'bills': p(900),
        'groc': p(800),
        'trans': p(700),
        'fun': p(600),
        'misc': p(300),
        'misc2': p(300),
        'misc3': p(300),
      };
      final then = {
        'eat': p(1000),
        'bills': p(900),
        'groc': p(800),
        'trans': p(700),
        'fun': p(600),
        'misc': p(50),
        'misc2': p(50),
        'misc3': p(50),
      };
      await pumpCompare(
        tester,
        locale: locale,
        overrides: compareOverrides(
          options: [CompareBasis.previous],
          data: {CompareBasis.previous: compareData(now: now, then: then)},
        ),
      );
      // 5 named + Other = 6 groups at 390 dp.
      final other = _group(5);
      expect(other, findsOneWidget);
      // Nothing named changed enough, so the line is flat and has no button.
      expect(find.byKey(const Key('zaghlol-note-button')), findsNothing);
      // Other still has a tooltip but its label is the shared word.
      await tester.tap(other);
      await tester.pumpAndSettle();
      expect(tipText(tester).l1, contains(ar ? 'تانية' : 'Other'));
      expect(find.byKey(const Key('zaghlol-note-button')), findsNothing);
    });

    testWidgets('places at 130 % text and 320 dp: no overflow ($tag)', (
      tester,
    ) async {
      await pumpCompare(
        tester,
        chart: ChartId.topMerchants,
        locale: locale,
        scale: 1.3,
        size: const Size(320, 3000),
        overrides: _places(),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
