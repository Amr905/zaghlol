import '../fees/fee_type.dart';
import '../normalize/amount_parser.dart';

import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../merchant/merchant_cleaner.dart';

/// Where a message came from. Templates and sender rules are filtered by it.
enum RegistryChannel {
  sms('sms'),
  notification('notification'),
  share('share'),
  shortcutMessage('shortcut_message'),
  applePay('apple_pay'),

  /// T-161: text read from a screenshot or receipt image on the phone. There
  /// is no sender: templates of every institution that declare this channel
  /// are tried (`ParsingPipeline.parseOcr`).
  ocr('ocr');

  const RegistryChannel(this.wire);
  final String wire;

  static RegistryChannel? fromWire(String text) {
    for (final c in values) {
      if (c.wire == text) {
        return c;
      }
    }
    return null;
  }
}

/// Money direction a template declares (parsing-engine §3).
enum TemplateDirection {
  expense,
  income,

  /// No money moves (balance-only notices).
  neutral;

  static TemplateDirection? fromWire(String text) {
    for (final d in values) {
      if (d.name == text) {
        return d;
      }
    }
    return null;
  }
}

/// Event values of parsing-engine §3.
enum TemplateEvent {
  cardPurchase('card_purchase'),
  cardPurchaseFx('card_purchase_fx'),
  atmWithdrawal('atm_withdrawal'),
  transferOut('transfer_out'),
  transferIn('transfer_in'),
  instapayOut('instapay_out'),
  instapayIn('instapay_in'),
  salary('salary'),
  refund('refund'),
  reversal('reversal'),
  declined('declined'),
  fee('fee'),
  ccPayment('cc_payment'),
  fxConversion('fx_conversion'),
  pendingAuth('pending_auth'),
  settled('settled'),
  walletTopup('wallet_topup'),
  bnplInstallment('bnpl_installment'),
  balanceOnly('balance_only'),

  /// T-241: a card payment-due reminder or statement. Never a transaction:
  /// the pipeline returns a `ParseNotice` for these events.
  ccDue('cc_due'),
  ccStatement('cc_statement');

  const TemplateEvent(this.wire);
  final String wire;

  static TemplateEvent? fromWire(String text) {
    for (final e in values) {
      if (e.wire == text) {
        return e;
      }
    }
    return null;
  }
}

/// Named groups a pattern may use (parsing-engine §3).
const Set<String> templateGroupNames = {
  'amount',
  'cur',
  'oamount',
  'ocur',
  'acur',
  'last4',
  'merchant',
  'counterparty',
  'ipa',
  'phone',
  'balance',
  'available',
  'ref',
  'date',
  'time',
  // T-241 notices: `amount` is the total due.
  'mindue',
  'duedate',
  'stmtdate',
  // T-309: a conversion / foreign-transaction fee in the same message, in
  // `feecur` (absent: the charge's currency). Never added to the amount.
  'fee',
  'feecur',
};

/// A pattern compiled once at load. [source] is the text as written in the
/// registry (used for the Guard export); [regex] is the folded, compiled
/// form that runs against folded message text.
final class CompiledPattern {
  const CompiledPattern(this.source, this.regex);

  final String source;
  final RegExp regex;
}

enum SenderMatchKind { exact, regex }

/// A sender id rule. For [SenderMatchKind.exact], [value] is compared
/// case-insensitively; for regex, [regex] is set.
final class SenderRule {
  const SenderRule(
    this.kind,
    this.value,
    this.regex, {
    this.templateOnly = false,
  });

  /// Too generic to trust alone (e.g. `EG`): only a template match files the
  /// message under the institution; anything else is an unknown sender.
  final bool templateOnly;

  final SenderMatchKind kind;
  final String value;
  final CompiledPattern? regex;
}

/// Date field format and year policy of a template.
final class DatePolicy {
  const DatePolicy(this.format, this.nearestPast, {this.nearestFuture = false});

