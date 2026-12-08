// T-389 (S-26, D-103): "Days ahead". Reads `forecastProvider` and switches
// over the sealed `ForecastOutcome` exhaustively. Every figure is an estimate
// and carries "≈"; the standard-Arabic disclaimer is always shown (FR-FCST-06).
// Nothing is sent anywhere; amounts follow hide-amounts (D-67).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/l10n/date_format.dart';
import '../../../core/l10n/digits_mode.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/locale_providers.dart';
import '../../../core/l10n/money_format.dart';
import '../../../core/settings/settings_keys.dart';
import '../../../core/settings/settings_providers.dart';
import '../../../core/theme/z_tokens.dart';
import '../../../core/ui/amount_semantics.dart';
import '../../../core/ui/z_button.dart';
import '../../../core/ui/z_currency_switcher.dart';
import '../../../core/ui/z_mascot_bubble.dart';
import '../../insights/presentation/charts/chart_format.dart';
import '../../insights/presentation/charts/charts_providers.dart';
import '../../insights/presentation/v2/overview_providers.dart';
import '../../insights/presentation/v2/v2_card.dart';
import '../../insights/presentation/v2/v2_format.dart';
import '../../mascot/presentation/zaghlol_avatar.dart';
import '../../recurring/presentation/bills_screen.dart' show openBillEditor;
import '../data/forecast_providers.dart';
import '../domain/forecast_view.dart';
import 'forecast_bars.dart';

enum _Menu { warn, counted }

// Id shapes written by the forecast repository (`due:<item>:<date>`).
const _salaryPrefix = 'salary:';
const _duePrefix = 'due:';
const _idSeparator = ':';

class ForecastScreen extends ConsumerStatefulWidget {
  const ForecastScreen({super.key, this.initialCode});

  /// The currency to open on; null: the Overview currency.
  final String? initialCode;

  @override
  ConsumerState<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends ConsumerState<ForecastScreen> {
  String? _code;
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final fallback = ref.watch(overviewCurrencyProvider).value;
    final code = _code ?? widget.initialCode ?? fallback;
    final codes = <String>[
      for (final cur
          in ref.watch(chartsCurrenciesProvider).value ?? const <Currency>[])
        cur.code,
    ];
    if (code != null && !codes.contains(code)) codes.insert(0, code);
    // Kept loaded so the dialog opens on the current threshold.
    if (code != null) ref.watch(forecastWarnBelowProvider(code));
    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        backgroundColor: c.bg,
        title: Text(l.insightsForecastTitle),
        actions: [
          PopupMenuButton<_Menu>(
            tooltip: l.commonActionMore,
            constraints: const BoxConstraints(minWidth: ZSpacing.minTarget),
            onSelected: (m) {
              switch (m) {
                case _Menu.warn:
                  if (code != null) _askWarnBelow(code);
                case _Menu.counted:
                  _showCounted();
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _Menu.warn,
                child: Text(l.insightsForecastWarnBelow),
              ),
              PopupMenuItem(
                value: _Menu.counted,
                child: Text(l.insightsForecastWhatCounted),
              ),
            ],
          ),
        ],
      ),
      body: code == null
          ? const _Skeleton()
          : ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(
                ZSpacing.screen,
                ZSpacing.sm,
                ZSpacing.screen,
                ZSpacing.xl,
              ),
              children: [
                if (codes.length > 1)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      bottom: ZSpacing.md,
                    ),
                    child: ZCurrencySwitcher(
                      codes: codes,
                      selected: code,
                      onSelected: (v) => setState(() {
                        _code = v;
                        _selected = null;
                      }),
                    ),
                  ),
                _Content(
                  code: code,
                  selected: _selected,
                  onSelect: (i) =>
                      setState(() => _selected = _selected == i ? null : i),
                  onCounted: _showCounted,
                ),
              ],
            ),
    );
  }

  void _showCounted() {
    final l = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(
            ZSpacing.screen,
            0,
            ZSpacing.screen,
            ZSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l.insightsForecastWhatCounted,
                  style: ZType.title.copyWith(color: ZColors.of(ctx).text),
                ),
              ),
              const SizedBox(height: ZSpacing.md),
              for (final line in [
                l.insightsForecastCountedStart,
                l.insightsForecastCountedDues,
                l.insightsForecastCountedIncome,
                l.insightsForecastCountedEveryday,
                l.insightsForecastCountedSetAside,
                l.insightsForecastCountedHero,
              ])
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    bottom: ZSpacing.md,
                  ),
                  child: Text(
                    line,
                    style: ZType.body.copyWith(color: ZColors.of(ctx).text),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _askWarnBelow(String code) async {
    final cur = Currency.of(code);
    final current = ref.read(forecastWarnBelowProvider(code)).value ?? 0;
    final minor = await showDialog<int>(
      context: context,
      builder: (_) => _WarnDialog(
        currency: cur,
        initial: current == 0 || ref.read(hideAmountsProvider)
            ? ''
            : MoneyFormat.format(
                Money.fromStorage(current, code),
                languageCode: 'en',
                digits: DigitsMode.western,
                hidden: ref.read(hideAmountsProvider),
                withCurrency: false,
                dropZeroFraction: true,
              ).replaceAll(',', ''),
      ),
    );
    if (minor == null) return;
    final repo = await ref.read(settingsRepositoryProvider.future);
    await repo.set(Settings.forecastWarnBelow(cur), minor);
  }
}

