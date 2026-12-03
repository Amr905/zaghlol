import '../money/money.dart';

/// Minimum days with data for a recap to exist (A-74).
const int recapMinDataDays = 14;

/// Minimum visits for the top-merchant card.
const int recapMinMerchantVisits = 3;

enum RecapTone { good, hard }

enum RecapCardKind { saved, topMerchant, quietestDay, categoryChange, goals }

/// Copy keys. `savedBest` exists only in the good tone.
enum RecapCopyKey {
  savedGood,
  savedBest,
  savedHard,
  topMerchantGood,
  topMerchantHard,
  quietestDayGood,
  quietestDayHard,
  categoryChangeGood,
  categoryChangeHard,
  goalsGood,
  goalsHard,
}

/// Figures of one period in one currency (FR-RCP-06). Null = not available.
final class RecapFigures {
  const RecapFigures({
    required this.income,
    required this.netSpend,
    required this.overBudget,
    required this.daysWithData,
    this.savedBps,
    this.previousBestSavedBps,
    this.topMerchantKey,
    this.topMerchantVisits = 0,
    this.quietestWeekday,
    this.categoryChangeId,
    this.categoryChangeBps,
    this.goalEntriesTotal,
  });

  final Money income;
  final Money netSpend;
  final bool overBudget;
  final int daysWithData;
  final int? savedBps;
  final int? previousBestSavedBps;
  final String? topMerchantKey;
  final int topMerchantVisits;

  /// 1 = Monday .. 7 = Sunday.
  final int? quietestWeekday;
  final String? categoryChangeId;
  final int? categoryChangeBps;
  final Money? goalEntriesTotal;
}

final class RecapCard {
  const RecapCard(this.kind, this.copyKey);
  final RecapCardKind kind;
  final RecapCopyKey copyKey;
}

final class RecapPlan {
  const RecapPlan(this.tone, this.cards);
  final RecapTone tone;
  final List<RecapCard> cards;
}

/// Hard month: spent more than earned, or over the overall budget.
bool isHardMonth(RecapFigures f) => f.netSpend > f.income || f.overBudget;

/// Whether the period has enough data for a recap.
bool recapQualifies(int daysWithData) => daysWithData >= recapMinDataDays;

/// Picks the cards (at most 5, fixed order) and the tone; null when the
/// period has too little data. Cards without their figures are dropped.
RecapPlan? selectRecap(RecapFigures f) {
  if (!recapQualifies(f.daysWithData)) return null;
  if (f.goalEntriesTotal != null &&
      f.goalEntriesTotal!.currency != f.income.currency) {
    throw ArgumentError('recap figures mix currencies');
  }
  final hard = isHardMonth(f);
  final tone = hard ? RecapTone.hard : RecapTone.good;
  RecapCopyKey pick(RecapCopyKey good, RecapCopyKey hardKey) =>
      hard ? hardKey : good;
  final cards = <RecapCard>[];

  final saved = f.savedBps;
  if (f.income.minor > 0 && saved != null) {
    final best =
        !hard &&
        saved > 0 &&
        f.previousBestSavedBps != null &&
        saved > f.previousBestSavedBps!;
    cards.add(
      RecapCard(
        RecapCardKind.saved,
        hard
            ? RecapCopyKey.savedHard
            : (best ? RecapCopyKey.savedBest : RecapCopyKey.savedGood),
      ),
    );
  }
  final key = f.topMerchantKey;
  if (key != null &&
      key.isNotEmpty &&
      f.topMerchantVisits >= recapMinMerchantVisits) {
    cards.add(
      RecapCard(
        RecapCardKind.topMerchant,
        pick(RecapCopyKey.topMerchantGood, RecapCopyKey.topMerchantHard),
      ),
    );
  }
  final wd = f.quietestWeekday;
  if (wd != null && wd >= 1 && wd <= 7) {
    cards.add(
      RecapCard(
        RecapCardKind.quietestDay,
        pick(RecapCopyKey.quietestDayGood, RecapCopyKey.quietestDayHard),
      ),
    );
  }
  if (f.categoryChangeId != null && f.categoryChangeBps != null) {
    cards.add(
      RecapCard(
        RecapCardKind.categoryChange,
        pick(RecapCopyKey.categoryChangeGood, RecapCopyKey.categoryChangeHard),
      ),
    );
  }
  final g = f.goalEntriesTotal;
  if (g != null && g.minor > 0) {
    cards.add(
      RecapCard(
        RecapCardKind.goals,
        pick(RecapCopyKey.goalsGood, RecapCopyKey.goalsHard),
      ),
    );
  }
  return RecapPlan(tone, cards);
}
