// T-391 (D-104, S-27): the fees radar. What bank and wallet fees cost in the
// chosen period, per currency (never summed across currencies, BR-FEE-03),
// split by type, with one tip from the user's own data (FR-FEE-03).
// States: loading, error, empty ("No fees. Nice!"), first period (no
// comparison), one type only (no split bar), amounts hidden (D-67: amounts
// `****`, counts stay). Tapping a type opens its fees; each opens S-12.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/l10n/date_format.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/locale_providers.dart';
import '../../../core/theme/z_tokens.dart';
import '../../../core/ui/amount_semantics.dart';
import '../../../core/ui/z_card.dart';
import '../../../core/ui/z_currency_switcher.dart';
import '../../../core/ui/z_hide_amounts_button.dart';
import '../../../core/ui/z_mascot_bubble.dart';
import '../../goals/presentation/goals_navigation.dart'
    show goalTransactionOpenerProvider;
import '../../insights/application/chart_period_providers.dart';
import '../../insights/domain/chart_period_selection.dart';
import '../../insights/presentation/charts/chart_card.dart';
import '../../insights/presentation/charts/chart_format.dart';
import '../../insights/presentation/charts/chart_palette.dart';
import '../../insights/presentation/charts/chart_period_bar.dart';
import '../../insights/presentation/charts/chart_period_text.dart';
import '../../insights/presentation/v2/v2_card.dart';
import '../../insights/presentation/v2/v2_format.dart';
import '../../mascot/presentation/zaghlol_avatar.dart';
import '../../transactions/presentation/detail/transaction_detail_screen.dart';
import '../data/fees_providers.dart';
import '../domain/fees_models.dart';
import 'fee_labels.dart';

Future<void> openFeesRadar(BuildContext context, {String? currency}) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FeesRadarScreen(initialCurrency: currency),
      ),
    );

/// Opens S-12 (the shell's opener when it gave one).
void openFeeTransaction(BuildContext context, WidgetRef ref, String id) {
  final opener = ref.read(goalTransactionOpenerProvider);
  if (opener != null) return opener(context, id);
  unawaited(
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TransactionDetailScreen(transactionId: id),
      ),
    ),
  );
}

/// "than November" / "than 5 Oct – 4 Nov": the previous period, named.
String feesPrevName(BuildContext context, WidgetRef ref) {
  final r = ref.watch(chartsResolvedPeriodProvider).value;
  if (r == null) return '';
  final lang = Localizations.localeOf(context).languageCode;
  if (r.kind == ChartPeriodKind.cycle || r.kind == ChartPeriodKind.month) {
    return ZDateFormat.cycleMonthName(r.previous.from, lang);
  }
  return ChartPeriodText.of(context, ref).range(r.previous);
}

class FeesRadarScreen extends ConsumerStatefulWidget {
  const FeesRadarScreen({super.key, this.initialCurrency});
  final String? initialCurrency;

  @override
  ConsumerState<FeesRadarScreen> createState() => _FeesRadarState();
}

class _FeesRadarState extends ConsumerState<FeesRadarScreen> {
  String? _picked;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final currencies = ref.watch(feesCurrenciesProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.insightsFeesTitle),
        actions: const [ZHideAmountsButton()],
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          ZSpacing.screen,
          ZSpacing.sm,
          ZSpacing.screen,
          ZSpacing.xxl,
        ),
        children: [
          const ChartPeriodBar(),
          const SizedBox(height: ZSpacing.md),
          ...currencies.when(
            loading: () => [ChartSkeleton(title: l.insightsFeesTitle)],
            error: (_, _) => [
              ChartError(
                title: l.insightsFeesTitle,
                onRetry: () => ref.invalidate(feesCurrenciesProvider),
              ),
            ],
            data: _content,
          ),
          const _Footer(),
        ],
      ),
    );
  }

  List<Widget> _content(List<Currency> list) {
    final l = AppLocalizations.of(context);
    if (list.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsetsDirectional.only(bottom: ZSpacing.md),
          child: ZMascotBubble(
            key: const Key('fees-empty'),
            message: l.insightsFeesEmpty,
            moment: ZaghlolMoment.proud,
            avatarSize: 56,
          ),
        ),
      ];
    }
    final codes = [for (final c in list) c.code];
    final want = _picked ?? widget.initialCurrency;
    final code = codes.contains(want) ? want! : codes.first;
    return [
      Padding(
        padding: const EdgeInsetsDirectional.only(bottom: ZSpacing.md),
        child: ZCurrencySwitcher(
          codes: codes,
          selected: code,
          onSelected: (c) => setState(() => _picked = c),
        ),
      ),
      _Summary(code: code),
    ];
  }
}

