// T-080: S-12 Transaction detail. See everything about one transaction and
// fix it (FR-TXN-02..05, FR-CAT-05, FR-XFR-02/04/06/09, FR-PAR-06).
//
// Reads only providers; every write goes through the repository / the shared
// bulk actions (so deletes run the pair and offset-link hooks). Spending is
// shown in ink, never red. The raw message ("How Zaghlol read this") is
// sensitive: shown on screen only, never logged.

import '../merchant_display.dart';

import 'dart:async';

import '../../../salary/presentation/salary_merged_banner.dart';
import '../../../categorization/presentation/ai_category_chip.dart';
import '../../../categorization/presentation/ai_feedback_controls.dart';
import '../../../categorization/presentation/category_visuals.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../../core/l10n/date_format.dart';
import '../../../../core/l10n/locale_providers.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/z_tokens.dart';
import '../../../../core/ui/z_components.dart';
import '../../data/transaction_detail_reader.dart';
import '../../data/transactions_providers.dart';
import '../../../accounts/presentation/account_type.dart';
import '../../domain/transaction.dart';
import '../instapay_title.dart';
import '../edit/transaction_edit_screen.dart';
import '../edit/txn_form.dart' show amountInputFormatters, parseAmount;
import '../../../../core/l10n/digits_mode.dart' show normalizeDigits;
import '../list/txn_list_providers.dart';
import '../list/txn_row.dart';
import 'exchange_detail_body.dart';
import 'txn_detail_providers.dart';
import '../../../../core/ui/z_haptics.dart';
import '../../../../core/settings/settings_providers.dart';
import '../../../../core/ui/z_hide_amounts_button.dart';
import '../../../goals/presentation/txn_goal_section.dart';
import '../../../fees/data/fees_providers.dart';
import '../../../fees/presentation/fee_actions.dart';
import '../../../fees/presentation/txn_fee_section.dart';

/// Longest note, in characters (S-12 validation).
const int detailNoteMaxChars = 200;

enum _Menu { delete, markFee }

class TransactionDetailScreen extends ConsumerStatefulWidget {
  const TransactionDetailScreen({
    super.key,
    required this.transactionId,
    this.onSplit,
    this.onLinkTransfer,
    this.onMoneyBackFor,
  });

  final String transactionId;

  /// Entry points to S-15 / S-16 (their screens are other tasks); a row is
  /// shown only when its callback is given.
  final ValueChanged<String>? onSplit;
  final ValueChanged<String>? onLinkTransfer;
  final ValueChanged<String>? onMoneyBackFor;

  @override
  ConsumerState<TransactionDetailScreen> createState() => _DetailState();
}

class _DetailState extends ConsumerState<TransactionDetailScreen> {
  bool _leaving = false;

  TxnFmt _fmt(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    return TxnFmt(
      lang,
      ref.watch(digitsModeProvider(lang)),
      hidden: ref.watch(hideAmountsProvider),
    );
  }

