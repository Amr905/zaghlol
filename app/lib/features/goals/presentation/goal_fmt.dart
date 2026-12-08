// T-387: locale- and hide-amounts-aware text for the goals screens. Every
// amount goes through the shared formatters; masked amounts keep their unit.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/l10n/date_format.dart';
import '../../../core/ui/amount_semantics.dart';
import '../../../core/l10n/digits_mode.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/locale_providers.dart';
import '../../../core/l10n/money_format.dart';
import '../../../core/settings/settings_providers.dart';
import 'goal_view.dart';

class GoalFmt {
  GoalFmt(this.l, this.lang, this.digits, this.hidden);

  factory GoalFmt.of(BuildContext context, WidgetRef ref) {
    final lang = Localizations.localeOf(context).languageCode;
    return GoalFmt(
      AppLocalizations.of(context),
      lang,
      ref.watch(digitsModeProvider(lang)),
      ref.watch(hideAmountsProvider),
    );
  }

  final AppLocalizations l;
  final String lang;
  final DigitsMode digits;
  final bool hidden;

  String money(Money m) => MoneyFormat.format(
    m,
    languageCode: lang,
    digits: digits,
    hidden: hidden,
    dropZeroFraction: true,
  );

  /// Minor units of a goal in its own currency.
  String moneyOf(GoalView g, int minor) => money(Money(g.currency!, minor));

  String grams(int mg) =>
      l.commonUnitGrams(hidden ? kAmountMask : digits.render(gramsText(mg)));

  /// Amount in the goal's own unit: money or grams.
  String amountOf(GoalView g, int minor) =>
      g.isGold ? grams(minor) : moneyOf(g, minor);

  String percent(int p) => '${digits.render('$p')}${lang == 'ar' ? '٪' : '%'}';

  String monthYear(CivilDate d) =>
      ZDateFormat.monthYear(DateTime.utc(d.year, d.month, d.day), lang, digits);

  /// Target date of a goal: the year shows when it is not the current one.
  String goalDate(CivilDate d, CivilDate today) => d.year == today.year
      ? dayMonth(d)
      : ZDateFormat.date(DateTime.utc(d.year, d.month, d.day), lang, digits);

  String dayMonth(CivilDate d) =>
      ZDateFormat.dayMonth(DateTime.utc(d.year, d.month, d.day), lang, digits);

  String count(int n) => digits.render('$n');
}

/// T-428: a plain number for an edit field: [canonical] (`100000.00`, ASCII)
/// grouped, trailing zeros dropped, in the user's digits and separators.
/// [normalizeDigits] and the form parser accept it back.
String editNumberText(String canonical, DigitsMode digits, String lang) {
  final parts = canonical.split('.');
  final ar = lang == 'ar';
  final whole = parts[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ar ? '\u066C' : ',',
  );
  final frac = parts.length > 1
      ? parts[1].replaceFirst(RegExp(r'0+$'), '')
      : '';
  final text = frac.isEmpty ? whole : '$whole${ar ? '\u066B' : '.'}$frac';
  return digits.render(text);
}

/// Text that may carry masked amounts: a screen reader says "amount hidden",
/// never the `****` glyphs (D-67).
class AmountText extends StatelessWidget {
  const AmountText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
  });

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;

  @override
  Widget build(BuildContext context) => Semantics(
    label: a11yAmounts(AppLocalizations.of(context), text),
    excludeSemantics: true,
    child: Text(text, style: style, textAlign: textAlign, maxLines: maxLines),
  );
}

/// Wraps [child] so its semantics label never holds the mask glyphs.
Widget maskedSemantics(AppLocalizations l, String label, Widget child) =>
    Semantics(
      label: a11yAmounts(l, label),
      excludeSemantics: true,
      child: child,
    );
