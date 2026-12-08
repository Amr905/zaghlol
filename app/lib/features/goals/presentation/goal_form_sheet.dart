// T-387: S-49 add / edit goal sheet. Calm: no jokes. Save stays disabled until
// the form is valid; repository refusals show a typed, calm message.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/daos/goals_dao.dart' show GoalWriteException;
import '../../../core/l10n/digits_mode.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/locale_providers.dart';
import '../../../core/l10n/money_format.dart';
import '../../../core/theme/z_tokens.dart';
import '../../../core/ui/z_components.dart';
import '../../budget/application/budget_providers.dart';
import '../../gold/application/gating.dart';
import '../../transactions/data/transactions_providers.dart' show clockProvider;
import '../data/goals_providers.dart';
import 'goal_fmt.dart';
import 'goal_view.dart';

/// Currencies offered for a new money goal; the goal's currency is fixed once
/// it has entries.
const List<String> kGoalCurrencies = ['EGP', 'USD', 'EUR', 'SAR', 'AED'];

enum _Kind { amount, gold }

/// Opens S-49. [goal] null creates; otherwise edits. Returns the goal id
/// when saved, `'archived'` / `'deleted'` for those actions, else null.
Future<String?> showGoalFormSheet(
  BuildContext context, {
  GoalView? goal,
  String? prefillName,
  String? prefillIcon,
}) {
  final l = AppLocalizations.of(context);
  return showZSheet<String>(
    context: context,
    title: goal == null ? l.moneyGoalsNew : l.moneyGoalFormEditTitle,
    fullHeight: true,
    builder: (_) => GoalForm(
      goal: goal,
      prefillName: prefillName,
      prefillIcon: prefillIcon,
    ),
  );
}

class GoalForm extends ConsumerStatefulWidget {
  const GoalForm({super.key, this.goal, this.prefillName, this.prefillIcon});

  final GoalView? goal;
  final String? prefillName;
  final String? prefillIcon;

  @override
  ConsumerState<GoalForm> createState() => _GoalFormState();
}

class _GoalFormState extends ConsumerState<GoalForm> {
  late final TextEditingController _name;
  late final TextEditingController _target;
  late final TextEditingController _planned;
  late String _icon;
  late _Kind _kind;
  late String _currency;
  late int _karat;
  late bool _reserve;
  CivilDate? _date;
  bool _touched = false;
  bool _busy = false;
  String? _error;
  bool _hasEntries = false;

  GoalView? get _edit => widget.goal;
  bool get _gold => _kind == _Kind.gold;

  @override
  void initState() {
    super.initState();
    final g = _edit;
    _name = TextEditingController(
      text: g?.row.name ?? widget.prefillName ?? '',
    );
    _icon = g?.row.icon ?? widget.prefillIcon ?? kGoalIconNames.first;
    _kind = g != null && g.isGold ? _Kind.gold : _Kind.amount;
    _currency = g?.row.currency ?? 'EGP';
    _karat = g?.row.karat ?? 21;
    _reserve = g == null ? true : g.row.reserve == 1;
    _date = g?.targetDate;
    _target = TextEditingController();
    _planned = TextEditingController();
    _hasEntries = g != null && g.saved > 0;
  }

