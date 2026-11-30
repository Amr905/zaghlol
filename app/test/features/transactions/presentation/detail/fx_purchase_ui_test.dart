// T-309 (D-97) S-11 row and S-12 detail of a purchase in another currency on
// an EGP card, ar and en: the estimate shows ≈ with "USD 31.00 × 50.00"
// under it (list, day header, detail chip), a confirmed one shows the exact
// EGP with the original, and the two corrections reach the repository.
// Synthetic data only.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/features/transactions/data/transaction_detail_reader.dart';
import 'package:zaghlol/features/transactions/domain/transaction.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../detail_edit_harness.dart';
import '../list/list_harness.dart';

const _ar = Locale('ar', 'EG');

TransactionRecord fxRec(
  String id, {
  required bool estimated,
  FxRateSource source = FxRateSource.daily,
  int minor = 155000,
  Money? original,
  int? rateE9 = 50000000000,
  Currency? currency,
}) {
  final r = txnRec(
    id,
    merchant: 'Synthstore',
    minor: minor,
    currency: currency,
  );
  return TransactionRecord(
    id: r.id,
    accountId: r.accountId,
    source: r.source,
    direction: r.direction,
    status: r.status,
    amount: r.amount,
    originalAmount: original ?? Money(usd, 3100),
    occurredAt: r.occurredAt,
    occurredTzOffsetMin: r.occurredTzOffsetMin,
    merchantNorm: r.merchantNorm,
    categoryId: r.categoryId,
    categorySource: r.categorySource,
    isUserVerified: false,
    isInternal: false,
    amountEstimated: estimated,
    fxRateE9: rateE9,
    fxRateSource: rateE9 == null ? null : source,
    createdAt: r.createdAt,
    updatedAt: r.updatedAt,
  );
}

/// Without bidi isolates and with Western digits, to compare text in both
/// languages.
String _plain(String s) {
  final b = StringBuffer();
  for (final u
      in s.replaceAll(RegExp('[\u2066-\u2069\u200E\u200F]'), '').runes) {
    b.writeCharCode(u >= 0x0660 && u <= 0x0669 ? u - 0x0660 + 0x30 : u);
  }
  return b.toString().replaceAll('\u066B', '.').replaceAll('\u066C', ',');
}

List<String> _texts(WidgetTester tester) => [
  for (final e in find.byType(RichText).evaluate())
    _plain((e.widget as RichText).text.toPlainText()),
];

bool _has(WidgetTester tester, Pattern p) =>
    _texts(tester).any((t) => t.contains(p));

