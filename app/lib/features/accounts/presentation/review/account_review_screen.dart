// T-311 (D-99): the one-by-one review of the accounts and cards found by the
// SMS import (mockup 3b, option B). One step per account: bank, masked
// number and activity, type, currency, a suggested link for a debit card, a
// name. Nothing is linked, converted or deleted without the user's tap; "Not
// mine" only hides the account (reversible). Design note:
// docs/04-tasks/tasks/T-311.md. No amounts are shown and nothing is logged.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../../core/l10n/card_number.dart';
import '../../../../core/l10n/date_format.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/l10n/locale_providers.dart';
import '../../../../core/theme/z_tokens.dart';
import '../../../../core/ui/institution_avatar.dart';
import '../../../../core/ui/z_banner.dart';
import '../../../../core/ui/z_button.dart';
import '../../../../core/ui/z_card.dart';
import '../../../../core/ui/z_chip.dart';
import '../../../../core/ui/z_haptics.dart' show ZHaptic;
import '../../../../core/ui/z_sheet.dart';
import '../../../mascot/presentation/zaghlol_avatar.dart';
import '../../data/account_review_providers.dart';
import '../../domain/card_link.dart' show LinkTarget;
import '../../domain/account.dart';
import '../../domain/account_review.dart';
import '../account_type.dart';

const String _egpCode = 'EGP';
const String _usdCode = 'USD';
final Currency _egp = Currency.of(_egpCode);
final Currency _usd = Currency.of(_usdCode);

/// The ICU `select` branch for "more than one foreign currency".
const String _selectOther = 'other';

/// Opens the review full screen. Resolves when the user finishes or leaves.
Future<void> openAccountReview(BuildContext context) =>
    Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => const AccountReviewScreen(),
      ),
    );

class AccountReviewScreen extends ConsumerStatefulWidget {
  const AccountReviewScreen({super.key});

  @override
  ConsumerState<AccountReviewScreen> createState() => _ReviewState();
}

class _ReviewState extends ConsumerState<AccountReviewScreen> {
  // The list is a snapshot taken when the screen opens, so the progress
  // ("2 of 4") stays put while saved accounts leave the live pending list.
  AsyncValue<List<Account>> _snap = const AsyncLoading();
  var _index = 0;

  @override
  void initState() {
    super.initState();
    ref.listenManual(pendingAccountReviewProvider, (_, next) {
      if (_snap is AsyncData || next is AsyncLoading) return;
      setState(() => _snap = next);
    }, fireImmediately: true);
  }

  void _retry() {
    setState(() => _snap = const AsyncLoading());
    ref.invalidate(pendingAccountReviewProvider);
  }

  // Always closes the flow: a plain pop, so nothing can veto it.
  void _later() {
    final nav = Navigator.of(context);
    if (nav.canPop()) nav.pop();
  }

  void _advance() => setState(() => _index++);

  Future<void> _undoIgnore(Account a) async {
    try {
      final actions = await ref.read(accountReviewActionsProvider.future);
      await actions.restore(a);
    } on Object {
      // The account stays hidden; it can be unhidden from hidden accounts.
    }
  }