  String _lang = 'en';
  DigitsMode _digits = DigitsMode.western;
  bool _prefilled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _lang = Localizations.localeOf(context).languageCode;
    _digits = ref.read(digitsModeProvider(_lang));
    if (_prefilled) return;
    _prefilled = true;
    final g = _edit;
    _target.text = _initialAmount(g, g?.target);
    _planned.text = g == null || g.row.plannedMinor == 0
        ? ''
        : _initialAmount(g, g.row.plannedMinor);
  }

  /// T-428: the user's digits, grouped, no needless `.00`, no currency (the
  /// currency menu next to the field shows it).
  String _initialAmount(GoalView? g, int? minor) {
    if (g == null || minor == null) return '';
    final canonical = g.isGold
        ? gramsText(minor)
        // ignore: no_unmasked_amount - edit field prefill, the user is editing the number
        : Money(g.currency!, minor).toCanonicalString();
    return editNumberText(canonical, _digits, _lang);
  }

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    _planned.dispose();
    super.dispose();
  }

  Currency get _cur => Currency.of(_currency);

  int? _parse(String text) {
    var t = normalizeDigits(text).trim();
    if (RegExp(r'^\d{1,3}(,\d{3})+(\.\d+)?$').hasMatch(t)) {
      t = t.replaceAll(',', '');
    }
    if (_gold) return parseGramsToMg(t);
    return MoneyFormat.parseInput(t, _cur)?.minor;
  }

  // --- validation -------------------------------------------------------

  String? _nameError(AppLocalizations l) {
    final n = _name.text.trim();
    if (n.isEmpty || n.characters.length > 30) {
      return l.moneyGoalFormNameInvalid;
    }
    return _error == GoalWriteException.nameTaken
        ? l.moneyGoalFormNameTaken
        : null;
  }

  String? _targetError(AppLocalizations l) {
    final v = _parse(_target.text);
    return v == null || v <= 0 ? l.moneyGoalFormTargetInvalid : null;
  }

  String? _dateError(AppLocalizations l) {
    final d = _date;
    if (d == null || _edit != null && d == _edit!.targetDate) return null;
    return d <= _today ? l.moneyGoalFormDateInvalid : null;
  }

  String? _plannedError(AppLocalizations l) {
    final t = _planned.text.trim();
    if (t.isEmpty) return null;
    final v = _parse(t);
    return v == null && !_zeroText(t) ? l.moneyGoalFormAmountInvalid : null;
  }

  bool _zeroText(String t) =>
      RegExp(r'^0+([.,]0*)?$').hasMatch(normalizeDigits(t));

  CivilDate get _today {
    final ms = ref.read(clockProvider)().toUtc().millisecondsSinceEpoch;
    return CivilDate.fromLocalMs(
      ms,
      ref.read(localZoneProvider).offsetAtInstant(ms),
    );
  }

  bool _valid(AppLocalizations l) =>
      _nameError(l) == null &&
      _targetError(l) == null &&
      _dateError(l) == null &&
      _plannedError(l) == null;

  bool get _dirty {
    final g = _edit;
    if (g == null) {
      return _name.text.isNotEmpty ||
          _target.text.isNotEmpty ||
          _planned.text.isNotEmpty ||
          _date != null;
    }
    return _name.text.trim() != g.row.name ||
        _icon != g.row.icon ||
        _date != g.targetDate ||
        _reserve != (g.row.reserve == 1) ||
        _target.text != _initialAmount(g, g.target) ||
        _planned.text !=
            (g.row.plannedMinor == 0
                ? ''
                : _initialAmount(g, g.row.plannedMinor));
  }

  // --- actions ----------------------------------------------------------

  void _selectKind(_Kind k) {
    if (_edit != null || k == _kind) return;
    if (k == _Kind.gold) {
      if (!ref.read(entitlementStateProvider).isGold) {
        ref.read(paywallTriggerProvider)(GoldCapability.investmentAssets);
        return;
      }
    }
    setState(() {
      _kind = k;
      _target.clear();
      _planned.clear();
    });
  }

  Future<void> _pickMonth() async {
    final today = _today;
    final first = DateTime.utc(today.year, today.month, today.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _date == null
          ? first.add(const Duration(days: 180))
          : DateTime.utc(_date!.year, _date!.month, _date!.day),
      firstDate: first.add(const Duration(days: 1)),
      lastDate: DateTime.utc(today.year + 30, 12, 31),
    );
    if (picked == null || !mounted) return;
    setState(() => _date = lastDayOfMonth(picked.year, picked.month));
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    setState(() => _touched = true);
    if (!_valid(l) || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final repo = await ref.read(goalsRepositoryProvider.future);
      final name = _name.text.trim();
      final target = _parse(_target.text)!;
      final planned = _planned.text.trim().isEmpty
          ? 0
          : (_parse(_planned.text) ?? 0);
      final dateIso = _date?.toIso();
      String id;
      final g = _edit;
      if (g == null) {
        if (_gold) {
          id = await repo.createGoldGoal(
            name: name,
            icon: _icon,
            karat: _karat,
            targetMilligrams: target,
            plannedMilligrams: planned,
            targetDate: dateIso,
          );
        } else {
          id = await repo.createMoneyGoal(
            name: name,
            icon: _icon,
            target: Money(_cur, target),
            planned: Money(_cur, planned),
            targetDate: dateIso,
            reserve: _reserve,
          );
        }
      } else {
        id = g.id;
        await repo.editDetails(
          id,
          name: name,
          icon: _icon,
          targetDate: Value(dateIso),
          reserve: g.isGold ? null : _reserve,
        );
        if (g.isGold) {
          // m-2: a changed "each payday" grams plan must be saved too.
          await repo.setGoldAmounts(
            id,
            targetMilligrams: target,
            plannedMilligrams: planned,
          );
        } else {
          await repo.setMoneyAmounts(
            id,
            target: Money(g.currency!, target),
            planned: Money(g.currency!, planned),
          );
        }
      }
      if (mounted) Navigator.of(context).pop(id);
    } on GoalWriteException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.code;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'failed';
      });
    }
  }

  Future<void> _archive() async {
    try {
      final repo = await ref.read(goalsRepositoryProvider.future);
      await repo.archive(_edit!.id);
      if (mounted) Navigator.of(context).pop('archived');
    } on Object {
      if (mounted) setState(() => _error = 'failed');
    }
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.moneyGoalFormDeleteTitle),
        content: Text(l.moneyGoalFormDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l.commonActionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l.moneyGoalFormDelete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      final repo = await ref.read(goalsRepositoryProvider.future);
      await repo.delete(_edit!.id);
      if (mounted) Navigator.of(context).pop('deleted');
    } on Object {
      if (mounted) setState(() => _error = 'failed');
    }
  }

  Future<bool> _confirmDiscard() async {
    final l = AppLocalizations.of(context);
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.moneyGoalFormDiscardTitle),
        content: Text(l.moneyGoalFormDiscardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l.moneyGoalFormDiscardKeep),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l.moneyGoalFormDiscardLeave),
          ),
        ],
      ),
    );
    return leave ?? false;
  }

  // --- build ------------------------------------------------------------

  /// The amount per payday that reaches the target on time (suggestion chip).
  int? _suggestion() {
    final d = _date;
    final target = _parse(_target.text);
    final schedule = ref.watch(paydayScheduleProvider).asData?.value;
    if (d == null || target == null || target <= 0 || schedule == null) {
      return null;
    }
    if (d <= _today) return null;
    final saved = _edit?.saved ?? 0;
    final months = monthsLeft(schedule: schedule, today: _today, target: d);
    if (target <= saved) return null;
    return (target - saved + months - 1) ~/ months;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final f = GoalFmt.of(context, ref);
    final c = ZColors.of(context);
    final nameErr = (_touched || _name.text.isNotEmpty) ? _nameError(l) : null;
    final targetErr = (_touched || _target.text.isNotEmpty)
        ? _targetError(l)
        : null;
    final suggestion = _suggestion();
    final locked = _edit != null && _hasEntries;
    return PopScope(
      canPop: !_dirty || _busy,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        if (await _confirmDiscard()) nav.pop();
      },
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          ZSpacing.xl,
          0,
          ZSpacing.xl,
          ZSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _IconPicker(
              selected: _icon,
              onChanged: (v) => setState(() => _icon = v),
            ),
            const SizedBox(height: ZSpacing.lg),
            TextField(
              key: const Key('goal-form-name'),
              controller: _name,
              maxLength: 30,
              textInputAction: TextInputAction.next,
              onChanged: (_) => setState(() => _error = null),
              decoration: InputDecoration(
                labelText: l.moneyGoalFormName,
                errorText: nameErr,
              ),
            ),
            const SizedBox(height: ZSpacing.md),
            if (_edit == null)
              ZSegmentedControl<_Kind>(
                segments: [
                  ZSegment(
                    value: _Kind.amount,
                    label: l.moneyGoalFormTypeAmount,
                  ),
                  ZSegment(value: _Kind.gold, label: l.moneyGoalFormTypeGold),
                ],
                selected: _kind,
                onChanged: _selectKind,
              ),
            if (_edit == null) const SizedBox(height: ZSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('goal-form-target'),
                    controller: _target,
                    enabled: _edit == null || !_edit!.isGold,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: l.moneyGoalFormTarget,
                      errorText: targetErr,
                      suffixText: _gold ? l.commonUnitGrams('').trim() : null,
                    ),
                  ),
                ),
                if (!_gold) ...[
                  const SizedBox(width: ZSpacing.md),
                  _CurrencyMenu(
                    value: _currency,
                    label: l.moneyGoalFormCurrency,
                    enabled: _edit == null,
                    lang: f.lang,
                    onChanged: (v) => setState(() => _currency = v),
                  ),
                ],
              ],
            ),
            if (locked && !_gold)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: ZSpacing.xs),
                child: Text(
                  l.moneyGoalFormCurrencyLocked(
                    MoneyFormat.currencyLabel(_cur, languageCode: f.lang),
                  ),
                  style: ZType.caption.copyWith(color: c.textMuted),
                ),
              ),
            if (_gold && _edit == null) ...[
              const SizedBox(height: ZSpacing.md),
              Wrap(
                spacing: ZSpacing.sm,
                children: [
                  for (final k in const [24, 21, 18])
                    ChoiceChip(
                      label: Text(l.moneyGoalFormKarat(f.digits.render('$k'))),
                      selected: _karat == k,
                      onSelected: (_) => setState(() => _karat = k),
                    ),
                ],
              ),
            ],
            const SizedBox(height: ZSpacing.md),
            _DateRow(
              label: l.moneyGoalFormBy,
              value: _date == null
                  ? l.moneyGoalFormDatePick
                  : f.monthYear(_date!),
              error: _dateError(l),
              onPick: _pickMonth,
              clearLabel: l.moneyGoalFormDateClear,
              onClear: _date == null
                  ? null
                  : () => setState(() => _date = null),
            ),
            const SizedBox(height: ZSpacing.md),
            TextField(
              key: const Key('goal-form-planned'),
              controller: _planned,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (_) => setState(() {}),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩.,٫٬]')),
              ],
              decoration: InputDecoration(
                labelText: l.moneyGoalFormPerPayday,
                errorText: _plannedError(l),
              ),
            ),
            if (suggestion != null) ...[
              const SizedBox(height: ZSpacing.sm),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: ZChip(
                  label: l.moneyGoalFormSuggest(
                    _gold
                        ? f.l.commonUnitGrams(digits(f, suggestion))
                        : f.money(Money(_cur, suggestion)),
                  ),
                  onTap: () => setState(() {
                    _planned.text = _gold
                        ? editNumberText(gramsText(suggestion), _digits, _lang)
                        : editNumberText(
                            // ignore: no_unmasked_amount - edit field prefill, the user is editing the number
                            Money(_cur, suggestion).toCanonicalString(),
                            _digits,
                            _lang,
                          );
                  }),
                ),
              ),
            ],
            if (!_gold)
              SwitchListTile(
                key: const Key('goal-form-reserve'),
                contentPadding: EdgeInsetsDirectional.zero,
                title: Text(l.moneyGoalDetailReserve),
                value: _reserve,
                onChanged: (v) => setState(() => _reserve = v),
              ),
            if (_error != null && _error != GoalWriteException.nameTaken)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: ZSpacing.sm),
                child: ZBanner(
                  message: l.moneyGoalDetailFailed,
                  tone: ZBannerTone.warning,
                ),
              ),
            const SizedBox(height: ZSpacing.lg),
            ZButton(
              label: l.commonActionSave,
              loading: _busy,
              onPressed: _valid(l) && !_busy ? _save : null,
            ),
            if (_edit != null) ...[
              const SizedBox(height: ZSpacing.sm),
              ZButton(
                label: l.moneyGoalFormArchive,
                variant: ZButtonVariant.secondary,
                onPressed: _archive,
              ),
              ZButton(
                label: l.moneyGoalFormDelete,
                variant: ZButtonVariant.destructive,
                onPressed: _delete,
              ),
            ],
          ],
        ),
      ),
    );
  }

  String digits(GoalFmt f, int mg) => f.digits.render(gramsText(mg));
}