void main() {
  setUpAll(initDateFormatting);

  for (final (name, locale) in [('en', const Locale('en')), ('ar', _ar)]) {
    group('list ($name)', () {
      testWidgets('an estimate shows ≈ and "USD 31.00 × 50.00"; the day '
          'header shows ≈ too', (tester) async {
        await pumpList(
          tester,
          Harness(FakeRepo([fxRec('e', estimated: true)])),
          locale: locale,
        );
        expect(tester.takeException(), isNull);
        expect(_has(tester, RegExp(r'≈ .*1,550\.00')), isTrue);
        expect(_has(tester, RegExp(r'31\.00.* × 50\.00')), isTrue);
        // The day total: ≈ as well.
        expect(
          _texts(tester).where((t) => t.contains('≈')).length,
          greaterThanOrEqualTo(2),
        );
        // Read aloud as approximate.
        final approx = name == 'en' ? 'approximately' : 'تقريباً';
        expect(find.bySemanticsLabel(RegExp(approx)), findsWidgets);
      });

      testWidgets('a bank-confirmed one shows the exact EGP and the '
          'original, no ≈', (tester) async {
        await pumpList(
          tester,
          Harness(
            FakeRepo([
              fxRec(
                'x',
                estimated: false,
                source: FxRateSource.bank,
                minor: 156000,
                rateE9: 50322580645,
              ),
            ]),
          ),
          locale: locale,
        );
        expect(_has(tester, '≈'), isFalse);
        expect(_has(tester, '1,560.00'), isTrue);
        expect(_has(tester, RegExp(r'31\.00.* × 50\.32')), isTrue);
      });
    });

    group('detail ($name)', () {
      testWidgets('an estimate: ≈ amount, the chip, original, rate with its '
          'source, the fee and both actions', (tester) async {
        final r = fxRec('a', estimated: true);
        final fee = txnRec('fee', minor: 4650, direction: TxnDirection.fee);
        await pumpDetail(
          tester,
          Harness(FakeRepo([r])),
          detail: AsyncData(TxnDetail(record: r, rawBody: null, fee: fee)),
          locale: locale,
        );
        expect(tester.takeException(), isNull);
        final en = name == 'en';
        expect(_has(tester, RegExp(r'≈ .*1,550\.00')), isTrue);
        expect(
          find.text(
            en
                ? 'Approximate until the bank confirms'
                : 'تقريبي لحد ما البنك يأكد',
          ),
          findsOneWidget,
        );
        expect(find.text(en ? 'Original' : 'الأصلي'), findsOneWidget);
        expect(_has(tester, en ? "Today's rate" : 'سعر النهارده'), isTrue);
        expect(find.text(en ? 'Fee' : 'الرسوم'), findsOneWidget);
        expect(_has(tester, '46.50'), isTrue);
        await tester.scrollUntilVisible(
          find.text(en ? 'Change the rate' : 'غيّر السعر'),
          200,
        );
        expect(
          find.text(en ? 'I have the amount in EGP' : 'عندي المبلغ بالجنيه'),
          findsOneWidget,
        );
      });

      testWidgets('a confirmed one: no chip, bank rate', (tester) async {
        final r = fxRec('a', estimated: false, source: FxRateSource.bank);
        await pumpDetail(
          tester,
          Harness(FakeRepo([r])),
          detail: AsyncData(detailOf(r)),
          locale: locale,
        );
        expect(_has(tester, '≈'), isFalse);
        expect(
          find.text(
            name == 'en'
                ? 'Approximate until the bank confirms'
                : 'تقريبي لحد ما البنك يأكد',
          ),
          findsNothing,
        );
        expect(_has(tester, name == 'en' ? 'Bank rate' : 'سعر البنك'), isTrue);
      });

      testWidgets('text scale 1.3 does not overflow', (tester) async {
        final r = fxRec('a', estimated: true);
        await pumpDetail(
          tester,
          Harness(FakeRepo([r])),
          detail: AsyncData(detailOf(r)),
          locale: locale,
          textScale: 1.3,
        );
        expect(tester.takeException(), isNull);
      });
    });
  }

  testWidgets('«غيّر السعر»: a typed Arabic-digit rate reaches the repository '
      'as an exact user rate', (tester) async {
    final r = fxRec('a', estimated: true);
    final repo = NoteRepo([r]);
    await pumpDetail(
      tester,
      Harness(FakeRepo([r])),
      repo: repo,
      detail: AsyncData(detailOf(r)),
      locale: _ar,
    );
    await tester.scrollUntilVisible(find.text('غيّر السعر'), 200);
    await tester.tap(find.text('غيّر السعر'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '٤٩\u066B٧٥');
    await tester.tap(find.text('احفظ').last);
    await tester.pumpAndSettle();
    expect(repo.edits.single.fx, isA<FxUserRate>());
    expect((repo.edits.single.fx! as FxUserRate).rateE9, 49750000000);
  });

  testWidgets('«عندي المبلغ بالجنيه»: an invalid amount stays open; a valid '
      'one is saved as the billed EGP amount', (tester) async {
    final r = fxRec('a', estimated: true);
    final repo = NoteRepo([r]);
    await pumpDetail(
      tester,
      Harness(FakeRepo([r])),
      repo: repo,
      detail: AsyncData(detailOf(r)),
    );
    await tester.scrollUntilVisible(find.text('Change the rate'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('I have the amount in EGP'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '0');
    await tester.tap(find.text('Save').last);
    await tester.pumpAndSettle();
    expect(repo.edits, isEmpty);
    expect(find.text('Enter an amount above zero'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, '1,560.00');
    await tester.tap(find.text('Save').last);
    await tester.pumpAndSettle();
    final fx = repo.edits.single.fx! as FxBilledAmount;
    expect(fx.billed, Money(egp, 156000));
  });

  testWidgets('kept in USD because no rate was known: the banner asks for '
      'the EGP amount', (tester) async {
    final r = txnRec('a', minor: 3100, currency: usd);
    await pumpDetail(
      tester,
      Harness(FakeRepo([r])),
      detail: AsyncData(detailOf(r)),
      locale: _ar,
    );
    expect(find.text('ما عرفناش السعر، اكتب المبلغ بالجنيه'), findsOneWidget);
  });
}