  void _ignored(Account a) {
    final l = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l.accountReviewNotMineDone),
        action: SnackBarAction(
          label: l.commonActionUndo,
          onPressed: () => unawaited(_undoIgnore(a)),
        ),
      ),
    );
    _advance();
  }

  @override
  Widget build(BuildContext context) {
    final c = ZColors.of(context);
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Builder(
          builder: (context) {
            final l = AppLocalizations.of(context);
            final snap = _snap;
            if (snap.hasError) {
              return Padding(
                padding: const EdgeInsetsDirectional.all(ZSpacing.screen),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ZBanner(
                      key: const ValueKey('review-error'),
                      message: l.commonErrorLoadFailed,
                      tone: ZBannerTone.warning,
                      actionLabel: l.commonActionTryAgain,
                      onAction: _retry,
                    ),
                    const SizedBox(height: ZSpacing.md),
                    TextButton(
                      key: const ValueKey('review-error-close'),
                      onPressed: _later,
                      child: Text(l.commonActionClose),
                    ),
                  ],
                ),
              );
            }
            final items = snap.value;
            if (items == null) {
              return const Center(
                child: CircularProgressIndicator(
                  key: ValueKey('review-loading'),
                ),
              );
            }
            if (items.isEmpty || _index >= items.length) {
              return _Done(onClose: _later);
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Header(
                  index: _index,
                  total: items.length,
                  onLater: _later,
                  // Skipping the last one ends the flow; nothing is saved
                  // or marked reviewed either way.
                  onSkip: _index == items.length - 1 ? _later : _advance,
                ),
                Expanded(
                  child: _Step(
                    key: ValueKey('review-step-${items[_index].id}'),
                    account: items[_index],
                    first: _index == 0,
                    last: _index == items.length - 1,
                    onSaved: _advance,
                    onIgnored: () => _ignored(items[_index]),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({
    required this.index,
    required this.total,
    required this.onLater,
    required this.onSkip,
  });

  final int index;
  final int total;
  final VoidCallback onLater;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final digits = ref.watch(digitsModeProvider(lang));
    final progress = l.accountReviewProgress(
      digits.render('${index + 1}'),
      digits.render('$total'),
    );
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        ZSpacing.screen,
        ZSpacing.sm,
        ZSpacing.sm,
        ZSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  label: '${l.accountReviewTitle}, $progress',
                  excludeSemantics: true,
                  child: Text(
                    progress,
                    key: const ValueKey('review-progress'),
                    style: ZType.label.copyWith(color: c.textMuted),
                  ),
                ),
              ),
              TextButton(
                key: const ValueKey('review-skip'),
                style: TextButton.styleFrom(
                  minimumSize: const Size(
                    ZSpacing.minTarget,
                    ZSpacing.minTarget,
                  ),
                ),
                onPressed: onSkip,
                child: Text(l.commonActionSkip),
              ),
              TextButton(
                key: const ValueKey('review-later'),
                style: TextButton.styleFrom(
                  minimumSize: const Size(
                    ZSpacing.minTarget,
                    ZSpacing.minTarget,
                  ),
                ),
                onPressed: onLater,
                child: Text(l.commonActionLater),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: ZSpacing.sm),
            child: ZProgressBar(value: (index + 1) / total),
          ),
        ],
      ),
    );
  }
}

