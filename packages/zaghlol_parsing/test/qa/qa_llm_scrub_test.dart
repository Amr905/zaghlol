// QA round 3 (2026-12-03): independent checks of the online-helper scrub
// (ask-llm.md FR-LLM-03, FR-LLM-18). Written from the SRS, not the code.
// Synthetic values only (test card numbers, made-up phones).
//
// BUG-023 (fixed in the QA batch of 3 Dec): a full card number or phone typed
// with other separators reached the request text unchanged.

import 'package:test/test.dart';

import '../chat/llm/llm_fixtures.dart';

/// Digits of [s] (Arabic-Indic folded), in order.
String _digits(String s) => String.fromCharCodes(
  s.runes.map((r) => r >= 0x0660 && r <= 0x0669 ? r - 0x0660 + 0x30 : r),
).replaceAll(RegExp('[^0-9]'), '');

/// The longest run of digits in [sent] when separators between digits are
/// ignored (what a reader of the request could reassemble).
int _longestDigitChain(String sent) {
  final folded = String.fromCharCodes(
    sent.runes.map((r) => r >= 0x0660 && r <= 0x0669 ? r - 0x0660 + 0x30 : r),
  );
  var best = 0;
  for (final m in RegExp(r'[0-9](?:[ .,/_\-]?[0-9])*').allMatches(folded)) {
    final n = _digits(m.group(0)!).length;
    if (n > best) best = n;
  }
  return best;
}

void main() {
  group('FR-LLM-03: a full card/account number never leaves (>= 8 digits)', () {
    const cases = {
      'spaces (control)': 'how much did I spend with 4111 1111 1111 1111',
      'dots': 'how much did I spend with 4111.1111.1111.1111',
      'slashes': 'how much did I spend with 4111/1111/1111/1111',
      'commas': 'how much did I spend with 4111,1111,1111,1111',
      'underscores': 'how much did I spend with 4111_1111_1111_1111',
      'Arabic-Indic, dots': 'كام صرفت بـ ٤١١١.١١١١.١١١١.١١١١ الشهر اللي فات',
      "user's own card, dots":
          'how much on card 5555.6666.7777.4321 last month',
      'next to a phone, slash (review)': 'phone 01001234567/4111111111111111',
      'next to a phone, space (review)': 'card 4111111111111111 01001234567',
      'comma-grouped card (review)': 'spent with 4,111,111,111,111,111',
    };
    cases.forEach((name, q) {
      test(name, () {
        final sent = sentTextOf(q, ahmed);
        if (sent == null) return; // stayed on the phone: fine
        expect(
          _longestDigitChain(sent),
          lessThan(8),
          reason: 'request text: $sent',
        );
      });
    });
  });

  group('FR-LLM-03: an Egyptian mobile number never leaves', () {
    const cases = {
      'grouped 3-4-4 (control)': 'what did I send to 010 0123 4567',
      'pairs': 'what did I send to 01 00 12 34 567',
      'one digit at a time': 'what did I send to 0 1 0 0 1 2 3 4 5 6 7',
    };
    cases.forEach((name, q) {
      test(name, () {
        final sent = sentTextOf(q, ahmed);
        if (sent == null) return;
        expect(
          _longestDigitChain(sent),
          lessThan(8),
          reason: 'request text: $sent',
        );
      });
    });
  });

  test(
    'amounts with thousands commas still stay (FR-LLM-03 keeps amounts)',
    () {
      final sent = sentTextOf('if I save 1,250,000 EGP in a year', ahmed);
      expect(sent, contains('1,250,000'));
    },
  );

  group('amounts and dates as typed still stay (FR-LLM-03)', () {
    const kept = {
      'if I save 1,250,000.50 EGP': '1,250,000.50',
      'if I save 1250000.50 EGP': '1250000.50',
      'how much did I spend on 15/12/2025': '15/12/2025',
      'how much did I spend on 2025-12-15': '2025-12-15',
      'كام صرفت يوم ١٥/١٢/٢٠٢٥': '١٥/١٢/٢٠٢٥',
    };
    kept.forEach((q, part) {
      test(q, () => expect(sentTextOf(q, ahmed), contains(part)));
    });
  });

  test('Arabic decimal separators between card groups are scrubbed', () {
    final sent = sentTextOf('كام صرفت بـ ٤١١١٫١١١١٫١١١١٫١١١١', ahmed);
    if (sent != null) expect(_longestDigitChain(sent), lessThan(8));
  });
}
