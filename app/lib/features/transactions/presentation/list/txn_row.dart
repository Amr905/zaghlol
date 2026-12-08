// T-079: one transaction row and the day header of S-11. Spending is shown
// in ink, never red; the sign is part of the text (05-theme-2026 section 3).

import '../merchant_display.dart';
import '../../../../core/ui/bank_name_text.dart';
import '../../../../core/l10n/card_number.dart';
import '../../../categorization/presentation/ai_category_chip.dart';
import '../../../categorization/presentation/category_visuals.dart';

import 'package:flutter/material.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../../core/l10n/date_format.dart';
import '../../../../core/l10n/digits_mode.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/l10n/money_format.dart';
import '../../../../core/theme/z_tokens.dart';
import '../../../../core/ui/z_components.dart';
import '../../domain/transaction.dart';
import '../instapay_title.dart';
import 'txn_list_providers.dart';
import '../../../../core/ui/amount_semantics.dart';

/// Locale-aware formatting shared by the rows and headers.
final class TxnFmt {
  const TxnFmt(this.lang, this.digits, {required this.hidden});
  final String lang;
  final DigitsMode digits;

  /// D-67: amounts show as `****`.
  final bool hidden;

  String money(Money m) =>
      MoneyFormat.format(m, languageCode: lang, digits: digits, hidden: hidden);
  String count(int n) => digits.render('$n');
}

/// The amount with the sign the direction implies (the stored amount is the
/// magnitude).
Money signedAmount(TransactionRecord t) {
  final a = t.amount.abs();
  return switch (t.direction) {
    TxnDirection.expense || TxnDirection.fee || TxnDirection.transferOut => -a,
    _ => a,
  };
}

/// T-309 (D-97): the signed amount as shown, with "≈" while it is a
/// daily-rate estimate (never an estimate without it).
String amountTextOf(AppLocalizations l, TxnFmt fmt, TransactionRecord t) {
  final s = fmt.money(signedAmount(t));
  return t.amountEstimated ? l.transactionsFxApproxAmount(s) : s;
}

/// T-309: the amount for screen readers: «تقريباً» first for an estimate.
String amountA11yOf(AppLocalizations l, TxnFmt fmt, TransactionRecord t) {
  final s = fmt.money(signedAmount(t));
  return t.amountEstimated ? '${l.commonCurrencyApproxA11y} $s' : s;
}

/// T-309: a rate as text in the user's digits (`50.00`, `٥٠٫٠٠`).
/// [short]: at most 2 decimals (the list row); else the stored precision.
String rateTextOf(TxnFmt fmt, int rateE9, {bool short = false}) {
  if (fmt.hidden) return '****';
  final t = rateE9Text(rateE9, maxDecimals: short ? 2 : 9);
  return fmt.digits == DigitsMode.western
      ? t
      : fmt.digits.render(t).replaceAll('.', '\u066B');
}

/// T-309: the line under a converted amount: `USD 31.00 × 50.00`, or
/// "Original: USD 31.00" when no rate is stored. Null for no foreign original.
String? fxSublineOf(
  AppLocalizations l,
  TxnFmt fmt,
  TransactionRecord t, {
  bool short = false,
}) {
  final o = t.originalAmount;
  if (o == null || o.currency == t.amount.currency) return null;
  final r = t.fxRateE9;
  if (r == null) return l.transactionsDetailOriginal(fmt.money(o));
  return l.transactionsFxRateLine(
    fmt.money(o),
    rateTextOf(fmt, r, short: short),
  );
}

/// Whether the row counts toward the day total.
bool countsInTotal(TransactionRecord t) =>
    !t.isInternal && t.status == TxnStatus.posted;

ZMoneyKind moneyKindOf(TransactionRecord t) {
  if (t.isInternal) return ZMoneyKind.neutral;
  return switch (t.direction) {
    TxnDirection.expense || TxnDirection.fee => ZMoneyKind.expense,
    TxnDirection.income || TxnDirection.refund => ZMoneyKind.income,
    _ => ZMoneyKind.neutral,
  };
}

Color _parseColor(String hex, Color fallback) {
  final v = int.tryParse(hex.replaceFirst('#', ''), radix: 16);
  return v == null ? fallback : Color(0xFF000000 | v);
}

String sourceLabel(AppLocalizations l, TxnSource s) => switch (s) {
  TxnSource.sms => l.commonSourceSms,
  TxnSource.notification => l.commonSourceNotification,
  TxnSource.shortcut => l.commonSourceShortcut,
  TxnSource.applePay => l.commonSourceApplePay,
  TxnSource.ocr => l.commonSourceScan,
  TxnSource.pdf => l.commonSourceStatement,
  TxnSource.csv => l.commonSourceCsv,
  TxnSource.voice => l.commonSourceVoice,
  TxnSource.manual => l.commonSourceManual,
  TxnSource.share => l.commonSourceShared,
};

/// The row's second line, plus the AI chip under it when [aiGuess].
Widget? _withChip(bool aiGuess, String subtitle, Widget? base) {
  if (!aiGuess) return base;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      base ??
          Builder(
            builder: (ctx) => Text(
              subtitle,
              style: ZType.bodySmall.copyWith(color: ZColors.of(ctx).textMuted),
            ),
          ),
      const Padding(
        padding: EdgeInsetsDirectional.only(top: ZSpacing.xs),
        child: AiCategoryChip(),
      ),
    ],
  );
}