  void _toast(String text, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          action: action,
          duration: const Duration(seconds: 5),
        ),
      );
  }

  void _gone() {
    if (_leaving) return;
    _leaving = true;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(context).maybePop();
      messenger.showSnackBar(SnackBar(content: Text(l.transactionsDetailGone)));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final detail = ref.watch(txnDetailProvider(widget.transactionId));
    final lookups = ref.watch(txnLookupsProvider);
    final fmt = _fmt(context);
    final d = detail.value;
    final markable =
        d != null && ref.watch(feeMarkableProvider(d.record.id)).value == true;
    final c = ZColors.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        scrolledUnderElevation: 0,
        toolbarHeight: 64,
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsetsDirectional.only(start: ZSpacing.md),
          child: Center(
            child: BackButton(
              onPressed: () => Navigator.of(context).maybePop(),
              style: IconButton.styleFrom(
                fixedSize: const Size(40, 40),
                minimumSize: const Size(40, 40),
                padding: EdgeInsetsDirectional.zero,
                tapTargetSize: MaterialTapTargetSize.padded,
                backgroundColor: c.surface,
                foregroundColor: c.text,
                elevation: 3,
                shadowColor: c.shadow,
              ),
            ),
          ),
        ),
        actions: [
          const ZHideAmountsButton(),
          if (d != null) ...[
            // T-281: an exchange is edited as one unit by deleting and
            // recording it again; editing one leg could break the pair.
            if (d.exchange == null)
              IconButton(
                tooltip: l.commonActionEdit,
                icon: const Icon(Icons.edit_outlined),
                style: IconButton.styleFrom(
                  fixedSize: const Size(40, 40),
                  minimumSize: const Size(40, 40),
                  padding: EdgeInsetsDirectional.zero,
                  tapTargetSize: MaterialTapTargetSize.padded,
                  backgroundColor: c.surface,
                  foregroundColor: c.text,
                  elevation: 3,
                  shadowColor: c.shadow,
                ),
                onPressed: () =>
                    showTransactionEditor(context, existing: d.record),
              ),
            if (d.exchange == null) const SizedBox(width: ZSpacing.sm),
            PopupMenuButton<_Menu>(
              tooltip: l.commonActionMoreA11y,
              onSelected: (m) {
                if (m == _Menu.markFee) {
                  unawaited(markAsFeeFlow(context, ref, d.record.id));
                  return;
                }
                unawaited(ZHaptics.ui(ZUiHaptic.warning));
                _delete(d.record, exchange: d.exchange != null);
              },
              itemBuilder: (_) => [
                // T-391 (FR-FEE-04): an expense with no fee yet.
                if (d.exchange == null &&
                    markable &&
                    ref.read(txnFeeInfoProvider(d.record.id)).value == null)
                  PopupMenuItem<_Menu>(
                    value: _Menu.markFee,
                    child: Text(l.transactionsDetailFeeMark),
                  ),
                PopupMenuItem<_Menu>(
                  value: _Menu.delete,
                  child: Text(l.commonActionDelete),
                ),
              ],
              child: SizedBox(
                width: ZSpacing.minTarget,
                height: ZSpacing.minTarget,
                child: Center(
                  child: _CircleDisc(child: const Icon(Icons.more_horiz)),
                ),
              ),
            ),
            const SizedBox(width: ZSpacing.md),
          ],
        ],
      ),
      body: detail.when(
        loading: () => const _Skeleton(),
        error: (_, _) => Padding(
          padding: const EdgeInsetsDirectional.all(ZSpacing.lg),
          child: ZBanner(
            message: l.commonErrorLoadFailed,
            tone: ZBannerTone.error,
            actionLabel: l.commonActionTryAgain,
            onAction: () =>
                ref.invalidate(txnDetailProvider(widget.transactionId)),
          ),
        ),
        data: (data) {
          if (data == null) {
            _gone();
            return const _Skeleton();
          }
          final lk = lookups.value;
          if (lk == null) return const _Skeleton();
          final x = data.exchange;
          if (x != null) {
            return ExchangeDetailBody(
              exchange: x,
              lookups: lk,
              fmt: fmt,
              referenceNo: data.referenceNo,
              onUnlink: () => _unlink(data.record),
              footer: _HowRead(detail: data, fmt: fmt),
            );
          }
          return _Body(
            detail: data,
            lookups: lk,
            fmt: fmt,
            onCategory: () => _changeCategory(data.record, lk, fmt),
            onNote: () => _editNote(data.record),
            onUnlink: () => _unlink(data.record),
            onFxBilled: (currency) => _fxBilled(data.record, currency),
            onFxRate: () => _fxRate(data.record),
            onSplit: widget.onSplit,
            onLinkTransfer: widget.onLinkTransfer,
            onMoneyBackFor: widget.onMoneyBackFor,
          );
        },
      ),
    );
  }

  // Category ---------------------------------------------------------------

  Future<void> _changeCategory(
    TransactionRecord t,
    TxnLookups lk,
    TxnFmt fmt,
  ) async {
    final l = AppLocalizations.of(context);
    final picked = await showZSheet<String>(
      context: context,
      title: l.transactionsEditCategory,
      fullHeight: true,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final c in lk.categories)
            ZListRow(
              title: categoryName(c, fmt.lang),
              leading: categoryGlyph(
                id: c.id,
                iconKey: c.icon,
                style: ZType.title,
              ),
              trailing: c.id == t.categoryId
                  ? Icon(Icons.check, color: ZColors.of(ctx).primary)
                  : null,
              onTap: () => Navigator.of(ctx).pop(c.id),
            ),
        ],
      ),
    );
    if (picked == null || picked == t.categoryId || !mounted) return;
    final merchant = (merchantDisplayName(t.merchantRaw, t.merchantNorm) ?? '')
        .trim();
    var always = false;
    if (merchant.isNotEmpty) {
      // FR-CAT-05: ask whether to remember it. Dismissing cancels the change.
      final answer = await _askRule(
        categoryName(lk.category(picked)!, fmt.lang),
        merchant,
      );
      if (answer == null || !mounted) return;
      always = answer;
    }
    // The Undo action outlives this screen: it must not use `ref` (explorer
    // finding: tapping Undo after leaving threw "ref ... unmounted").
    final container = ProviderScope.containerOf(context);
    await _run(() async {
      final actions = await ref.read(txnBulkActionsProvider.future);
      final r = await actions.setCategory(
        {t.id},
        picked,
        alwaysUseForMerchants: always,
      );
      ref.invalidate(txnDetailProvider(t.id));
      ref.invalidate(txnListProvider);
      if (!mounted) return;
      _toast(
        r.rulesCreated > 0
            ? l.categorizationRuleSaved
            : l.transactionsDetailCategoryChanged,
        action: SnackBarAction(
          label: l.commonActionUndo,
          onPressed: () async {
            unawaited(ZHaptics.ui(ZUiHaptic.tap));
            await _run(() async {
              await actions.undo(r.batchId);
              container.invalidate(txnDetailProvider(t.id));
              container.invalidate(txnListProvider);
            });
          },
        ),
      );
    });
  }

  /// True = always, false = just this once, null = dismissed.
  Future<bool?> _askRule(String category, String merchant) {
    final l = AppLocalizations.of(context);
    return showZSheet<bool>(
      context: context,
      title: l.categorizationRuleTitle(category, merchant),
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ZButton(
            label: l.categorizationRuleAlways,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
          const SizedBox(height: ZSpacing.sm),
          ZButton(
            label: l.categorizationRuleOnce,
            variant: ZButtonVariant.secondary,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
        ],
      ),
    );
  }

  // Note -------------------------------------------------------------------

  Future<void> _editNote(TransactionRecord t) async {
    final l = AppLocalizations.of(context);
    final text = await showZSheet<String>(
      context: context,
      title: l.transactionsDetailFieldNote,
      builder: (ctx) => _NoteForm(initial: t.note ?? ''),
    );
    if (text == null || !mounted) return;
    await _run(() async {
      final repo = await ref.read(transactionRepositoryProvider.future);
      await repo.edit(
        t.id,
        TransactionEdit(note: Maybe(text.trim().isEmpty ? null : text.trim())),
      );
      ref.invalidate(txnDetailProvider(t.id));
      ref.invalidate(txnListProvider);
    });
  }

  // FX correction (T-309, D-97) -------------------------------------------

  /// «عندي المبلغ بالجنيه»: the billed amount in [currency] (the account's).
  Future<void> _fxBilled(TransactionRecord t, Currency currency) async {
    final l = AppLocalizations.of(context);
    final money = await showZSheet<Money>(
      context: context,
      title: l.transactionsFxBilledTitle,
      builder: (ctx) => _FxInputForm(
        suffix: currency.code,
        parse: (text) => parseAmount(text, currency).money,
        error: l.commonValidationAmountRequired,
      ),
    );
    if (money == null || !mounted) return;
    await _saveFx(t, FxBilledAmount(money));
  }

  /// «غيّر السعر»: 1 original = the typed rate of the row's currency.
  Future<void> _fxRate(TransactionRecord t) async {
    final l = AppLocalizations.of(context);
    final o = t.originalAmount;
    if (o == null) return;
    final rate = await showZSheet<int>(
      context: context,
      title: l.transactionsFxRateTitle(o.currency.code, t.amount.currency.code),
      builder: (ctx) => _FxInputForm(
        suffix: t.amount.currency.code,
        parse: (text) => parseRateE9(normalizeDigits(text)),
        error: l.transactionsFxRateInvalid,
      ),
    );
    if (rate == null || !mounted) return;
    await _saveFx(t, FxUserRate(rate));
  }

  Future<void> _saveFx(TransactionRecord t, FxCorrection fx) async {
    final l = AppLocalizations.of(context);
    await _run(() async {
      final repo = await ref.read(transactionRepositoryProvider.future);
      await repo.edit(t.id, TransactionEdit(fx: fx));
      ref.invalidate(txnDetailProvider(t.id));
      ref.invalidate(txnListProvider);
      if (mounted) _toast(l.transactionsFxSaved);
    });
  }

  // Unlink / delete --------------------------------------------------------

  Future<void> _unlink(TransactionRecord t) async {
    await _run(() async {
      final pairing = await ref.read(transferPairingUseCaseProvider.future);
      await pairing.unlink(t.id);
      ref.invalidate(txnDetailProvider(t.id));
      ref.invalidate(txnListProvider);
    });
  }

  /// [exchange]: [t] is a leg of an exchange; both legs and the pair are
  /// deleted together and Undo restores all of it (T-281).
  Future<void> _delete(TransactionRecord t, {bool exchange = false}) async {
    final l = AppLocalizations.of(context);
    final auto = t.source != TxnSource.manual;
    final platform = defaultTargetPlatform == TargetPlatform.iOS
        ? 'ios'
        : 'android';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          exchange
              ? l.transactionsExchangeDeleteTitle
              : l.transactionsDetailDeleteTitle,
        ),
        content: Text(
          [
            if (exchange) l.transactionsExchangeDeleteBody,
            auto
                ? l.transactionsDetailDeleteBodyAuto(platform)
                : l.transactionsDetailDeleteBodyManual,
          ].join('\n'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l.commonActionCancel),
          ),
          TextButton(
            onPressed: () {
              unawaited(ZHaptics.ui(ZUiHaptic.warning));
              Navigator.of(ctx).pop(true);
            },
            child: Text(l.commonActionDelete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    // The Undo action outlives this screen: it must not use `ref`.
    final container = ProviderScope.containerOf(context);
    try {
      final actions = await ref.read(txnBulkActionsProvider.future);
      // The shared delete path: also dissolves pairs and offset links.
      final r = await actions.delete({t.id});
      ref.invalidate(txnListProvider);
      _leaving = true;
      navigator.maybePop();
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              exchange
                  ? l.transactionsExchangeDeleted
                  : l.transactionsDetailDeleted,
            ),
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: l.commonActionUndo,
              onPressed: () async {
                unawaited(ZHaptics.ui(ZUiHaptic.tap));
                try {
                  await actions.undo(r.batchId);
                } on SafeException {
                  messenger.showSnackBar(
                    SnackBar(content: Text(l.commonErrorSaveFailed)),
                  );
                }
                container.invalidate(txnListProvider);
              },
            ),
          ),
        );
    } on SafeException {
      _toast(l.commonErrorSaveFailed);
    }
  }

  Future<void> _run(Future<void> Function() body) async {
    try {
      await body();
    } on SafeException {
      if (mounted) _toast(AppLocalizations.of(context).commonErrorSaveFailed);
    }
  }
}