class _WarnDialog extends StatefulWidget {
  const _WarnDialog({required this.currency, required this.initial});
  final Currency currency;
  final String initial;

  @override
  State<_WarnDialog> createState() => _WarnDialogState();
}

class _WarnDialogState extends State<_WarnDialog> {
  late final _ctl = TextEditingController(text: widget.initial);
  bool _invalid = false;

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  void _save() {
    final m = MoneyFormat.parseInput(
      normalizeDigits(_ctl.text).trim(),
      widget.currency,
    );
    if (m == null || m.minor < 0) {
      setState(() => _invalid = true);
      return;
    }
    Navigator.of(context).pop(m.minor);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.insightsForecastWarnBelow),
      content: TextField(
        controller: _ctl,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: l.insightsForecastWarnBelowField(widget.currency.code),
          errorText: _invalid ? l.insightsForecastWarnBelowInvalid : null,
        ),
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.commonActionCancel),
        ),
        TextButton(onPressed: _save, child: Text(l.commonActionSave)),
      ],
    );
  }
}

class _Content extends ConsumerWidget {
  const _Content({
    required this.code,
    required this.selected,
    required this.onSelect,
    required this.onCounted,
  });
  final String code;
  final int? selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onCounted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final outcome = ref.watch(forecastProvider(ForecastKey(code)));
    return outcome.when(
      loading: () => const _Skeleton(inList: true),
      error: (_, _) => _Message(
        text: l.commonErrorLoadFailed,
        moment: ZaghlolMoment.oops,
        action: ZButton(
          label: l.commonActionTryAgain,
          onPressed: () => ref.invalidate(forecastProvider),
        ),
      ),
      data: (o) => switch (o) {
        ForecastReady(:final view) => _Ready(
          view: view,
          selected: selected,
          onSelect: onSelect,
          onCounted: onCounted,
        ),
        ForecastEmpty(:final reason) => switch (reason) {
          // Entry points are hidden when off; if reached anyway, show nothing.
          ForecastEmptyReason.disabled => const SizedBox.shrink(),
          ForecastEmptyReason.noStart => _Message(
            text: l.insightsForecastEmptyNoStart,
            moment: ZaghlolMoment.thinking,
          ),
          ForecastEmptyReason.nothingComing => _Message(
            text: l.insightsForecastEmptyNothing,
            moment: ZaghlolMoment.sleep,
          ),
        },
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, required this.moment, this.action});
  final String text;
  final ZaghlolMoment moment;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = ZColors.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.all(ZSpacing.xl),
      child: Column(
        children: [
          ZaghlolAvatar(moment: moment, size: 120),
          const SizedBox(height: ZSpacing.md),
          Text(
            text,
            textAlign: TextAlign.center,
            style: ZType.body.copyWith(color: c.textMuted),
          ),
          if (action != null) ...[const SizedBox(height: ZSpacing.lg), action!],
          const SizedBox(height: ZSpacing.lg),
          const _Disclaimer(),
        ],
      ),
    );
  }
}

