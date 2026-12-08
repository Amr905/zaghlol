import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/l10n/digits_mode.dart';

void main() {
  test('Arabic-Indic percent', () {
    expect(DigitsMode.arabicIndic.percent('31'), '٣١٪');
    expect(DigitsMode.arabicIndic.percent('-5'), '-٥٪');
    expect(DigitsMode.arabicIndic.percent('0.5'), '٠٫٥٪');
    expect(DigitsMode.arabicIndic.render('31%'), '٣١٪');
  });
  test('Western percent', () {
    expect(DigitsMode.western.percent('31'), '31%');
    expect(DigitsMode.western.render('31%'), '31%');
  });
}
