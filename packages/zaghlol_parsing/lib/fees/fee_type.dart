import '../normalize/text_normalizer.dart';
import '../registry/registry_models.dart';

/// Type of a fee (plan-ahead §3.4, FR-FEE-01). Stored by [wire] name.
enum FeeType {
  fx('fx'),
  atm('atm'),
  transfer('transfer'),
  wallet('wallet'),
  card('card'),
  late('late'),
  other('other');

  const FeeType(this.wire);
  final String wire;

  /// The type with this wire name, or null when unknown.
  static FeeType? fromWire(String? text) {
    for (final t in values) {
      if (t.wire == text) {
        return t;
      }
    }
    return null;
  }
}

/// Names the type of a fee. Pure; first hit wins:
/// 1. [templateFeeType], the template's own `feeType` field;
/// 2. [parentEvent]: `card_purchase_fx` is fx, `atm_withdrawal` atm,
///    `instapay_out` / `transfer_out` transfer, `wallet_topup` wallet;
/// 3. the keyword table (Arabic and English) on [feeText];
/// 4. [FeeType.other].
/// T-434: [FeeType.atm] means "ATM at another bank" (plan-ahead copy), so
/// whichever step names it, it stands only when [feeText] says the machine
/// was another bank's ([_otherBankCues]); an ATM fee without that cue (an
/// own-bank machine, or the message doesn't say) is a fee on the user's card,
/// [FeeType.card] (Lead decision 2026-12-08).
FeeType feeTypeOf(
  FeeType? templateFeeType,
  String feeText,
  TemplateEvent? parentEvent,
) {
  final type = _feeTypeOf(templateFeeType, feeText, parentEvent);
  if (type == FeeType.atm && !_hasOtherBankCue(feeText)) {
    return FeeType.card;
  }
  return type;
}

FeeType _feeTypeOf(
  FeeType? templateFeeType,
  String feeText,
  TemplateEvent? parentEvent,
) {
  if (templateFeeType != null) {
    return templateFeeType;
  }
  final fromEvent = switch (parentEvent) {
    TemplateEvent.cardPurchaseFx => FeeType.fx,
    TemplateEvent.atmWithdrawal => FeeType.atm,
    TemplateEvent.instapayOut || TemplateEvent.transferOut => FeeType.transfer,
    _ => null,
  };
  if (fromEvent != null) {
    return fromEvent;
  }
  final text = foldKey(feeText);
  for (final entry in _keywordTable) {
    for (final k in entry.$2) {
      if (_has(text, k)) {
        return entry.$1;
      }
    }
  }
  return FeeType.other;
}

/// Most specific first. Keywords are in `foldKey` form (`ة` as `ه`, `أ` as
/// `ا`, lower case).
final List<(FeeType, List<String>)> _keywordTable = [
  (
    FeeType.wallet,
    _fold(const ['wallet', 'cash out', 'cashout', 'محفظه', 'كاش اوت']),
  ),
  (FeeType.atm, _fold(const ['atm', 'سحب', 'withdrawal'])),
  (FeeType.late, _fold(const ['late', 'overdue', 'تاخير', 'متاخر'])),
  (
    FeeType.card,
    _fold(const [
      'annual',
      'admin',
      'statement fee',
      'مصاريف سنويه',
      'سنويه',
      'اداريه',
      'كشف حساب',
    ]),
  ),
  (
    FeeType.transfer,
    _fold(const ['transfer', 'instapay', 'تحويل', 'انستاباي']),
  ),
];

/// T-434: words that say the ATM belonged to another bank (`foldKey` form).
final List<String> _otherBankCues = _fold(const [
  'other bank',
  'other banks',
  'another bank',
  'non nbe',
  'بنك اخر',
  'بنك تاني',
  'بنوك اخري',
  'بنوك اخرى',
]);

bool _hasOtherBankCue(String feeText) {
  final text = foldKey(feeText);
  for (final k in _otherBankCues) {
    if (_has(text, k)) {
      return true;
    }
  }
  return false;
}

List<String> _fold(List<String> keys) => [for (final k in keys) foldKey(k)];

final RegExp _ascii = RegExp(r'^[a-z ]+$');

/// Latin keywords match whole words (so `late` is not in `calculated`);
/// Arabic keywords match as substrings (prefixes such as `و` and `ب` attach).
bool _has(String text, String key) {
  if (!_ascii.hasMatch(key)) {
    return text.contains(key);
  }
  var from = 0;
  while (true) {
    final i = text.indexOf(key, from);
    if (i < 0) {
      return false;
    }
    final before = i == 0 ? '' : text[i - 1];
    final end = i + key.length;
    final after = end >= text.length ? '' : text[end];
    if (!_isLetter(before) && !_isLetter(after)) {
      return true;
    }
    from = i + 1;
  }
}

bool _isLetter(String c) =>
    c.isNotEmpty && c.codeUnitAt(0) >= 0x61 && c.codeUnitAt(0) <= 0x7a;