class _Disclaimer extends StatelessWidget {
  const _Disclaimer();

  @override
  Widget build(BuildContext context) => Text(
    AppLocalizations.of(context).insightsForecastDisclaimer,
    style: ZType.caption.copyWith(color: ZColors.of(context).textMuted),
  );
}

/// Bars skeleton and three rows while the forecast loads.
class _Skeleton extends StatelessWidget {
  const _Skeleton({this.inList = false});
  final bool inList;

  @override
  Widget build(BuildContext context) {
    final c = ZColors.of(context);
    Widget block(double h) => Padding(
      padding: const EdgeInsetsDirectional.only(bottom: ZSpacing.md),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.surfaceSunk,
          borderRadius: BorderRadius.circular(ZRadius.lg),
        ),
        child: SizedBox(height: h, width: double.infinity),
      ),
    );
    final body = Column(
      children: [block(200), block(56), block(56), block(56)],
    );
    return Semantics(
      container: true,
      excludeSemantics: true,
      child: inList
          ? body
          : Padding(
              padding: const EdgeInsetsDirectional.all(ZSpacing.screen),
              child: body,
            ),
    );
  }
}

/// One line of "Coming up".
class _Entry {
  _Entry({required this.item, required this.income});
  final ForecastItem? item;
  final bool income;
}

class _Ready extends ConsumerWidget {
  const _Ready({
    required this.view,
    required this.selected,
    required this.onSelect,
    required this.onCounted,
  });
  final ForecastView view;
  final int? selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onCounted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final digits = ref.watch(digitsModeProvider(lang));
    final r = view.result;
    String dayName(CivilDate d) => forecastDayName(d, lang, digits);
    String approx(Money m, [String sign = '']) =>
        l.commonCurrencyApproxChip(_signedMoney(ref, context, m, sign));
    final lowDate = dayName(r.tightest.date);
    final low = r.belowThreshold;

    // Items on the tightest day, for Captain Zaghlol's calm line.
    final lowItems = [
      for (final d in r.dueItems)
        if (d.date == r.tightest.date && d.label != null) d.label!,
    ];

    final entries = [
      for (final d in r.dueItems) _Entry(item: d, income: false),
      for (final d in r.incomeItems) _Entry(item: d, income: true),
    ]..sort((a, b) => a.item!.date.compareTo(b.item!.date));

    final selDate = selected == null ? null : r.days[selected!].date;
    final toPayday = view.lastDay.difference(view.today) + 1;
    final showChip = view.lastDay.difference(view.today) < maxForecastDays - 1;

