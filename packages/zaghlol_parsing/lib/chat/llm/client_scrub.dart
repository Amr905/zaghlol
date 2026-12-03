/// Client scrub (T-328, FR-LLM-03): phones, e-mails, InstaPay addresses and
/// digit runs of 8 or more become neutral tokens before anything else runs.
/// Pure, total, never throws, never logs.
library;

import 'loose_text.dart';
import 'mask_models.dart';

final RegExp _address = RegExp(
  r'[\p{L}\p{N}._%+\-]+@[\p{L}\p{N}\-]+(?:\.[\p{L}\p{N}\-]+)*',
  unicode: true,
);
// "ahmed @ instapay": spaces around the @ before an InstaPay domain.
final RegExp _spacedIpa = RegExp(
  r'[\p{L}\p{N}._%+\-]+ ?@ ?instapay\b',
  unicode: true,
);
// Egyptian mobile with a prefix and any of space, dot, dash between digits:
// "0100.000.0000", "010 00 00 00 00", "+20 100 000 0000".
final RegExp _sepPhone = RegExp(
  r'(?<![0-9])(?:\+?20|0020|0)[ .\-]?1[0125](?:[ .\-]?[0-9]){8}(?![0-9])',
);

// Digit groups joined by one separator each (space, dot, comma, slash,
// underscore, dash; Arabic and fullwidth forms are folded to these first):
// "0100 123 4567", "4111.1111.1111.1111", "01 00 12 34 567" (BUG-023).
// Amounts and dates in this shape are kept (see [_keepsAsTyped]).
final RegExp _digitRun = RegExp(r'\+?[0-9]+(?:[ .,/_\-][0-9]+)*');
// A typed amount: 1,250,000 / 1,250,000.50 / 1250000.50 (FR-LLM-03 keeps
// amounts; at most 12 digits when comma-grouped, 7 when not).
final RegExp _amountShape = RegExp(
  r'^(?:[0-9]{1,3}(?:,[0-9]{3}){1,3}|[0-9]{1,7})(?:\.[0-9]{1,2})?$',
);
// A date: 15/12/2025, 15-12-2025, 15.12.2025, 2025-12-15.
final RegExp _dateShape = RegExp(
  r'^(?:[0-9]{1,2}[/.\-][0-9]{1,2}[/.\-](?:[0-9]{2}|[0-9]{4})|[0-9]{4}[/.\-][0-9]{1,2}[/.\-][0-9]{1,2})$',
);

/// True for a digit run that is an amount or a date as typed: it stays.
bool _keepsAsTyped(String run) =>
    _amountShape.hasMatch(run) || _dateShape.hasMatch(run);
final RegExp _egPhone = RegExp(r'^(?:0020|20)?0?1[0125][0-9]{8}$');
final RegExp _landline = RegExp(r'^0[2-9][0-9]{7,8}$');

const _tokens = {
  ScrubKind.phone: '⟦PHONE⟧',
  ScrubKind.email: '⟦EMAIL⟧',
  ScrubKind.ipa: '⟦IPA⟧',
  ScrubKind.number: '⟦NUMBER⟧',
};

/// The four scrub tokens (the masker leaves them alone).
const Set<String> scrubTokenTexts = {'⟦PHONE⟧', '⟦EMAIL⟧', '⟦IPA⟧', '⟦NUMBER⟧'};

abstract final class ClientScrub {
  /// Replaces sensitive literals in [text]. Typed `⟦` / `⟧` characters are
  /// dropped first so a user cannot forge a token. Amounts, percentages and
  /// periods typed by the user stay (FR-LLM-03); a bare run of 4 to 7 digits
  /// stays.
  static ScrubResult apply(String text) {
    try {
      return _apply(text.replaceAll(RegExp('[⟦⟧]'), ''));
    } on Object {
      // Fail closed: nothing readable leaves.
      return const ScrubResult('⟦NUMBER⟧', [
        ScrubToken(ScrubKind.number, '⟦NUMBER⟧'),
      ], failed: true);
    }
  }

  static ScrubResult _apply(String text) {
    final folded = scrubFold(text);
    final f = folded.text;
    final spans = <_Span>[];

    for (final m in _address.allMatches(f)) {
      final domain = f
          .substring(m.group(0)!.indexOf('@') + 1 + m.start, m.end)
          .trim();
      spans.add(
        _Span(
          m.start,
          m.end,
          domain.contains('.') ? ScrubKind.email : ScrubKind.ipa,
        ),
      );
    }
    for (final m in _spacedIpa.allMatches(f)) {
      spans.add(_Span(m.start, m.end, ScrubKind.ipa));
    }
    for (final m in _sepPhone.allMatches(f)) {
      spans.add(_Span(m.start, m.end, ScrubKind.phone));
    }
    // A digit run that touches an address or phone match is checked again on
    // the parts outside that match, so a card number next to a phone is still
    // scrubbed (BUG-023 review).
    final matched = List.of(spans);
    for (final m in _digitRun.allMatches(f)) {
      for (final (a, b) in _uncovered(m.start, m.end, matched)) {
        for (final p in _digitRun.allMatches(f.substring(a, b))) {
          final raw = p.group(0)!;
          final digits = raw.replaceAll(RegExp('[^0-9]'), '');
          if (digits.length < 8 || _keepsAsTyped(raw)) {
            continue;
          }
          final plus = raw.startsWith('+');
          final phone =
              plus || _egPhone.hasMatch(digits) || _landline.hasMatch(digits);
          spans.add(
            _Span(
              a + p.start,
              a + p.end,
              phone ? ScrubKind.phone : ScrubKind.number,
            ),
          );
        }
      }
    }
    spans.sort((a, b) => a.start.compareTo(b.start));
    // Addresses were added first, so overlap removal keeps them.
    final kept = <_Span>[];
    for (final s in spans) {
      if (kept.isEmpty || s.start >= kept.last.end) {
        kept.add(s);
      }
    }
    final out = applyReplacements(text, folded, [
      for (final s in kept) SpanReplacement(s.start, s.end, _tokens[s.kind]!),
    ]);
    return ScrubResult(out, [
      for (final s in kept) ScrubToken(s.kind, _tokens[s.kind]!),
    ]);
  }
}

/// The parts of `[start, end)` that no span of [taken] covers.
List<(int, int)> _uncovered(int start, int end, List<_Span> taken) {
  final hits = [
    for (final t in taken)
      if (t.start < end && start < t.end) t,
  ]..sort((x, y) => x.start.compareTo(y.start));
  final out = <(int, int)>[];
  var at = start;
  for (final t in hits) {
    if (t.start > at) out.add((at, t.start));
    if (t.end > at) at = t.end;
  }
  if (at < end) out.add((at, end));
  return out;
}

final class _Span {
  _Span(this.start, this.end, this.kind);

  final int start;
  final int end;
  final ScrubKind kind;
}
