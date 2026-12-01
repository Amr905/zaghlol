// T-311 (D-99): the pure rules of the one-by-one review after the SMS import
// (design note in docs/04-tasks/tasks/T-311.md). Pure Dart: no Flutter, no
// Drift. Nothing here logs; labels and last-4 digits are financial data.

import 'package:zaghlol_domain/zaghlol_domain.dart';

import 'account.dart';
import 'card_link.dart';

/// The accounts still waiting for the user, oldest first: every live (not
/// merged, not hidden, not cash) account whose id is not in [done]. Existing
/// accounts count once after an update; later only new ones appear.
List<Account> pendingReview(Iterable<Account> accounts, Set<String> done) => [
  for (final a in accounts)
    if (!a.isMerged &&
        !a.isHidden &&
        a.kind != AccountKind.cash &&
        !a.isDefaultCash &&
        !done.contains(a.id))
      a,
];

/// What the review step shows about an account, from its stored
/// transactions (the raw messages are never kept).
final class ReviewFacts {
  const ReviewFacts({
    this.txnCount = 0,
    this.lastAt,
    this.foreignCodes = const {},
    this.hasOwnBalance = false,
  });

  /// Live stored transactions on the account.
  final int txnCount;

  /// UTC time of the newest one.
  final DateTime? lastAt;

  /// Currencies other than the account's that its purchases were made in
  /// (the original amount's currency); they count in the billing currency.
  final Set<String> foreignCodes;

  /// A stored balance exists (it is in the account's own currency).
  final bool hasOwnBalance;

  bool get hasForeign => foreignCodes.isNotEmpty;
}

/// Facts from the newest stored transactions of an account billed in
/// [billing]. [txnCount] is the full count; [recent] only needs the newest
/// page.
ReviewFacts reviewFactsOf({
  required int txnCount,
  required Iterable<({DateTime at, Currency billed, Currency? original})>
  recent,
  required Currency billing,
}) {
  DateTime? last;
  final foreign = <String>{};
  for (final t in recent) {
    if (last == null || t.at.isAfter(last)) last = t.at;
    final o = t.original;
    if (o != null && o != billing) foreign.add(o.code);
    if (t.billed != billing) foreign.add(t.billed.code);
  }
  return ReviewFacts(txnCount: txnCount, lastAt: last, foreignCodes: foreign);
}

/// The card to ask about: the first link target on the same bank and in the
/// same currency as the card. Never applied by itself (T-250).
LinkTarget? suggestedLink(List<LinkTarget> targets, Currency currency) {
  for (final t in targets) {
    if (t.isSuggestion && t.account.defaultCurrency == currency) return t;
  }
  return null;
}

/// What the user decided on one step.
final class ReviewDecision {
  const ReviewDecision({
    required this.label,
    required this.kind,
    required this.currency,
    this.linkToId,
  });

  final String label;
  final AccountKind kind;
  final Currency currency;

  /// A bank account to link this debit card to; only set by the user's tap.
  final String? linkToId;
}

/// Whether the account's billing currency may be re-labelled: not with a
/// credit limit (it is in the old currency) and not while linked or holding
/// linked cards (T-266).
bool canRelabelCurrency(Account a, {required bool holdsLinkedCards}) =>
    a.creditLimit == null && !a.isLinked && !holdsLinkedCards;

/// The card as it would be after a retype, for ranking link targets before
/// the retype is saved.
Account asKind(Account a, AccountKind kind, Currency currency) => Account(
  id: a.id,
  kind: kind,
  label: a.label,
  defaultCurrency: currency,
  isHidden: a.isHidden,
  isDefaultCash: a.isDefaultCash,
  createdAt: a.createdAt,
  updatedAt: a.updatedAt,
  institutionCode: a.institutionCode,
  last4: a.last4,
  creditLimit: a.creditLimit,
  statementDueDay: a.statementDueDay,
  mergedIntoId: a.mergedIntoId,
  linkedAccountId: a.linkedAccountId,
);

/// The registry's names of one institution.
typedef InstitutionNames = ({String nameEn, String nameAr});

/// Longest stored label, in code points (the schema's CHECK).
const int _labelMax = 30;

/// Short English names for institutions whose registry name is long.
const Map<String, String> _shortEnglish = {'nbe': 'NBE'};

/// The institution's short English name: the registry's own for most, the
/// part before " / " for combined names, an override for a few long ones.
String englishShortName(String code, String nameEn) {
  final over = _shortEnglish[code];
  if (over != null) return over;
  final first = nameEn.split(' / ').first.trim();
  return first.isEmpty ? code.toUpperCase() : first;
}

/// T-312: the name a found account starts with: the institution's English
/// short name and the masked number (`NBE ••4321`). A label the user set
/// themselves is kept. [names] is null for an institution the registry does
/// not know (the stored label stays).
String defaultAccountName(Account a, InstitutionNames? names) {
  if (names == null) return a.label;
  final short = englishShortName(a.institutionCode ?? '', names.nameEn);
  final own = a.label.trim();
  final generated = {'', names.nameAr, names.nameEn, short, a.institutionCode};
  if (!generated.contains(own)) return a.label;
  final last4 = a.last4;
  if (last4 == null || last4.trim().isEmpty) return short;
  final tail = ' ••${last4.trim()}';
  final room = _labelMax - tail.runes.length;
  final base = short.runes.length <= room
      ? short
      : String.fromCharCodes(short.runes.take(room)).trim();
  return '$base$tail';
}
