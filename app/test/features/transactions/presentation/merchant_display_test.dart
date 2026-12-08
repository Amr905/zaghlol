// T-430: one display name for a merchant (raw first, then the key).

import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations_en.dart';
import 'package:zaghlol/features/transactions/presentation/instapay_title.dart';
import 'package:zaghlol/features/transactions/presentation/merchant_display.dart';

import 'list/list_harness.dart';

void main() {
  test('raw first, then norm, blank is null', () {
    expect(merchantDisplayName('Talabat', 'talabat'), 'Talabat');
    expect(merchantDisplayName(null, 'talabat'), 'talabat');
    expect(merchantDisplayName('  ', 'talabat'), 'talabat');
    expect(merchantDisplayName(null, ' '), isNull);
  });

  test(
    'InstaPay title: a raw name equal to the counterparty is not a rename',
    () {
      final t = txnRec(
        'i',
        merchant: 'ahmed',
        merchantRaw: 'Ahmed',
        counterpartyKind: 'ipa',
        counterpartyValue: 'Ahmed',
      );
      expect(instapayLines(AppLocalizationsEn(), t), isNotNull);
    },
  );
}