/// T-309: one input (an amount or a rate) with its unit and a Save button.
/// Pops the parsed value; an invalid entry shows [error] and stays open.
class _FxInputForm<T extends Object> extends StatefulWidget {
  const _FxInputForm({
    required this.suffix,
    required this.parse,
    required this.error,
  });

  final String suffix;
  final T? Function(String text) parse;
  final String error;

  @override
  State<_FxInputForm<T>> createState() => _FxInputFormState<T>();
}

class _FxInputFormState<T extends Object> extends State<_FxInputForm<T>> {
  final TextEditingController _c = TextEditingController();
  bool _invalid = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _save() {
    final v = widget.parse(_c.text);
    if (v == null) {
      setState(() => _invalid = true);
      return;
    }
    Navigator.of(context).pop(v);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _c,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: amountInputFormatters,
          decoration: InputDecoration(
            suffixText: widget.suffix,
            errorText: _invalid ? widget.error : null,
          ),
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: ZSpacing.lg),
        ZButton(label: l.commonActionSave, onPressed: _save),
      ],
    );
  }
}

class _NoteForm extends StatefulWidget {
  const _NoteForm({required this.initial});
  final String initial;

  @override
  State<_NoteForm> createState() => _NoteFormState();
}

class _NoteFormState extends State<_NoteForm> {
  late final TextEditingController _c = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final tooLong = _c.text.characters.length > detailNoteMaxChars;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _c,
          autofocus: true,
          maxLines: 3,
          minLines: 1,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: l.transactionsDetailNoteHint,
            errorText: tooLong
                ? l.commonValidationNoteLength(
                    detailNoteMaxChars,
                    detailNoteMaxChars.toString(),
                  )
                : null,
          ),
        ),
        const SizedBox(height: ZSpacing.md),
        ZButton(
          label: l.commonActionSave,
          haptic: ZHaptic.medium,
          onPressed: tooLong ? null : () => Navigator.of(context).pop(_c.text),
        ),
      ],
    );
  }
}

