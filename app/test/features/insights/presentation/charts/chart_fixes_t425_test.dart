// T-425: row bars fill, axis labels wrap at word boundaries, uncategorised vs
// "Other" wording. Synthetic data only. (Chips: chart_ask_row_test.dart
// 'layout'; compare tooltip and lines: compare_section_test.dart.)

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations.dart';
import 'package:zaghlol/core/theme/z_tokens.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol/features/insights/presentation/charts/chart_bodies.dart';
import 'package:zaghlol/features/insights/presentation/charts/compare/compare_columns.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../budget/presentation/budget_test_support.dart';

const _ar = Locale('ar', 'EG');
const _en = Locale('en');

void main() {
  for (final locale in [_en, _ar]) {
    for (final dark in [false, true]) {
      final tag = '${locale.languageCode} ${dark ? 'dark' : 'light'}';

      testWidgets('place row bars have a filled part ($tag)', (t) async {
        await t.pumpWidget(
          harness(
            MerchantsBody(
              rows: [
                MerchantSpend(
                  merchantNorm: 'a',
                  name: 'Alpha',
                  amount: Money(Currency.of('EGP'), 100000),
                  count: 3,
                ),
                MerchantSpend(
                  merchantNorm: 'b',
                  name: 'Beta',
                  amount: Money(Currency.of('EGP'), 50000),
                  count: 2,
                ),
              ],
            ),
            locale: locale,
            dark: dark,
          ),
        );
        await t.pumpAndSettle();
        final fills = find.descendant(
          of: find.byType(FractionallySizedBox),
          matching: find.byType(DecoratedBox),
        );
        expect(fills, findsNWidgets(2));
        final sizes = [for (final e in fills.evaluate()) e.size!];
        expect(sizes[0].height, 8);
        expect(sizes[1].height, 8);
        expect(sizes[0].width, greaterThan(sizes[1].width));
        expect(sizes[1].width, greaterThan(0));
      });

      testWidgets('axis label never breaks inside a word ($tag)', (t) async {
        await t.pumpWidget(
          harness(
            Center(
              child: SizedBox(
                width: 52,
                child: CompareAxisLabel(
                  text: 'Carrefour Shopping Mall',
                  style: ZType.caption,
                ),
              ),
            ),
            locale: locale,
            dark: dark,
            scale: 1.3,
          ),
        );
        await t.pumpAndSettle();
        final texts = [
          for (final e in find.byType(Text).evaluate())
            (e.widget as Text).data!,
        ];
        expect(texts.length, lessThanOrEqualTo(2));
        // Every shown line is whole words (no stray fragment such as "r").
        final all = 'Carrefour Shopping Mall'.split(' ');
        for (final line in texts) {
          for (final w in line.split(' ')) {
            expect(all, contains(w));
          }
        }
        for (final e in find.byType(Text).evaluate()) {
          final w = e.widget as Text;
          expect(w.maxLines, 1);
          expect(w.softWrap, isFalse);
        }
        expect(t.takeException(), isNull);
      });

      testWidgets('a null category slice reads Uncategorized, not Other '
          '($tag)', (t) async {
        late AppLocalizations l;
        await t.pumpWidget(
          harness(
            Builder(
              builder: (context) {
                l = AppLocalizations.of(context);
                return const SizedBox();
              },
            ),
            locale: locale,
            dark: dark,
          ),
        );
        final donut = CategoryDonut(
          total: Money(Currency.of('EGP'), 100000),
          slices: [
            CategorySlice(
              categoryId: null,
              amount: Money(Currency.of('EGP'), 100000),
              shareBp: 10000,
              count: 4,
            ),
          ],
        );
        final text = DonutBody.summary(
          l,
          (m) => '${m.minor}',
          (bp) => '$bp',
          donut,
          (id) => id == null ? l.transactionsListFilterUncategorized : 'x',
        );
        expect(text, contains(l.transactionsListFilterUncategorized));
        expect(text, isNot(contains(l.insightsChartsOtherSlice)));
        expect(
          l.transactionsListFilterUncategorized,
          locale.languageCode == 'ar' ? 'من غير تصنيف' : 'Uncategorized',
        );
        expect(
          l.transactionsListFilterUncategorized,
          isNot(l.insightsChartsOtherSlice),
        );
      });
    }
  }
}
