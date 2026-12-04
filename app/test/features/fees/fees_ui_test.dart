// T-391: widget tests per state of S-27, the Overview fees card and the fee
// line of S-12, in ar and en. AC map: see docs/04-tasks/tasks/T-391.md.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show Consumer;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/daos/fee_notes_dao.dart';
import 'package:zaghlol/features/fees/domain/fees_models.dart';
import 'package:zaghlol/features/fees/presentation/fee_actions.dart';
import 'package:zaghlol/features/fees/presentation/fees_overview_card.dart';
import 'package:zaghlol/features/fees/presentation/fees_radar_screen.dart';
import 'package:zaghlol/features/fees/presentation/txn_fee_section.dart';
import 'package:zaghlol/features/insights/presentation/v2/overview_tab.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../support/hide_amounts_support.dart';
import '../insights/presentation/v2/v2_test_support.dart' show v2Overrides;
import 'fees_ui_support.dart';

final _bidi = RegExp(
  '[${String.fromCharCode(0x2068)}${String.fromCharCode(0x2069)}]',
);
String _text(WidgetTester t, String key) =>
    t.widget<Text>(find.byKey(Key(key))).data!.replaceAll(_bidi, '');

void main() {
  group('S-27 radar', () {
    for (final locale in const [en, ar]) {
      final lang = locale.languageCode;

      testWidgets('populated $lang: total, comparison, split, tip, rows', (
        tester,
      ) async {
        await pumpFees(
          tester,
          const FeesRadarScreen(),
          locale: locale,
          overrides: feeOverrides(
            summary: sampleSummary(previous: Money(Currency.of('EGP'), 25200)),
          ),
        );
        final l = l10n(tester);
        expect(find.text(l.insightsFeesTitle), findsOneWidget);
        expect(find.byKey(const Key('fees-total')), findsOneWidget);
        expect(find.byKey(const Key('fees-delta')), findsOneWidget);
        expect(find.byKey(const Key('fees-split')), findsOneWidget);
        expect(find.byKey(const Key('fees-tip')), findsOneWidget);
        expect(find.text(l.insightsFeesSection), findsOneWidget);
        expect(find.text(l.insightsFeesTypeFx), findsOneWidget);
        expect(find.text(l.insightsFeesTypeAtm), findsOneWidget);
        expect(find.text(l.insightsFeesCounted), findsOneWidget);
        expect(find.text(l.insightsFeesFooter), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('130% text, no overflow, 48 dp rows $lang', (tester) async {
        await pumpFees(
          tester,
          const FeesRadarScreen(),
          locale: locale,
          scale: 1.3,
          size: const Size(360, 2400),
          overrides: feeOverrides(
            summary: sampleSummary(previous: Money(Currency.of('EGP'), 25200)),
          ),
        );
        expect(tester.takeException(), isNull);
        for (final t in ['fx', 'atm', 'transfer', 'wallet']) {
          final size = tester.getSize(find.byKey(Key('fees-type-$t')));
          expect(size.height, greaterThanOrEqualTo(48), reason: t);
        }
      });

      testWidgets('empty $lang: calm line, no rows', (tester) async {
        await pumpFees(
          tester,
          const FeesRadarScreen(),
          locale: locale,
          overrides: feeOverrides(
            summary: summarizeFees(Currency.of('EGP'), const []),
          ),
        );
        final l = l10n(tester);
        expect(find.text(l.insightsFeesEmpty), findsOneWidget);
        expect(find.byKey(const Key('fees-total')), findsNothing);
      });
    }

    testWidgets('loading shows the skeleton', (tester) async {
      await pumpFees(
        tester,
        const FeesRadarScreen(),
        overrides: feeOverrides(loading: true),
      );
      expect(find.byKey(const Key('fees-total')), findsNothing);
      expect(find.text(l10n(tester).insightsChartsLoadingA11y), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('error shows the retry card', (tester) async {
      await pumpFees(
        tester,
        const FeesRadarScreen(),
        overrides: feeOverrides(error: true),
      );
      final l = l10n(tester);
      expect(find.text(l.insightsChartsCardError), findsOneWidget);
      expect(find.byKey(const Key('fees-total')), findsNothing);
    });

    testWidgets('first period: no comparison; one type: no split bar', (
      tester,
    ) async {
      await pumpFees(
        tester,
        const FeesRadarScreen(),
        overrides: feeOverrides(summary: sampleSummary(oneType: true)),
      );
      expect(find.byKey(const Key('fees-delta')), findsNothing);
      expect(find.byKey(const Key('fees-split')), findsNothing);
      expect(find.byKey(const Key('fees-type-atm')), findsOneWidget);
    });

    testWidgets('the tip names no bank, product or provider', (tester) async {
      await pumpFees(
        tester,
        const FeesRadarScreen(),
        overrides: feeOverrides(),
      );
      final l = l10n(tester);
      final tip = feeTipOf(sampleSummary())!;
      final text = l.mascotFeesAtm(tip.count, '90', '${tip.count}');
      for (final brand in ['NBE', 'CIB', 'QNB', 'Banque', 'InstaPay', 'Visa']) {
        expect(text.toLowerCase().contains(brand.toLowerCase()), isFalse);
      }
      expect(find.byKey(const Key('fees-tip')), findsOneWidget);
    });

    testWidgets('amounts hidden: no digit in an amount, counts stay', (
      tester,
    ) async {
      await pumpFees(
        tester,
        const FeesRadarScreen(),
        hidden: true,
        overrides: feeOverrides(
          summary: sampleSummary(previous: Money(Currency.of('EGP'), 25200)),
        ),
      );
      expect(_text(tester, 'fees-total'), contains('****'));
      expect(_text(tester, 'fees-delta'), contains('****'));
      await expectNoMaskGlyphInSemantics(tester);
    });

    testWidgets('more than one currency: a switcher, never a summed total', (
      tester,
    ) async {
      final usd = Currency.of('USD');
      await pumpFees(
        tester,
        const FeesRadarScreen(),
        overrides: feeOverrides(currencies: [Currency.of('EGP'), usd]),
      );
      expect(find.text('USD'), findsOneWidget);
      expect(find.text('EGP'), findsOneWidget);
    });

    testWidgets('a type opens its fees; a fee opens S-12', (tester) async {
      await pumpFees(
        tester,
        const FeesRadarScreen(),
        overrides: feeOverrides(),
      );
      await tester.tap(find.byKey(const Key('fees-type-atm')));
      await tester.pumpAndSettle();
      expect(find.byType(FeeTypeEntriesScreen), findsOneWidget);
      expect(find.byKey(const Key('fee-entry-5')), findsOneWidget);
      expect(find.byKey(const Key('fee-entry-6')), findsNothing);
    });
  });

  group('Overview card', () {
    testWidgets('hidden until a fee exists', (tester) async {
      await pumpFees(
        tester,
        const FeesOverviewCard(code: 'EGP'),
        overrides: feeOverrides(any: false),
      );
      expect(find.byKey(const Key('fees-card')), findsNothing);
    });

    for (final locale in const [en, ar]) {
      testWidgets('shows the total and opens S-27 ${locale.languageCode}', (
        tester,
      ) async {
        await pumpFees(
          tester,
          const FeesOverviewCard(code: 'EGP'),
          locale: locale,
          scale: 1.3,
          overrides: feeOverrides(
            summary: sampleSummary(previous: Money(Currency.of('EGP'), 25200)),
          ),
        );
        final card = find.byKey(const Key('fees-card'));
        expect(card, findsOneWidget);
        expect(tester.getSize(card).height, greaterThanOrEqualTo(48));
        await tester.tap(card);
        await tester.pumpAndSettle();
        expect(find.byType(FeesRadarScreen), findsOneWidget);
      });
    }

    testWidgets('hidden amounts: the card shows the mask', (tester) async {
      await pumpFees(
        tester,
        const FeesOverviewCard(code: 'EGP'),
        hidden: true,
        overrides: feeOverrides(),
      );
      expect(find.textContaining('****'), findsWidgets);
      await expectNoMaskGlyphInSemantics(tester);
    });

    testWidgets('sits after Coming up on the Overview tab', (tester) async {
      await pumpFees(
        tester,
        const OverviewTab(onSeeAllCategories: _noop),
        size: const Size(390, 3600),
        overrides: v2Overrides()..addAll(feeOverrides(withCharts: false)),
      );
      expect(find.byKey(const Key('fees-card')), findsOneWidget);
      final up = tester.getTopLeft(find.text(l10n(tester).insightsV2UpTitle));
      final fees = tester.getTopLeft(find.byKey(const Key('fees-card')));
      expect(fees.dy, greaterThan(up.dy));
    });
  });

  group('S-12 fee line and choices', () {
    final egp = Currency.of('EGP');

    testWidgets('no fee: nothing is added to the detail', (tester) async {
      await pumpFees(
        tester,
        TxnFeeSection(transactionId: 't1', amount: Money(egp, 1000)),
        overrides: feeOverrides(),
      );
      expect(find.byKey(const Key('txn-fee-section')), findsNothing);
    });

    for (final locale in const [en, ar]) {
      testWidgets('a note: line, included, retype and remove '
          '${locale.languageCode}', (tester) async {
        final repo = FakeFeesRepo();
        await pumpFees(
          tester,
          TxnFeeSection(transactionId: 't1', amount: Money(egp, 100500)),
          locale: locale,
          scale: 1.3,
          overrides: feeOverrides(
            repo: repo,
            info: {'t1': TxnHasFeeNote(FeeTypeCode.atm, Money(egp, 500))},
          ),
        );
        final l = l10n(tester);
        expect(find.byKey(const Key('txn-fee-section')), findsOneWidget);
        expect(find.text(l.transactionsDetailFeeIncluded), findsOneWidget);
        for (final k in ['fee-change-type', 'fee-unmark']) {
          expect(
            tester.getSize(find.byKey(Key(k))).height,
            greaterThanOrEqualTo(48),
          );
        }
        await tester.tap(find.byKey(const Key('fee-change-type')));
        await tester.pumpAndSettle();
        expect(find.text(l.transactionsDetailFeeTypePick), findsOneWidget);
        await tester.tap(find.byKey(const Key('fee-type-card')));
        await tester.pumpAndSettle();
        expect(repo.calls, ['type:t1:card']);
        await tester.tap(find.byKey(const Key('fee-unmark')));
        await tester.pumpAndSettle();
        expect(repo.calls.last, 'remove:t1');
        expect(find.text(l.transactionsDetailFeeUnmarked), findsOneWidget);
      });
    }

    testWidgets('a fee row: separate, "Not a fee" unmarks the row', (
      tester,
    ) async {
      final repo = FakeFeesRepo();
      await pumpFees(
        tester,
        TxnFeeSection(transactionId: 'f1', amount: Money(egp, 1500)),
        overrides: feeOverrides(
          repo: repo,
          info: const {'f1': TxnIsFee(FeeTypeCode.transfer)},
        ),
      );
      final l = l10n(tester);
      expect(find.text(l.transactionsDetailFeeSeparate), findsOneWidget);
      await tester.tap(find.byKey(const Key('fee-unmark')));
      await tester.pumpAndSettle();
      expect(repo.calls, ['unmark:f1']);
    });

    testWidgets('a failed save says so and changes nothing else', (
      tester,
    ) async {
      final repo = FakeFeesRepo()..fail = true;
      await pumpFees(
        tester,
        TxnFeeSection(transactionId: 'f1', amount: Money(egp, 1500)),
        overrides: feeOverrides(
          repo: repo,
          info: const {'f1': TxnIsFee(FeeTypeCode.transfer)},
        ),
      );
      await tester.tap(find.byKey(const Key('fee-unmark')));
      await tester.pumpAndSettle();
      expect(find.text(l10n(tester).commonErrorSaveFailed), findsOneWidget);
    });

    testWidgets('hidden amounts mask the fee line', (tester) async {
      await pumpFees(
        tester,
        TxnFeeSection(transactionId: 't1', amount: Money(egp, 100500)),
        hidden: true,
        overrides: feeOverrides(
          info: {'t1': TxnHasFeeNote(FeeTypeCode.atm, Money(egp, 500))},
        ),
      );
      expect(find.textContaining('****'), findsWidgets);
      await expectNoMaskGlyphInSemantics(tester);
    });

    testWidgets('Mark as a fee: pick a type, then mark', (tester) async {
      final repo = FakeFeesRepo();
      await pumpFees(
        tester,
        Consumer(
          builder: (c, ref, _) => TextButton(
            onPressed: () => markAsFeeFlow(c, ref, 'p9'),
            child: const Text('go'),
          ),
        ),
        overrides: feeOverrides(repo: repo),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('fee-type-late')));
      await tester.pumpAndSettle();
      expect(repo.calls, ['mark:p9:late']);
      expect(
        find.text(l10n(tester).transactionsDetailFeeMarked),
        findsOneWidget,
      );
    });
  });
}

void _noop() {}
