// T-387: the put-aside / take-out sheet of S-48 (C-17). Calm copy. Amount
// (the goal's own unit) and date (not in the future). The repository records
// amount and date only, so there is no note field.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/daos/goals_dao.dart' show GoalWriteException;
import '../../../core/l10n/digits_mode.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/money_format.dart';
import '../../../core/theme/z_tokens.dart';
import '../../../core/ui/z_components.dart';
import '../../budget/application/budget_providers.dart';
import '../../transactions/data/transactions_providers.dart' show clockProvider;
import '../data/goals_providers.dart';
import 'goal_fmt.dart';
import 'goal_view.dart';
import 'goals_ui_providers.dart';

enum GoalEntryAction { putAside, takeOut }

/// Returns true when an entry was written.
Future<bool?> showGoalEntrySheet(
  BuildContext context, {
  required GoalView goal,
  required GoalEntryAction action,
}) {
  final l = AppLocalizations.of(context);
  return showZSheet<bool>(
    context: context,
    title: action == GoalEntryAction.putAside
        ? l.moneyGoalDetailAdd
        : l.moneyGoalDetailTakeOut,
    builder: (_) => GoalEntryForm(goal: goal, action: action),
  );
}

class GoalEntryForm extends ConsumerStatefulWidget {
  const GoalEntryForm({super.key, required this.goal, required this.action});

  final GoalView goal;
  final GoalEntryAction action;

  @override
  ConsumerState<GoalEntryForm> createState() => _GoalEntryFormState();
}

class _GoalEntryFormState extends ConsumerState<GoalEntryForm> {
  final _amount = TextEditingController();
  CivilDate? _date;
  bool _busy = false;
  bool _touched = false;
  String? _error;

  GoalView get _g => widget.goal;
  bool get _take => widget.action == GoalEntryAction.takeOut;