    final asOf = ZDateFormat.date(
      DateTime.utc(view.today.year, view.today.month, view.today.day, 12),
      lang,
      digits,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showChip)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: ZSpacing.md),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.primaryContainer,
                  borderRadius: BorderRadius.circular(ZRadius.pill),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: ZSpacing.md,
                    vertical: ZSpacing.xs,
                  ),
                  child: Text(
                    l.homeHeroDaysToPayday(
                      toPayday,
                      digits.render('$toPayday'),
                    ),
                    style: ZType.caption.copyWith(color: c.onPrimaryContainer),
                  ),
                ),
              ),
            ),
          ),
        V2Card(
          title: l.insightsForecastChartTitle,
          subtitle: l.insightsForecastEstimate,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ForecastBars(
                days: r.days,
                tightest: r.tightest,
                showLow: low,
                selected: selected,
                onSelect: onSelect,
              ),
              if (low) ...[
                const SizedBox(height: ZSpacing.md),
                Semantics(
                  container: true,
                  label: a11yAmounts(
                    l,
                    l.insightsForecastLow(
                      lowDate,
                      chartMoney(ref, context, r.tightest.left),
                    ),
                  ),
                  excludeSemantics: true,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.warningBg,
                      borderRadius: BorderRadius.circular(ZRadius.md),
                    ),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(ZSpacing.md),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: c.warningText),
                          const SizedBox(width: ZSpacing.sm),
                          Expanded(
                            child: Text(
                              l.insightsForecastLow(
                                lowDate,
                                isolate(
                                  chartMoney(ref, context, r.tightest.left),
                                ),
                              ),
                              style: ZType.label.copyWith(
                                color: c.warningText,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (view.everydaySource == EverydaySource.currentPace)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: ZSpacing.md),
            child: Text(
              l.insightsForecastEarly,
              style: ZType.bodySmall.copyWith(color: c.textMuted),
            ),
          ),
        if (low && lowItems.length >= 2)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: ZSpacing.md),
            child: ZMascotBubble(
              message: l.mascotForecastLow(lowDate, lowItems[0], lowItems[1]),
              moment: ZaghlolMoment.shocked,
              avatarSize: 56,
            ),
          ),
        V2Card(
          title: l.insightsForecastUpcoming,
          child: Column(
            children: [
              for (final e in entries)
                _Row(
                  entry: e,
                  highlighted:
                      selDate != null &&
                      (e.item!.date == selDate ||
                          e.item!.overdue && selDate == view.today),
                  approx: approx,
                  today: view.today,
                ),
              if (!view.everydayPerDay.isZero)
                _EverydayRow(view: view, approx: approx),
            ],
          ),
        ),
        Text(
          view.startSource == ForecastStartSource.balances
              ? l.insightsForecastStartBalance(asOf)
              : l.insightsForecastStartBudget,
          style: ZType.caption.copyWith(color: c.textMuted),
        ),
        const SizedBox(height: ZSpacing.xs),
        const _Disclaimer(),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: onCounted,
            style: TextButton.styleFrom(
              minimumSize: const Size(ZSpacing.minTarget, ZSpacing.minTarget),
            ),
            child: Text(l.insightsForecastWhatCounted),
          ),
        ),
      ],
    );
  }
}

class _EverydayRow extends ConsumerWidget {
  const _EverydayRow({required this.view, required this.approx});
  final ForecastView view;
  final String Function(Money, [String]) approx;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final detail = view.everydaySource == EverydaySource.lastThreePeriods
        ? l.insightsForecastItemAverage(
            ref
                .watch(
                  digitsModeProvider(
                    Localizations.localeOf(context).languageCode,
                  ),
                )
                .render(l.chatUnitMonths(3, 3)),
          )
        : l.insightsForecastEverydayPace;
    return _RowShell(
      icon: Icons.shopping_basket_outlined,
      title: l.insightsForecastEveryday,
      detail: detail,
      amount: approx(view.everydayPerDay, '−'),
      incomeColour: false,
      semantics: a11yAmounts(
        l,
        '${l.insightsForecastEveryday}, $detail, ${approx(view.everydayPerDay, '−')}',
      ),
    );
  }
}

