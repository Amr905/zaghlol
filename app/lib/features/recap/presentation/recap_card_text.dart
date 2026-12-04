// T-395 (S-28): the words and figures of one recap card, built from the
// stored figures and l10n at show time (the row holds no text). One model
// feeds the viewer, the screen-reader label and the share image; the share
// image never gets an amount (FR-RCP-03). With the app-wide hide-amounts
// switch on (D-67) the viewer masks amounts through `chartMoney`.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/locale_providers.dart';
import '../../insights/presentation/charts/chart_format.dart';
import '../application/recap_view_providers.dart';

/// A card of the story: the opening card, then the cards `selectRecap` picks.
final class RecapSlot {
  const RecapSlot.opening() : card = null;
  const RecapSlot(RecapCard this.card);
  final RecapCard? card;
}

/// The slots of [entry]: opening first, then the selected cards.
List<RecapSlot> recapSlotsOf(RecapEntry entry) {
  final plan = selectRecap(entry.payload.figures);
  return [
    const RecapSlot.opening(),
    if (plan != null)
      for (final c in plan.cards) RecapSlot(c),
  ];
}

RecapTone recapToneOf(RecapEntry entry) =>
    selectRecap(entry.payload.figures)?.tone ?? RecapTone.good;

/// What a card shows.
final class RecapCardText {
  const RecapCardText({this.headline, this.label, this.line, this.amountBased});

  /// The big figure (a percent, a name, a weekday).
  final String? headline;

  /// A short line under the headline.
  final String? label;

  /// A supporting line (best month, month comparison).
  final String? line;

  /// Set when the card is about money: the share image drops [headline].
  final bool? amountBased;

  String get spoken => [
    headline,
    label,
    line,
  ].whereType<String>().where((s) => s.isNotEmpty).join('. ');
}

/// The month the cycle starting on [periodStart] is named after.
String recapMonthName(String periodStart, String lang, {int monthsBack = 0}) {
  final start = CivilDate.tryParse(periodStart);
  if (start == null) return '';
  final m = cycleLabelMonth(start);
  return DateFormat.MMMM(lang).format(DateTime(m.year, m.month - monthsBack));
}

String _weekdayName(int weekday, String lang) =>
    DateFormat.EEEE(lang).format(DateTime(2024, 1, weekday)); // 1 Jan 2024: Mon

/// Spent share of income in basis points, BigInt-safe; null without income.
int? spentBps(Money income, Money spend) {
  if (income.minor <= 0) return null;
  return (BigInt.from(spend.minor) *
          BigInt.from(10000) ~/
          BigInt.from(income.minor))
      .toInt();
}

RecapCardText recapCardText(
  WidgetRef ref,
  BuildContext context,
  RecapEntry entry,
  RecapSlot slot, {
  bool forShare = false,
}) {
  final l = AppLocalizations.of(context);
  final lang = Localizations.localeOf(context).languageCode;
  final f = entry.payload.figures;
  final digits = ref.watch(digitsModeProvider(lang));
  final card = slot.card;
  if (card == null) {
    final days = f.daysWithData;
    return RecapCardText(
      headline: recapMonthName(entry.periodStart, lang),
      label: l.insightsRecapOpening(days, digits.render('$days')),
    );
  }
  switch (card.kind) {
    case RecapCardKind.saved:
      if (card.copyKey == RecapCopyKey.savedHard) {
        final bps = spentBps(f.income, f.netSpend) ?? 0;
        return RecapCardText(
          headline: chartPercentBp(ref, context, bps),
          label: l.insightsRecapSpentLabel,
        );
      }
      return RecapCardText(
        headline: chartPercentBp(ref, context, f.savedBps ?? 0),
        label: l.insightsRecapSavedLabel,
        line: card.copyKey == RecapCopyKey.savedBest
            ? l.insightsRecapSavedBest
            : null,
      );
    case RecapCardKind.topMerchant:
      final key = f.topMerchantKey ?? '';
      final name =
          ref.watch(recapMerchantNameProvider((key: key, lang: lang))).value ??
          '';
      final n = f.topMerchantVisits;
      return RecapCardText(
        headline: name,
        label: l.insightsRecapMerchant(
          l.commonUnitVisits(n, digits.render('$n')),
        ),
      );
    case RecapCardKind.quietestDay:
      return RecapCardText(
        headline: l.insightsRecapQuietWeekday(
          _weekdayName(f.quietestWeekday ?? 1, lang),
        ),
      );
    case RecapCardKind.categoryChange:
      final bps = f.categoryChangeBps ?? 0;
      final percent = chartPercentBp(ref, context, bps.abs());
      final category = chartCategoryName(ref, context, f.categoryChangeId);
      final month = recapMonthName(entry.periodStart, lang, monthsBack: 1);
      return RecapCardText(
        headline: percent,
        label: bps <= 0
            ? l.insightsRecapCategoryDown(category, percent, month)
            : l.insightsRecapCategoryUp(category, percent, month),
      );
    case RecapCardKind.goals:
      final amount = chartMoney(ref, context, f.goalEntriesTotal!);
      return RecapCardText(
        headline: forShare ? null : amount,
        label: forShare ? null : l.insightsRecapGoals(amount),
        amountBased: true,
      );
  }
}