String categoryName(TxnCategory c, String lang) =>
    lang == 'ar' ? c.nameAr : c.nameEn;

String accountName(TxnAccount a, TxnFmt f) =>
    formatAccountWithCard(a.label, a.last4);

class TxnRow extends StatelessWidget {
  const TxnRow({
    super.key,
    required this.txn,
    required this.lookups,
    required this.fmt,
    required this.selecting,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
    this.divider = false,
  });

  /// Thin inset line above the row (inside a day card).
  final bool divider;
  final TransactionRecord txn;
  final TxnLookups lookups;
  final TxnFmt fmt;
  final bool selecting;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final cat = lookups.category(txn.categoryId);
    final acc = lookups.account(txn.accountId);
    final cardName = acc == null ? '' : accountName(acc, fmt);
    final merchant =
        merchantDisplayName(txn.merchantRaw, txn.merchantNorm) ??
        txn.note ??
        '';
    final ip = instapayLines(l, txn);
    final title = txn.isInternal
        ? l.transactionsRowInternalTitle
        : (ip?.title ?? merchant);
    // US-P04: the counterparty leads the second line of an InstaPay row.
    String withName(String rest) =>
        ip?.nameLine == null ? rest : '${ip!.nameLine} · $rest';
    final time = ZDateFormat.time(txn.occurredAt, fmt.lang, fmt.digits);
    final subtitle = txn.status == TxnStatus.declined
        ? l.transactionsRowDeclined
        : withName(
            l.transactionsRowSubtitle(
              cardName,
              sourceLabel(l, txn.source),
              time,
            ),
          );
    final amountText = amountTextOf(l, fmt, txn);
    final fxLine = fxSublineOf(l, fmt, txn, short: true);
    final catName = cat == null ? '' : categoryName(cat, fmt.lang);
    final aiGuess = isAiUnconfirmed(txn);
    final Widget leading = selecting
        ? Icon(
            selected ? Icons.check_circle : Icons.radio_button_unchecked,
            color: selected ? c.primary : c.textMuted,
            size: 40,
          )
        : ZCategoryTile(
            size: 44,
            color: _parseColor(cat?.color ?? '', c.primary),
            child: cat == null
                ? Text('•', style: ZType.title)
                : categoryGlyph(
                    id: cat.id,
                    iconKey: cat.icon,
                    style: ZType.title,
                  ),
          );
    return Semantics(
      container: true,
      selected: selected,
      onLongPress: onLongPress,
      label: a11yAmounts(
        l,
        l.transactionsRowLabelA11y(
              [amountA11yOf(l, fmt, txn), ?fxLine].join(' · '),
              cardName,
              catName,
              title,
              time,
            ) +
            (aiGuess ? '. ${l.categorizationAiChipLabelA11y}' : ''),
      ),
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onLongPress: onLongPress,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (divider)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 72),
                child: Divider(height: 1, thickness: 1, color: c.outline),
              ),
            ZListRow(
              title: title,
              subtitle: subtitle,
              subtitleWidget: _withChip(
                aiGuess,
                subtitle,
                acc == null || txn.status == TxnStatus.declined
                    ? null
                    : BankNameText(
                        name: acc.label,
                        institutionCode: acc.institutionCode,
                        last4: acc.last4,
                        maxLines: 2,
                        compose: (n) => withName(
                          l.transactionsRowSubtitle(
                            n,
                            sourceLabel(l, txn.source),
                            time,
                          ),
                        ),
                        style: ZType.bodySmall.copyWith(color: c.textMuted),
                      ),
              ),
              leading: leading,
              trailing: fxLine == null
                  ? ZMoneyText(
                      text: amountText,
                      kind: moneyKindOf(txn),
                      size: ZMoneySize.body,
                    )
                  : ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 168),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          ZMoneyText(
                            text: amountText,
                            kind: moneyKindOf(txn),
                            size: ZMoneySize.body,
                          ),
                          Text(
                            fxLine,
                            maxLines: 2,
                            textAlign: TextAlign.end,
                            style: ZType.caption.copyWith(color: c.textMuted),
                          ),
                        ],
                      ),
                    ),
              onTap: onTap,
            ),
          ],
        ),
      ),
    );
  }
}

/// Day header: the label and, per currency, the day's net (D-28: totals are
/// never mixed across currencies).
class TxnDayHeader extends StatelessWidget {
  const TxnDayHeader({
    super.key,
    required this.label,
    required this.totals,
    required this.fmt,
    this.approx = false,
  });

  final String label;
  final List<Money> totals;
  final TxnFmt fmt;

  /// T-309: a counted row of the day is an estimate: every total shows ≈.
  final bool approx;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        ZSpacing.lg,
        ZSpacing.lg,
        ZSpacing.lg,
        ZSpacing.xs,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                label,
                style: ZType.label.copyWith(color: c.textMuted),
              ),
            ),
          ),
          Wrap(
            spacing: ZSpacing.sm,
            children: [
              for (final m in totals)
                ZMoneyText(
                  text: approx
                      ? l.transactionsFxApproxAmount(fmt.money(m))
                      : fmt.money(m),
                  kind: m.isNegative ? ZMoneyKind.expense : ZMoneyKind.income,
                  size: ZMoneySize.caption,
                  semanticsLabel: [
                    l.transactionsListDayTotalA11y(fmt.money(m)),
                    if (approx) l.transactionsListDayApproxA11y,
                  ].join(' · '),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