class _Row extends ConsumerWidget {
  const _Row({
    required this.entry,
    required this.highlighted,
    required this.approx,
    required this.today,
  });
  final _Entry entry;
  final bool highlighted;
  final String Function(Money, [String]) approx;
  final CivilDate today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final digits = ref.watch(digitsModeProvider(lang));
    final item = entry.item!;
    final String name;
    if (entry.income) {
      name = item.id.startsWith(_salaryPrefix)
          ? l.insightsForecastSalary
          : item.label ?? l.insightsForecastPayout;
    } else {
      name = item.label ?? '';
    }
    final overdue = item.overdue;
    final detail = overdue
        ? l.insightsForecastOverdue(
            forecastDayName(item.originalDate!, lang, digits),
          )
        : forecastDayName(item.date, lang, digits);
    final sign = entry.income ? '+' : '−';
    final amount = approx(item.amount, sign);
    // A bill or instalment opens its editor; income has nothing to open.
    final parts = item.id.split(_idSeparator);
    final billId =
        !entry.income && item.id.startsWith(_duePrefix) && parts.length > 2
        ? parts[1]
        : null;
    return _RowShell(
      icon: entry.income ? Icons.trending_up : Icons.receipt_long_outlined,
      title: name,
      detail: detail,
      hint: overdue ? l.insightsForecastOverdueHint : null,
      amount: amount,
      incomeColour: entry.income,
      highlighted: highlighted,
      warn: overdue,
      onTap: billId == null
          ? null
          : () => openBillEditor(context, itemId: billId),
      semantics: a11yAmounts(
        l,
        '$name, $detail, $amount${overdue ? ', ${l.insightsForecastOverdueHint}' : ''}',
      ),
    );
  }
}

class _RowShell extends StatelessWidget {
  const _RowShell({
    required this.icon,
    required this.title,
    required this.detail,
    required this.amount,
    required this.incomeColour,
    required this.semantics,
    this.hint,
    this.highlighted = false,
    this.warn = false,
    this.onTap,
  });
  final IconData icon;
  final String title;
  final String detail;
  final String? hint;
  final String amount;
  final bool incomeColour;
  final bool highlighted;
  final bool warn;
  final VoidCallback? onTap;
  final String semantics;

  @override
  Widget build(BuildContext context) {
    final c = ZColors.of(context);
    return Semantics(
      container: true,
      button: onTap != null,
      label: semantics,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(ZRadius.md),
        child: Container(
          constraints: const BoxConstraints(minHeight: ZSpacing.minTarget),
          padding: const EdgeInsetsDirectional.symmetric(vertical: ZSpacing.sm),
          decoration: BoxDecoration(
            color: highlighted ? c.primaryContainer : null,
            borderRadius: BorderRadius.circular(ZRadius.md),
          ),
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: c.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(ZSpacing.sm),
                  child: Icon(icon, size: 20, color: c.onPrimaryContainer),
                ),
              ),
              const SizedBox(width: ZSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: ZType.bodySmall.copyWith(
                        color: c.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      detail,
                      style: ZType.caption.copyWith(
                        color: warn ? c.warningText : c.textMuted,
                        fontWeight: warn ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    if (hint != null)
                      Text(
                        hint!,
                        style: ZType.caption.copyWith(color: c.textMuted),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: ZSpacing.sm),
              Text(
                isolate(amount),
                style: ZType.bodySmall.copyWith(
                  color: incomeColour ? c.incomeText : c.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens S-26 on [code] (null: the Overview currency).
void openForecast(BuildContext context, {String? code}) {
  Navigator.of(context).push<void>(
    MaterialPageRoute(builder: (_) => ForecastScreen(initialCode: code)),
  );
}

/// [m] with the app's standard signed-money look: the sign sits inside the
/// bidi-isolated run with the number and currency (`-٨٬٠٠٠ ج.م`), as on the
/// Home feed. `−` makes the amount negative, `+` adds an explicit plus.
String _signedMoney(WidgetRef ref, BuildContext context, Money m, String sign) {
  if (sign == '−') {
    return chartMoney(ref, context, Money(m.currency, -m.minor.abs()));
  }
  final text = chartMoney(ref, context, m);
  if (sign != '+') return text;
  return isolate('+${text.replaceAll(RegExp('[\u2068\u2069]'), '')}');
}