class _IconPicker extends StatelessWidget {
  const _IconPicker({required this.selected, required this.onChanged});

  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    return Semantics(
      container: true,
      label: l.moneyGoalFormIconA11y,
      child: Wrap(
        spacing: ZSpacing.sm,
        runSpacing: ZSpacing.sm,
        children: [
          for (final n in kGoalIconNames)
            Semantics(
              button: true,
              selected: n == selected,
              label: l.moneyGoalFormIconA11y,
              excludeSemantics: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(ZRadius.md),
                onTap: () => onChanged(n),
                child: Container(
                  width: ZSpacing.minTarget,
                  height: ZSpacing.minTarget,
                  decoration: BoxDecoration(
                    color: n == selected ? c.primaryContainer : c.surfaceAlt,
                    borderRadius: BorderRadius.circular(ZRadius.md),
                    border: n == selected
                        ? Border.all(color: c.primary, width: 2)
                        : null,
                  ),
                  child: Icon(
                    goalIconData(n),
                    color: n == selected ? c.onPrimaryContainer : c.textMuted,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CurrencyMenu extends StatelessWidget {
  const _CurrencyMenu({
    required this.value,
    required this.label,
    required this.enabled,
    required this.lang,
    required this.onChanged,
  });

  final String value;
  final String label;
  final bool enabled;
  final String lang;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 112,
      child: DropdownButtonFormField<String>(
        key: const Key('goal-form-currency'),
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: [
          for (final code in kGoalCurrencies)
            DropdownMenuItem(
              value: code,
              child: Text(
                MoneyFormat.currencyLabel(
                  Currency.of(code),
                  languageCode: lang,
                ),
              ),
            ),
        ],
        onChanged: enabled ? (v) => onChanged(v ?? value) : null,
      ),
    );
  }
}

class _DateRow extends StatelessWidget {
  const _DateRow({
    required this.label,
    required this.value,
    required this.onPick,
    required this.clearLabel,
    this.onClear,
    this.error,
  });

  final String label;
  final String value;
  final String? error;
  final VoidCallback onPick;
  final String clearLabel;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final c = ZColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: ZType.label.copyWith(color: c.textMuted)),
        Row(
          children: [
            Expanded(
              child: Semantics(
                button: true,
                label: '$label, $value',
                excludeSemantics: true,
                child: InkWell(
                  key: const Key('goal-form-date'),
                  onTap: onPick,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: ZSpacing.minTarget,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        value,
                        style: ZType.body.copyWith(color: c.primary),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (onClear != null)
              TextButton(onPressed: onClear, child: Text(clearLabel)),
          ],
        ),
        if (error != null)
          Text(error!, style: ZType.caption.copyWith(color: c.warningText)),
      ],
    );
  }
}