  CivilDate get _today {
    final ms = ref.read(clockProvider)().toUtc().millisecondsSinceEpoch;
    return CivilDate.fromLocalMs(
      ms,
      ref.read(localZoneProvider).offsetAtInstant(ms),
    );
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  int? get _minor {
    final t = normalizeDigits(_amount.text).trim();
    if (_g.isGold) return parseGramsToMg(t);
    final m = MoneyFormat.parseInput(t, _g.currency!)?.minor;
    return m != null && m > 0 ? m : null;
  }

  String? _amountError(AppLocalizations l) {
    final v = _minor;
    if (v == null) return l.moneyGoalDetailAmountInvalid;
    if (_take && v > _g.saved) return l.moneyGoalDetailTooMuch;
    return null;
  }

  String? _dateError(AppLocalizations l) =>
      (_date ?? _today) > _today ? l.moneyGoalDetailDateFuture : null;

  bool _valid(AppLocalizations l) =>
      _amountError(l) == null && _dateError(l) == null;

  Future<void> _pickDate() async {
    final today = _today;
    final now = DateTime.utc(today.year, today.month, today.day);
    final d = _date ?? today;
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.utc(d.year, d.month, d.day),
      firstDate: DateTime.utc(today.year - 5),
      lastDate: now,
    );
    if (picked != null && mounted) {
      setState(() => _date = CivilDate(picked.year, picked.month, picked.day));
    }
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context);
    setState(() => _touched = true);
    if (!_valid(l) || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final repo = await ref.read(goalsRepositoryProvider.future);
      final v = _minor!;
      if (_g.isGold) {
        _take
            ? await repo.withdrawGold(_g.id, v, date: _date)
            : await repo.addGoldManual(_g.id, v, date: _date);
      } else {
        final m = Money(_g.currency!, v);
        _take
            ? await repo.withdraw(_g.id, m, date: _date)
            : await repo.addManual(_g.id, m, date: _date);
      }
      if (mounted) Navigator.of(context).pop(true);
    } on GoalWriteException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.code == GoalWriteException.withdrawExceedsSaved
            ? l.moneyGoalDetailTooMuch
            : l.moneyGoalDetailFailed;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l.moneyGoalDetailFailed;
      });
    }
  }

  Future<void> _pickTxn() async {
    final l = AppLocalizations.of(context);
    final id = await showZSheet<String>(
      context: context,
      title: l.moneyGoalDetailPickTxn,
      builder: (_) => _TxnPicker(currency: _g.currency!.code),
    );
    if (id == null || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final repo = await ref.read(goalsRepositoryProvider.future);
      await repo.assignTransaction(_g.id, id);
      if (mounted) Navigator.of(context).pop(true);
    } on Object {
      // Any typed refusal (other currency, already in a goal, not eligible):
      // nothing was written, say so calmly.
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l.moneyGoalDetailFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final f = GoalFmt.of(context, ref);
    final c = ZColors.of(context);
    final showErr = _touched || _amount.text.isNotEmpty;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const Key('goal-entry-amount'),
          controller: _amount,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩.,٫]')),
          ],
          onChanged: (_) => setState(() => _error = null),
          decoration: InputDecoration(
            labelText: _g.isGold
                ? l.moneyGoalDetailGrams
                : l.moneyGoalDetailAmount,
            suffixText: _g.isGold
                ? l.commonUnitGrams('').trim()
                : MoneyFormat.currencyLabel(_g.currency!, languageCode: f.lang),
            errorText: showErr ? _amountError(l) : null,
          ),
        ),
        const SizedBox(height: ZSpacing.md),
        Semantics(
          button: true,
          label: '${l.moneyGoalDetailDate}, ${f.dayMonth(_date ?? _today)}',
          excludeSemantics: true,
          child: InkWell(
            key: const Key('goal-entry-date'),
            onTap: _pickDate,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: ZSpacing.minTarget),
              child: Row(
                children: [
                  Text(
                    l.moneyGoalDetailDate,
                    style: ZType.label.copyWith(color: c.textMuted),
                  ),
                  const Spacer(),
                  Text(
                    f.dayMonth(_date ?? _today),
                    style: ZType.body.copyWith(color: c.primary),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_dateError(l) != null)
          Text(
            _dateError(l)!,
            style: ZType.caption.copyWith(color: c.warningText),
          ),
        if (_error != null) ...[
          const SizedBox(height: ZSpacing.sm),
          ZBanner(message: _error!, tone: ZBannerTone.warning),
        ],
        const SizedBox(height: ZSpacing.md),
        if (!_take && !_g.isGold) ...[
          ZButton(
            key: const Key('goal-entry-pick'),
            label: l.moneyGoalDetailPickTxn,
            variant: ZButtonVariant.secondary,
            onPressed: _busy ? null : _pickTxn,
          ),
          const SizedBox(height: ZSpacing.sm),
        ],
        ZButton(
          label: l.commonActionSave,
          loading: _busy,
          onPressed: _valid(l) && !_busy ? _submit : null,
        ),
      ],
    );
  }
}

class _TxnPicker extends ConsumerWidget {
  const _TxnPicker({required this.currency});

  final String currency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final f = GoalFmt.of(context, ref);
    final c = ZColors.of(context);
    final items = ref.watch(goalTxnCandidatesProvider(currency));
    return items.when(
      loading: () => const Padding(
        padding: EdgeInsetsDirectional.all(ZSpacing.xl),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) =>
          ZBanner(message: l.commonErrorLoadFailed, tone: ZBannerTone.warning),
      data: (list) => list.isEmpty
          ? Padding(
              padding: const EdgeInsetsDirectional.only(bottom: ZSpacing.xl),
              child: Text(
                l.moneyGoalDetailNoTxns,
                style: ZType.body.copyWith(color: c.textMuted),
              ),
            )
          : ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 420),
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final t in list)
                    ListTile(
                      minTileHeight: ZSpacing.minTarget,
                      title: Text(
                        t.label.isEmpty ? f.dayMonth(t.date) : t.label,
                      ),
                      subtitle: Text(f.dayMonth(t.date)),
                      trailing: AmountText(f.money(t.money)),
                      onTap: () => Navigator.of(context).pop(t.id),
                    ),
                ],
              ),
            ),
    );
  }
}
