@Tags(['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/features/transactions/data/transaction_detail_reader.dart';
import 'package:zaghlol/features/transactions/domain/transaction.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart' show FxRateSource;

import '../detail_edit_harness.dart';
import '../list/list_harness.dart';
import 'fx_purchase_ui_test.dart' show fxRec;

// T-309 (D-97) goldens, artboards 1a/1b: an estimated and a confirmed
// foreign purchase in S-11, and the estimate's S-12, ar/en light/dark.
// PNGs come from app-regen and are not generated locally.
void main() {
  setUpAll(initDateFormatting);
  for (final locale in [const Locale('ar', 'EG'), const Locale('en')]) {
    for (final dark in [false, true]) {
      final name = '${locale.languageCode}_${dark ? 'dark' : 'light'}';
      testWidgets('fx list $name', (tester) async {
        await pumpList(
          tester,
          Harness(
            FakeRepo([
              fxRec('e', estimated: true),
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
          dark: dark,
        );
        await expectLater(
          find.byType(Scaffold),
          matchesGoldenFile('goldens/fx_list_$name.png'),
        );
      });
      testWidgets('fx detail $name', (tester) async {
        final r = fxRec('a', estimated: true);
        await pumpDetail(
          tester,
          Harness(FakeRepo([r])),
          detail: AsyncData(
            TxnDetail(
              record: r,
              fee: txnRec('fee', minor: 4650, direction: TxnDirection.fee),
            ),
          ),
          locale: locale,
          dark: dark,
        );
        await expectLater(
          find.byType(Scaffold).last,
          matchesGoldenFile('goldens/fx_detail_$name.png'),
        );
      });
    }
  }
}