/// White 40 dp disc behind a top-bar action (04-transaction-detail mockup).
class _CircleDisc extends StatelessWidget {
  const _CircleDisc({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = ZColors.of(context);
    return Container(
      width: 40,
      height: 40,
      alignment: AlignmentDirectional.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: c.surface,
        border: c.flatBorder,
        boxShadow: [
          BoxShadow(
            color: c.shadow,
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: IconTheme(
        data: IconThemeData(color: c.text, size: 20),
        child: child,
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    final c = ZColors.of(context);
    Widget bar(double w, double h) => Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: c.surfaceAlt,
        borderRadius: BorderRadius.circular(ZRadius.md),
      ),
    );
    return Padding(
      padding: const EdgeInsetsDirectional.all(ZSpacing.xl),
      child: Column(
        children: [
          bar(56, 56),
          const SizedBox(height: ZSpacing.lg),
          bar(180, 32),
          const SizedBox(height: ZSpacing.md),
          bar(120, 20),
          const SizedBox(height: ZSpacing.xl),
          bar(double.infinity, 160),
        ],
      ),
    );
  }
}

Color _parseColor(String hex, Color fallback) {
  final v = int.tryParse(hex.replaceFirst('#', ''), radix: 16);
  return v == null ? fallback : Color(0xFF000000 | v);
}

class _Body extends StatelessWidget {
  const _Body({
    required this.detail,
    required this.lookups,
    required this.fmt,
    required this.onCategory,
    required this.onNote,
    required this.onUnlink,
    required this.onFxBilled,
    required this.onFxRate,
    this.onSplit,
    this.onLinkTransfer,
    this.onMoneyBackFor,
  });

  /// T-309: the two FX corrections.
  final ValueChanged<Currency> onFxBilled;
  final VoidCallback onFxRate;

  final TxnDetail detail;
  final TxnLookups lookups;
  final TxnFmt fmt;
  final VoidCallback onCategory;
  final VoidCallback onNote;
  final VoidCallback onUnlink;
  final ValueChanged<String>? onSplit;
  final ValueChanged<String>? onLinkTransfer;
  final ValueChanged<String>? onMoneyBackFor;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final t = detail.record;
    final cat = lookups.category(t.categoryId);
    final acc = lookups.account(t.accountId);
    final ip = instapayLines(l, t);
    final merchant =
        ip?.title ?? merchantDisplayName(t.merchantRaw, t.merchantNorm) ?? '';
    final isExpense =
        t.direction == TxnDirection.expense || t.direction == TxnDirection.fee;
    final isIncoming =
        t.direction == TxnDirection.income ||
        t.direction == TxnDirection.transferIn;
    final amountText = amountTextOf(l, fmt, t);
    final fxLine = fxSublineOf(l, fmt, t);
    final when = ZDateFormat.date(t.occurredAt, fmt.lang, fmt.digits);
    // T-309 (D-97): a purchase whose amount is in another currency than its
    // card or account (converted, or kept because no rate was known).
    final fxDirection =
        t.direction == TxnDirection.expense ||
        t.direction == TxnDirection.refund;
    final accCurrency = acc == null ? null : Currency.tryOf(acc.currencyCode);
    final original = t.originalAmount;
    final converted =
        fxDirection &&
        original != null &&
        original.currency != t.amount.currency;
    final rateMissing =
        fxDirection &&
        original == null &&
        accCurrency != null &&
        accCurrency != t.amount.currency;
    final billedCurrency = converted ? t.amount.currency : accCurrency;
    final rate = t.fxRateE9;
    final rateDate = switch (t.fxRateSource) {
      FxRateSource.bank => t.occurredAt,
      FxRateSource.daily => t.createdAt,
      FxRateSource.user => t.updatedAt,
      null => t.occurredAt,
    };
    final time = ZDateFormat.time(t.occurredAt, fmt.lang, fmt.digits);
    final counterpart = detail.counterpart;
    final cpAcc = counterpart == null
        ? null
        : lookups.account(counterpart.accountId);

    var firstField = true;
    Widget field(
      String label,
      String value, {
      VoidCallback? onTap,
      Widget? valueWidget,
      bool action = false,
      bool chevron = false,
    }) {
      final divider = !firstField;
      firstField = false;
      return _FieldRow(
        label: label,
        value: value,
        valueWidget: valueWidget,
        onTap: onTap,
        action: action,
        chevron: chevron,
        divider: divider,
      );
    }

    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        ZSpacing.lg,
        0,
        ZSpacing.lg,
        ZSpacing.xl,
      ),
      children: [
        if (t.status == TxnStatus.declined)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: ZSpacing.md),
            child: ZBanner(
              message: l.transactionsDetailDeclinedBanner,
              tone: ZBannerTone.warning,
            ),
          ),
        if (t.isInternal)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: ZSpacing.md),
            child: ZBanner(
              message: counterpart == null || cpAcc == null
                  ? l.transactionsDetailInternalBanner
                  : '${l.transactionsDetailInternalBanner}\n'
                        '${l.transactionsDetailLinkedWith(fmt.money(counterpart.amount), accountName(cpAcc, fmt))}',
              actionLabel: counterpart == null ? null : l.commonActionUnlink,
              onAction: counterpart == null ? null : onUnlink,
            ),
          ),
        if (rateMissing && billedCurrency != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: ZSpacing.md),
            child: ZBanner(
              message: l.transactionsFxRateMissing,
              tone: ZBannerTone.warning,
              actionLabel: _billedLabel(l, billedCurrency),
              onAction: () => onFxBilled(billedCurrency),
            ),
          ),
        SalaryMergedBanner(txnId: t.id),
        Column(
          children: [
            ZCategoryTile(
              size: 64,
              color: _parseColor(cat?.color ?? '', c.primary),
              child: cat == null
                  ? Text(
                      '•',
                      style: ZType.display.copyWith(fontSize: 30, height: 1.2),
                    )
                  : categoryGlyph(
                      id: cat.id,
                      iconKey: cat.icon,
                      style: ZType.display.copyWith(fontSize: 30, height: 1.2),
                    ),
            ),
            const SizedBox(height: ZSpacing.lg),
            ZMoneyText(
              text: amountText,
              kind: moneyKindOf(t),
              size: ZMoneySize.display,
              semanticsLabel: amountA11yOf(l, fmt, t),
            ),
            if (fxLine != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: ZSpacing.xs),
                child: Text(
                  fxLine,
                  style: ZType.bodySmall.copyWith(color: c.textMuted),
                ),
              )
            else if (t.originalAmount != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: ZSpacing.xs),
                child: Text(
                  l.transactionsDetailOriginal(fmt.money(t.originalAmount!)),
                  style: ZType.bodySmall.copyWith(color: c.textMuted),
                ),
              ),
            if (merchant.isNotEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: ZSpacing.sm),
                child: Text(
                  merchant,
                  textAlign: TextAlign.center,
                  style: ZType.title.copyWith(color: c.text),
                ),
              ),
            if (ip?.nameLine != null)
              Text(
                ip!.nameLine!,
                textAlign: TextAlign.center,
                style: ZType.body.copyWith(color: c.textMuted),
              ),
            if (t.amountEstimated)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: ZSpacing.sm),
                child: ZPill(
                  label: l.transactionsFxEstimateChip,
                  tone: ZPillTone.warning,
                  icon: Icons.schedule,
                ),
              ),
            const SizedBox(height: ZSpacing.md),
            ZChip(
              label: cat == null
                  ? l.transactionsEditChoose
                  : categoryName(cat, fmt.lang),
              icon: Icons.arrow_drop_down,
              onTap: onCategory,
            ),
            if (isAiUnconfirmed(t))
              Padding(
                padding: const EdgeInsetsDirectional.only(top: ZSpacing.sm),
                child: AiSuggestionBar(
                  merchantNorm: t.merchantNorm!,
                  merchantLabel: merchant,
                  categoryId: t.categoryId,
                  lookups: lookups,
                  lang: fmt.lang,
                  transactionId: t.id,
                ),
              ),
          ],
        ),
        const SizedBox(height: ZSpacing.xl),
        ZCard(
          padding: EdgeInsetsDirectional.zero,
          child: Column(
            children: [
              field(
                l.transactionsDetailFieldCard,
                acc == null
                    ? kNoValueDash
                    : accountNameWithType(l, accountName(acc, fmt), acc.kind),
                chevron: acc != null,
              ),
              field(
                l.transactionsDetailFieldDate,
                l.commonDateDateTime(when, time),
              ),
              if (converted)
                field(l.transactionsDetailFieldOriginal, fmt.money(original)),
              if (converted && rate != null)
                field(
                  l.transactionsDetailFieldRate,
                  l.transactionsFxRateValue(
                    rateTextOf(fmt, rate),
                    switch (t.fxRateSource) {
                      FxRateSource.daily => l.transactionsFxSourceDaily,
                      FxRateSource.user => l.transactionsFxSourceUser,
                      _ => l.transactionsFxSourceBank,
                    },
                    ZDateFormat.date(rateDate, fmt.lang, fmt.digits),
                  ),
                ),
              if (detail.fee != null)
                field(
                  l.transactionsDetailFieldFee,
                  fmt.money(-detail.fee!.amount),
                ),
              if (detail.balanceAfter != null)
                field(
                  l.transactionsDetailFieldBalance,
                  fmt.money(detail.balanceAfter!),
                ),
              field(
                l.transactionsDetailFieldSource,
                sourceLabel(l, t.source),
                valueWidget: ZPill(
                  label: sourceLabel(l, t.source),
                  tone: ZPillTone.info,
                  icon: Icons.chat_bubble_outline,
                ),
              ),
              field(
                l.transactionsDetailFieldReference,
                detail.referenceNo == null
                    ? kNoValueDash
                    : fmt.digits.render(detail.referenceNo!),
              ),
              field(
                l.transactionsDetailFieldNote,
                (t.note == null || t.note!.isEmpty)
                    ? l.transactionsDetailNoteAdd
                    : t.note!,
                onTap: onNote,
                action: t.note == null || t.note!.isEmpty,
              ),
            ],
          ),
        ),
        if (converted && billedCurrency != null) ...[
          const SizedBox(height: ZSpacing.lg),
          ZCard(
            padding: EdgeInsetsDirectional.zero,
            child: Column(
              children: [
                _ActionRow(
                  title: _billedLabel(l, billedCurrency),
                  icon: Icons.edit_outlined,
                  tint: c.primary,
                  onTap: () => onFxBilled(billedCurrency),
                ),
                _ActionRow(
                  title: l.transactionsFxActionRate,
                  icon: Icons.currency_exchange,
                  tint: c.textMuted,
                  divider: true,
                  onTap: onFxRate,
                ),
              ],
            ),
          ),
        ],
        if ((isExpense && onSplit != null) ||
            (!t.isInternal && onLinkTransfer != null) ||
            (isIncoming && onMoneyBackFor != null)) ...[
          const SizedBox(height: ZSpacing.lg),
          ZCard(
            padding: EdgeInsetsDirectional.zero,
            child: Column(
              children: [
                if (isExpense && onSplit != null)
                  _ActionRow(
                    title: l.transactionsDetailSplit,
                    icon: Icons.group_outlined,
                    tint: c.primary,
                    onTap: () => onSplit!(t.id),
                  ),
                if (!t.isInternal && onLinkTransfer != null)
                  _ActionRow(
                    title: l.transactionsDetailLinkTransfer,
                    icon: Icons.swap_horiz,
                    tint: c.textMuted,
                    divider: isExpense && onSplit != null,
                    onTap: () => onLinkTransfer!(t.id),
                  ),
                if (isIncoming && onMoneyBackFor != null)
                  _ActionRow(
                    title: l.transactionsDetailMoneyBackFor,
                    icon: Icons.undo,
                    tint: c.primary,
                    divider: !t.isInternal && onLinkTransfer != null,
                    onTap: () => onMoneyBackFor!(t.id),
                  ),
              ],
            ),
          ),
        ],
        // T-391: the fee line (nothing for a transaction with no fee).
        TxnFeeSection(transactionId: t.id, amount: t.amount),
        // T-387: put towards a goal (FR-GOAL-02b).
        TxnGoalSection(
          transactionId: t.id,
          currency: t.amount.currency,
          direction: t.direction,
          categoryId: t.categoryId,
        ),
        const SizedBox(height: ZSpacing.lg),
        _HowRead(detail: detail, fmt: fmt),
      ],
    );
  }
}