class _Summary extends ConsumerWidget {
  const _Summary({required this.code});
  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(feesSummaryProvider(code));
    return s.when(
      loading: () => ChartSkeleton(title: l.insightsFeesTitle),
      error: (_, _) => ChartError(
        title: l.insightsFeesTitle,
        onRetry: () => ref.invalidate(feesSummaryProvider(code)),
      ),
      data: (data) => data.isEmpty
          ? Padding(
              padding: const EdgeInsetsDirectional.only(bottom: ZSpacing.md),
              child: ZMascotBubble(
                key: const Key('fees-empty'),
                message: l.insightsFeesEmpty,
                moment: ZaghlolMoment.proud,
                avatarSize: 56,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TotalCard(data: data),
                _TipBubble(data: data),
                _TypesCard(data: data),
              ],
            ),
    );
  }
}

class _TotalCard extends ConsumerWidget {
  const _TotalCard({required this.data});
  final FeesSummary data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final total = chartMoney(ref, context, data.total);
    final delta = data.deltaMinor;
    final n = v2Digits(ref, context, data.count);
    final count = l.insightsFeesCount(data.count, n);
    String? deltaLine;
    if (delta != null && delta != 0) {
      final amt = chartMoney(ref, context, Money(data.currency, delta.abs()));
      final prev = feesPrevName(context, ref);
      deltaLine = delta > 0
          ? l.insightsFeesDeltaMore(amt, prev)
          : l.insightsFeesDeltaLess(amt, prev);
    }
    return V2Card(
      title: l.insightsFeesTotal,
      child: Semantics(
        container: true,
        label: a11yAmounts(
          l,
          [l.insightsFeesTotal, total, ?deltaLine, count].join('. '),
        ),
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isolate(total),
              key: const Key('fees-total'),
              style: ZType.display.copyWith(color: c.text),
            ),
            if (deltaLine != null)
              Text(
                '${isolate(deltaLine)} · $count',
                key: const Key('fees-delta'),
                style: ZType.bodySmall.copyWith(color: c.textMuted),
              )
            else
              Text(count, style: ZType.bodySmall.copyWith(color: c.textMuted)),
            if (data.hasSplit) ...[
              const SizedBox(height: ZSpacing.md),
              _SplitBar(data: data),
            ],
          ],
        ),
      ),
    );
  }
}

/// The share of each type, drawn with fills that differ in lightness; the
/// rows below name them (never colour alone).
class _SplitBar extends StatelessWidget {
  const _SplitBar({required this.data});
  final FeesSummary data;