  /// Tokens `d`, `dd`, `M`, `MM`, `yy`, `yyyy` and separators `/ - .`.
  final String format;

  /// With no year in the message, take the year that puts the date nearest
  /// in the past to `receivedAt` (parsing-engine §4).
  final bool nearestPast;

  /// T-241: a `duedate` with no year takes the nearest date on or after
  /// `receivedAt` (a due date is ahead of the message). `date` and `stmtdate`
  /// keep the past policy.
  final bool nearestFuture;
}

final class Template {
  const Template({
    required this.id,
    required this.version,
    required this.lang,
    required this.channels,
    required this.event,
    required this.direction,
    required this.baseConfidencePermille,
    required this.pattern,
    required this.currencyMap,
    required this.date,
    required this.locale,
    required this.isAvailableLimit,
    required this.groupNames,
    this.strongSenderOnly = false,
    this.counterpartyOwnAccount = false,
    this.feeType,
    this.feeIncluded = false,
  });

  /// T-385: the template's own fee type (`feeType` key); first step of
  /// `feeTypeOf`.
  final FeeType? feeType;

  /// T-385: the wording says the `fee` is already inside `amount`. Only a
  /// template can say so; the generic parser never does.
  final bool feeIncluded;

  final String id;
  final int version;

  /// T-248: skipped when the sender only matched a `templateOnly` rule (a
  /// generic id such as `EG`); for broad shapes with no bank-specific marker.
  final bool strongSenderOnly;

  /// Fix 70 (M-1): the wording itself proves the counterparty is the user's
  /// own account (`to your credit card`). Only then is it stored `own_account`.
  final bool counterpartyOwnAccount;

  /// `ar` or `en`.
  final String lang;
  final Set<RegistryChannel> channels;
  final TemplateEvent event;
  final TemplateDirection direction;

  /// Base confidence in thousandths (`0.98` in JSON is 980): no floating
  /// point anywhere in the engine.
  final int baseConfidencePermille;
  final CompiledPattern pattern;

  /// Folded marker text (`جم`) to ISO code, template data (T-013).
  final Map<String, String> currencyMap;
  final DatePolicy? date;
  final NumberLocale locale;
  final bool isAvailableLimit;
  final Set<String> groupNames;
}

final class Institution {
  const Institution({
    required this.code,
    required this.nameAr,
    required this.nameEn,
    required this.country,
    required this.defaultCurrency,
    required this.senders,
    required this.packages,
    required this.walletCardNames,
    required this.last4,
    required this.drop,
    required this.templates,
  });

  final String code;
  final String nameAr;
  final String nameEn;
  final String country;
  final Currency defaultCurrency;
  final List<SenderRule> senders;
  final List<String> packages;
  final List<String> walletCardNames;
  final List<CompiledPattern> last4;
  final List<CompiledPattern> drop;
  final List<Template> templates;

  int get maxTemplateVersion =>
      templates.fold(0, (m, t) => t.version > m ? t.version : m);
}

/// Parsed `shared.json`: data that does not belong to one institution.
final class SharedConfig {
  const SharedConfig({
    required this.globalDrop,
    required this.globalLast4,
    required this.shortcutKeywords,
    required this.senderHints,
    required this.bodyHints,
    required this.alwaysCapture,
    required this.merchantCleaning,
  });

  static final SharedConfig empty = SharedConfig(
    globalDrop: const [],
    globalLast4: const [],
    shortcutKeywords: const [],
    senderHints: const [],
    bodyHints: const [],
    alwaysCapture: const [],
    merchantCleaning: MerchantCleaningConfig.defaults,
  );

  final List<CompiledPattern> globalDrop;
  final List<CompiledPattern> globalLast4;
  final List<String> shortcutKeywords;
  final List<CompiledPattern> senderHints;
  final List<CompiledPattern> bodyHints;
  final List<String> alwaysCapture;
  final MerchantCleaningConfig merchantCleaning;
}