/// T-309: «عندي المبلغ بالجنيه», or the account's currency code otherwise.
String _billedLabel(AppLocalizations l, Currency currency) =>
    currency.code == 'EGP'
    ? l.transactionsFxActionBilled
    : l.transactionsFxActionBilledOther(currency.code);

/// One label/value line of the facts card: label on the start side (muted),
/// value on the end side (ink), thin inset divider above all but the first.
class _FieldRow extends StatelessWidget {
  const _FieldRow({
    required this.label,
    required this.value,
    required this.divider,
    this.valueWidget,
    this.onTap,
    this.action = false,
    this.chevron = false,
  });

  final String label;
  final String value;
  final Widget? valueWidget;
  final VoidCallback? onTap;
  final bool action;
  final bool chevron;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final c = ZColors.of(context);
    final valueStyle = action
        ? ZType.titleSmall.copyWith(color: c.primary)
        : ZType.titleSmall.copyWith(color: c.text, fontWeight: FontWeight.w500);
    final row = Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: ZSpacing.lg,
        vertical: ZSpacing.md,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 32),
        child: Row(
          children: [
            Text(label, style: ZType.body.copyWith(color: c.textMuted)),
            const SizedBox(width: ZSpacing.md),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child:
                    valueWidget ??
                    Text(value, textAlign: TextAlign.end, style: valueStyle),
              ),
            ),
            if (chevron) ...[
              const SizedBox(width: ZSpacing.xs),
              Icon(Icons.chevron_right, size: 20, color: c.textMuted),
            ],
          ],
        ),
      ),
    );
    return Semantics(
      container: true,
      button: onTap != null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (divider)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: ZSpacing.lg),
              child: Divider(height: 1, thickness: 1, color: c.outline),
            ),
          InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: ZSpacing.minTarget),
              child: row,
            ),
          ),
        ],
      ),
    );
  }
}