  @override
  Widget build(BuildContext context) {
    final c = ZColors.of(context);
    return ClipRRect(
      key: const Key('fees-split'),
      borderRadius: BorderRadius.circular(ZRadius.pill),
      child: SizedBox(
        height: 12,
        child: Row(
          children: [
            for (final t in data.byType)
              Expanded(
                flex: t.total.minor,
                child: ColoredBox(
                  color: ZChartColors.feeFill(c, t.type),
                  child: const SizedBox.expand(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TipBubble extends ConsumerWidget {
  const _TipBubble({required this.data});
  final FeesSummary data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tip = feeTipOf(data);
    if (tip == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final amount = chartMoney(ref, context, tip.amount);
    final text = switch (tip.kind) {
      FeeTipKind.atm => l.mascotFeesAtm(
        tip.count,
        isolate(amount),
        v2Digits(ref, context, tip.count),
      ),
      FeeTipKind.fx => l.mascotFeesFx(isolate(amount)),
    };
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: ZSpacing.md),
      child: ZMascotBubble(
        key: const Key('fees-tip'),
        message: text,
        moment: ZaghlolMoment.detective,
        avatarSize: 56,
      ),
    );
  }
}

class _TypesCard extends ConsumerWidget {
  const _TypesCard({required this.data});
  final FeesSummary data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return V2Card(
      title: l.insightsFeesSection,
      child: Column(
        children: [
          for (final t in data.byType)
            _TypeRow(
              stat: t,
              onTap: () => unawaited(
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => FeeTypeEntriesScreen(
                      code: data.currency.code,
                      type: t.type,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TypeRow extends ConsumerWidget {
  const _TypeRow({required this.stat, required this.onTap});
  final FeeTypeStat stat;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final name = feeTypeLabel(l, stat.type);
    final count = l.insightsFeesCount(
      stat.count,
      v2Digits(ref, context, stat.count),
    );
    final amount = chartMoney(ref, context, stat.total);
    return Semantics(
      button: true,
      label: a11yAmounts(l, l.insightsFeesRowA11y(name, count, amount)),
      excludeSemantics: true,
      child: InkWell(
        key: Key('fees-type-${stat.type}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(ZRadius.sm),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: ZSpacing.minTarget),
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: ZChartColors.feeFill(c, stat.type),
                  shape: BoxShape.circle,
                ),
                child: const SizedBox(width: 10, height: 10),
              ),
              const SizedBox(width: ZSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: ZType.bodySmall.copyWith(color: c.text),
                    ),
                    Text(
                      count,
                      style: ZType.caption.copyWith(color: c.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: ZSpacing.sm),
              Text(
                isolate(amount),
                style: ZType.bodySmall.copyWith(
                  color: c.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Icon(Icons.chevron_right, color: c.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: ZSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.insightsFeesCounted,
            style: ZType.caption.copyWith(color: c.textMuted),
          ),
          const SizedBox(height: ZSpacing.xs),
          Text(
            l.insightsFeesFooter,
            style: ZType.caption.copyWith(color: c.textMuted),
          ),
        ],
      ),
    );
  }
}

/// The fees of one type in the chosen period; each opens S-12.
class FeeTypeEntriesScreen extends ConsumerWidget {
  const FeeTypeEntriesScreen({
    super.key,
    required this.code,
    required this.type,
  });
  final String code;
  final String type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final s = ref.watch(feesSummaryProvider(code));
    final lang = Localizations.localeOf(context).languageCode;
    final digits = ref.watch(digitsModeProvider(lang));
    return Scaffold(
      appBar: AppBar(
        title: Text(feeTypeLabel(l, type)),
        actions: const [ZHideAmountsButton()],
      ),
      body: s.when(
        loading: () => ListView(
          padding: const EdgeInsetsDirectional.all(ZSpacing.screen),
          children: [ChartSkeleton(title: feeTypeLabel(l, type))],
        ),
        error: (_, _) => ListView(
          padding: const EdgeInsetsDirectional.all(ZSpacing.screen),
          children: [
            ChartError(
              title: feeTypeLabel(l, type),
              onRetry: () => ref.invalidate(feesSummaryProvider(code)),
            ),
          ],
        ),
        data: (data) {
          final rows = [
            for (final e in data.entries)
              if (e.type == type) e,
          ];
          return ListView(
            padding: const EdgeInsetsDirectional.all(ZSpacing.screen),
            children: [
              ZCard(
                padding: EdgeInsetsDirectional.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < rows.length; i++)
                      ZListRow(
                        key: Key('fee-entry-$i'),
                        title: rows[i].label ?? feeTypeLabel(l, type),
                        subtitle: ZDateFormat.date(
                          rows[i].occurredAt,
                          lang,
                          digits,
                        ),
                        subtitleWidget: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ZDateFormat.date(
                                rows[i].occurredAt,
                                lang,
                                digits,
                              ),
                              style: ZType.bodySmall.copyWith(
                                color: c.textMuted,
                              ),
                            ),
                            Text(
                              rows[i].included
                                  ? l.transactionsDetailFeeIncluded
                                  : l.transactionsDetailFeeSeparate,
                              style: ZType.caption.copyWith(color: c.textMuted),
                            ),
                          ],
                        ),
                        trailing: Text(
                          isolate(chartMoney(ref, context, rows[i].amount)),
                          style: ZType.bodySmall.copyWith(
                            color: c.text,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        showChevron: true,
                        showDivider: i > 0,
                        onTap: () =>
                            openFeeTransaction(context, ref, rows[i].txnId),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