class _Done extends StatelessWidget {
  const _Done({required this.onClose});
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    return Padding(
      key: const ValueKey('review-done'),
      padding: const EdgeInsetsDirectional.all(ZSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(
            child: ExcludeSemantics(
              child: ZaghlolAvatar(moment: ZaghlolMoment.proud, size: 140),
            ),
          ),
          const SizedBox(height: ZSpacing.lg),
          Semantics(
            header: true,
            child: Text(
              l.accountReviewDoneTitle,
              textAlign: TextAlign.center,
              style: ZType.display.copyWith(color: c.text),
            ),
          ),
          const SizedBox(height: ZSpacing.sm),
          Text(
            l.accountReviewDoneBody,
            textAlign: TextAlign.center,
            style: ZType.body.copyWith(color: c.textMuted),
          ),
          const SizedBox(height: ZSpacing.xl),
          ZButton(
            key: const ValueKey('review-done-close'),
            label: l.commonActionDone,
            expand: true,
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}

/// The three types a found account is offered as; the parser's guess is
/// added when it is something else (wallet, BNPL...).
List<AccountKind> _typeChoices(AccountKind guess) => [
  AccountKind.debit,
  AccountKind.credit,
  AccountKind.account,
  if (!const {
    AccountKind.debit,
    AccountKind.credit,
    AccountKind.account,
  }.contains(guess))
    guess,
];

class _Step extends ConsumerStatefulWidget {
  const _Step({
    super.key,
    required this.account,
    required this.first,
    required this.last,
    required this.onSaved,
    required this.onIgnored,
  });

  final Account account;
  final bool first;
  final bool last;
  final VoidCallback onSaved;
  final VoidCallback onIgnored;

  @override
  ConsumerState<_Step> createState() => _StepState();
}

class _StepState extends ConsumerState<_Step> {
  late final TextEditingController _name;
  late AccountKind _kind;
  late Currency _currency;
  late final List<AccountKind> _kinds;
  ReviewFacts? _facts;
  var _canChangeCurrency = true;
  List<LinkTarget> _targets = const [];
  String? _linkTo;
  var _saving = false;
  var _nameError = false;
  String? _error;

  Account get _acc => widget.account;

  @override
  void initState() {
    super.initState();
    _kind = _acc.kind;
    _kinds = _typeChoices(_acc.kind);
    _currency = _acc.defaultCurrency;
    final names = ref.read(institutionNamesProvider)(
      _acc.institutionCode ?? '',
    );
    _name = TextEditingController(text: defaultAccountName(_acc, names));
    unawaited(_loadFacts());
    unawaited(_loadTargets());
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _loadFacts() async {
    try {
      final a = await ref.read(accountReviewActionsProvider.future);
      final facts = await a.factsOf(_acc);
      final can = await a.canChangeCurrency(_acc);
      if (!mounted) return;
      setState(() {
        _facts = facts;
        _canChangeCurrency = can;
      });
    } on Object {
      if (mounted) setState(() => _facts = const ReviewFacts());
    }
  }

  Future<void> _loadTargets() async {
    if (!_kind.canBeLinked) {
      setState(() {
        _targets = const [];
        _linkTo = null;
      });
      return;
    }
    try {
      final a = await ref.read(accountReviewActionsProvider.future);
      final t = await a.linkCandidates(_acc, _kind, _currency);
      if (!mounted) return;
      setState(() => _targets = t);
    } on Object {
      if (mounted) setState(() => _targets = const []);
    }
  }

  void _pickKind(AccountKind k) {
    setState(() {
      _kind = k;
      _linkTo = null;
      _error = null;
    });
    unawaited(_loadTargets());
  }

  Future<void> _pickOtherCurrency() async {
    final l = AppLocalizations.of(context);
    final code = await showZSheet<String>(
      context: context,
      title: l.accountReviewCurrencyPickTitle,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final code in Currency.featuredCodes)
            ListTile(
              key: ValueKey('review-currency-$code'),
              minVerticalPadding: ZSpacing.md,
              title: Text(code),
              selected: code == _currency.code,
              onTap: () => Navigator.of(ctx).pop(code),
            ),
        ],
      ),
    );
    if (code == null || !mounted) return;
    setState(() => _currency = Currency.of(code));
  }

  Future<bool> _confirmCurrency() async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.accountReviewCurrencyConfirmTitle),
        content: Text(
          l.accountReviewCurrencyConfirmBody(
            _acc.defaultCurrency.code,
            _currency.code,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l.commonActionCancel),
          ),
          TextButton(
            key: const ValueKey('review-currency-confirm'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l.accountReviewCurrencyConfirmYes),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _next() async {
    if (_saving) return;
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = true);
      return;
    }
    final changed = _currency != _acc.defaultCurrency;
    if (changed && (_facts?.txnCount ?? 0) > 0 && !await _confirmCurrency()) {
      return;
    }
    if (!mounted) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final l = AppLocalizations.of(context);
    try {
      final a = await ref.read(accountReviewActionsProvider.future);
      await a.save(
        _acc,
        ReviewDecision(
          label: name,
          kind: _kind,
          currency: _currency,
          linkToId: _kind.canBeLinked ? _linkTo : null,
        ),
      );
      if (!mounted) return;
      widget.onSaved();
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = _messageFor(l, e);
      });
    }
  }

  /// A specific message per failure; the generic one only for the unknown.
  String _messageFor(AppLocalizations l, Object e) => switch (e) {
    AccountsException(:final code) when code == AccountsException.linked =>
      l.accountReviewLinkedBlocked,
    AccountsException(:final code) when code == AccountsException.invalid =>
      _currency != _acc.defaultCurrency
          ? l.accountReviewCurrencyBlocked
          : l.accountReviewNameError,
    AccountsException(:final code)
        when code == AccountsException.currencyMismatch =>
      l.accountReviewCurrencyMismatch,
    AccountsException(:final code)
        when code == AccountsException.notFound ||
            code == AccountsException.merged =>
      l.accountReviewGone,
    _ => l.accountReviewSaveFailed,
  };

  Future<void> _notMine() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final l = AppLocalizations.of(context);
    try {
      final a = await ref.read(accountReviewActionsProvider.future);
      await a.ignore(_acc);
      if (!mounted) return;
      widget.onIgnored();
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = _messageFor(l, e);
      });
    }
  }

  String _currencyWord(AppLocalizations l, String code) => switch (code) {
    _egpCode => l.accountReviewCurrencyEgp,
    _usdCode => l.accountReviewCurrencyUsd,
    _ => code,
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final digits = ref.watch(digitsModeProvider(lang));
    final facts = _facts;
    final isEgp = _currency == _egp;
    final other = !isEgp && _currency != _usd;
    final showForeign =
        facts != null &&
        facts.hasForeign &&
        isEgp &&
        (_kind == AccountKind.debit || _kind == AccountKind.credit);
    final suggested = suggestedLink(_targets, _currency);
    final activity = facts == null
        ? ''
        : l.accountReviewActivity(
            facts.txnCount,
            digits.render('${facts.txnCount}'),
            facts.lastAt == null
                ? ''
                : ZDateFormat.date(facts.lastAt!.toLocal(), lang, digits),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsetsDirectional.all(ZSpacing.screen),
            children: [
              if (widget.first) ...[
                Text(
                  l.accountReviewIntro,
                  style: ZType.body.copyWith(color: c.textMuted),
                ),
                const SizedBox(height: ZSpacing.md),
              ],
              ZCard(
                color: c.zaghlolBg,
                child: Row(
                  children: [
                    ZInstitutionAvatar(
                      institutionCode: _acc.institutionCode,
                      label: _acc.label,
                    ),
                    const SizedBox(width: ZSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            formatAccountWithCard(_acc.label, _acc.last4),
                            key: const ValueKey('review-bank'),
                            style: ZType.label.copyWith(
                              color: c.text,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            activity,
                            key: const ValueKey('review-activity'),
                            style: ZType.caption.copyWith(color: c.textMuted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: ZSpacing.sm),
                    const ExcludeSemantics(
                      child: IgnorePointer(
                        child: ZaghlolAvatar(
                          moment: ZaghlolMoment.detective,
                          size: 56,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: ZSpacing.lg),
              // Chips sit on a surface card (theme §4: chips on surface), so
              // the selected mint reads against the unselected one.
              ZCard(
                key: const ValueKey('review-choices'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Label(l.accountReviewTypeLabel),
                    _Segments(
                      key: const ValueKey('review-type-row'),
                      children: [
                        for (final k in _kinds)
                          ZChip(
                            key: ValueKey('review-type-${k.code}'),
                            style: ZChipStyle.segment,
                            label: accountKindLabel(l, k),
                            selected: k == _kind,
                            onTap: () => _pickKind(k),
                          ),
                      ],
                    ),
                    const SizedBox(height: ZSpacing.lg),
                    _Label(l.accountReviewCurrencyLabel),
                    _Segments(
                      key: const ValueKey('review-currency-row'),
                      children: [
                        ZChip(
                          style: ZChipStyle.segment,
                          key: const ValueKey('review-currency-egp'),
                          label: l.accountReviewCurrencyEgp,
                          selected: isEgp,
                          onTap: _canChangeCurrency
                              ? () => setState(() => _currency = _egp)
                              : null,
                        ),
                        ZChip(
                          style: ZChipStyle.segment,
                          key: const ValueKey('review-currency-usd'),
                          label: l.accountReviewCurrencyUsd,
                          selected: _currency == _usd,
                          onTap: _canChangeCurrency
                              ? () => setState(() => _currency = _usd)
                              : null,
                        ),
                        ZChip(
                          style: ZChipStyle.segment,
                          key: const ValueKey('review-currency-other'),
                          label: other
                              ? _currencyWord(l, _currency.code)
                              : l.accountReviewCurrencyOther,
                          selected: other,
                          onTap: _canChangeCurrency
                              ? () => unawaited(_pickOtherCurrency())
                              : null,
                        ),
                      ],
                    ),
                    if (!_canChangeCurrency) ...[
                      const SizedBox(height: ZSpacing.xs),
                      Text(
                        l.accountReviewCurrencyLocked,
                        style: ZType.caption.copyWith(color: c.textMuted),
                      ),
                    ],
                    if (showForeign) ...[
                      const SizedBox(height: ZSpacing.md),
                      ZBanner(
                        key: const ValueKey('review-foreign-note'),
                        message: l.accountReviewForeignNote(
                          facts.foreignCodes.length == 1
                              ? facts.foreignCodes.first
                              : _selectOther,
                        ),
                      ),
                    ],
                    if (_kind.canBeLinked && _targets.isNotEmpty) ...[
                      const SizedBox(height: ZSpacing.lg),
                      _Label(l.accountReviewLinkTitle),
                      Wrap(
                        spacing: ZSpacing.sm,
                        runSpacing: ZSpacing.sm,
                        children: [
                          _Choice(
                            key: const ValueKey('review-link-none'),
                            label: l.accountReviewLinkNone,
                            selected: _linkTo == null,
                            onTap: () => setState(() => _linkTo = null),
                          ),
                          for (final t in _targets)
                            _Choice(
                              key: ValueKey('review-link-${t.account.id}'),
                              label: t == suggested
                                  ? '${formatAccountWithCard(t.account.label, t.account.last4)} · ${l.accountReviewLinkSuggested}'
                                  : formatAccountWithCard(
                                      t.account.label,
                                      t.account.last4,
                                    ),
                              selected: _linkTo == t.account.id,
                              onTap: () =>
                                  setState(() => _linkTo = t.account.id),
                            ),
                        ],
                      ),
                      const SizedBox(height: ZSpacing.xs),
                      Text(
                        l.accountReviewLinkHint,
                        style: ZType.caption.copyWith(color: c.textMuted),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: ZSpacing.lg),
              TextField(
                key: const ValueKey('review-name'),
                controller: _name,
                textInputAction: TextInputAction.done,
                onChanged: (_) {
                  if (_nameError) setState(() => _nameError = false);
                },
                decoration: InputDecoration(
                  labelText: l.accountReviewNameLabel,
                  errorText: _nameError ? l.accountReviewNameError : null,
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: ZSpacing.md),
                ZBanner(
                  key: const ValueKey('review-save-error'),
                  message: _error!,
                  tone: ZBannerTone.error,
                ),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            ZSpacing.screen,
            ZSpacing.sm,
            ZSpacing.screen,
            ZSpacing.screen,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ZButton(
                key: const ValueKey('review-next'),
                label: widget.last
                    ? l.accountReviewFinish
                    : l.accountReviewNext,
                expand: true,
                loading: _saving,
                haptic: ZHaptic.medium,
                onPressed: _next,
              ),
              const SizedBox(height: ZSpacing.sm),
              ZButton(
                key: const ValueKey('review-not-mine'),
                label: l.accountReviewNotMine,
                variant: ZButtonVariant.secondary,
                expand: true,
                onPressed: _saving ? null : _notMine,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(bottom: ZSpacing.sm),
    child: Text(
      text,
      style: ZType.label.copyWith(color: ZColors.of(context).textMuted),
    ),
  );
}

/// T-378: a row of equal-width segmented choices (mockup ReviewOne), 8 apart.
class _Segments extends StatelessWidget {
  const _Segments({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(width: ZSpacing.sm),
          Expanded(child: children[i]),
        ],
      ],
    ),
  );
}

/// A single-choice chip with a 48dp target and a selected state a screen
/// reader announces.
class _Choice extends StatelessWidget {
  const _Choice({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    enabled: onTap != null,
    label: label,
    excludeSemantics: true,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: ZSpacing.minTarget),
      child: Center(
        widthFactor: 1,
        child: ZChip(label: label, selected: selected, onTap: onTap),
      ),
    ),
  );
}