/// Entry-point row with a tinted 44 dp tile (split, link transfer, ...).
class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.title,
    required this.icon,
    required this.tint,
    required this.onTap,
    this.divider = false,
  });

  final String title;
  final IconData icon;
  final Color tint;
  final VoidCallback onTap;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final c = ZColors.of(context);
    return Semantics(
      container: true,
      button: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (divider)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: ZSpacing.lg),
              child: Divider(height: 1, thickness: 1, color: c.outline),
            ),
          InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: ZSpacing.lg,
                  vertical: ZSpacing.sm,
                ),
                child: Row(
                  children: [
                    ExcludeSemantics(
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: tint.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(ZRadius.md),
                        ),
                        child: Icon(icon, color: c.surface, size: 24),
                      ),
                    ),
                    const SizedBox(width: ZSpacing.md),
                    Expanded(
                      child: Text(
                        title,
                        style: ZType.body.copyWith(color: c.text),
                      ),
                    ),
                    Icon(Icons.chevron_right, size: 20, color: c.textMuted),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "How Zaghlol read this": collapsible raw message and parsed facts.
class _HowRead extends StatelessWidget {
  const _HowRead({required this.detail, required this.fmt});
  final TxnDetail detail;
  final TxnFmt fmt;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final t = detail.record;
    final raw = detail.rawBody;
    final merchant = merchantDisplayName(t.merchantRaw, t.merchantNorm);
    final conf = detail.parseConfidence;
    final small = ZType.bodySmall.copyWith(color: c.textMuted);
    return ZCard(
      padding: EdgeInsetsDirectional.zero,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Icon(Icons.search, color: c.text),
          iconColor: c.textMuted,
          collapsedIconColor: c.textMuted,
          title: Text(
            l.transactionsDetailHowTitle,
            style: ZType.titleSmall.copyWith(color: c.text),
          ),
          childrenPadding: const EdgeInsetsDirectional.fromSTEB(
            ZSpacing.lg,
            0,
            ZSpacing.lg,
            ZSpacing.lg,
          ),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (raw == null)
              Text(l.transactionsDetailHowNone, style: small)
            else
              Semantics(
                label: l.transactionsDetailHowRawA11y,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsetsDirectional.all(ZSpacing.md),
                  decoration: BoxDecoration(
                    color: c.primaryContainer.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(ZRadius.lg),
                  ),
                  child: SelectableText(
                    raw,
                    style: ZType.bodySmall.copyWith(color: c.textMuted),
                  ),
                ),
              ),
            if (raw != null) ...[
              const SizedBox(height: ZSpacing.md),
              Text(
                l.transactionsDetailHowAmount(fmt.money(t.amount.abs())),
                style: small,
              ),
              if (merchant != null && merchant.isNotEmpty)
                Text(l.transactionsDetailHowMerchant(merchant), style: small),
              if (conf != null)
                Text(
                  l.transactionsDetailHowConfidence(
                    l.commonProgressPercent(
                      fmt.digits.percent('${(conf * 100).round()}'),
                    ),
                  ),
                  style: small,
                ),
              if (detail.templateId != null)
                Text(
                  l.transactionsDetailHowTemplate(detail.templateId!),
                  style: small,
                ),
            ],
          ],
        ),
      ),
    );
  }
}
