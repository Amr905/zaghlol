// T-389 (S-26, C-38): the forecast bars. fl_chart draws left to right, so in
// RTL the data runs reversed and today sits at the start (right) edge. Values
// are integer minor units; they become doubles only at the fl_chart boundary.

import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/l10n/digits_mode.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/locale_providers.dart';
import '../../../core/theme/z_tokens.dart';
import '../../../core/ui/amount_semantics.dart';
import '../../insights/presentation/v2/v2_format.dart';

/// One bar's date as `Mon 21` (day of week and number).
String forecastDayName(CivilDate d, String lang, DigitsMode digits) => digits
    .render(DateFormat.MMMEd(lang).format(DateTime(d.year, d.month, d.day)));

/// Blank lines to add under a value label so it clears the taller bars its
/// width reaches over (T-435). [heights] are in screen order; the plot is 200
/// px high with 25 % head room above [maxMinor].
@visibleForTesting
int forecastLabelLiftLines({
  required List<double> heights,
  required int pos,
  required double labelWidth,
  required double width,
  required int maxMinor,
  required double lineHeight,
}) {
  final n = heights.length;
  final slotW = width / n;
  final half = labelWidth / 2;
  final cx = (slotW * pos + slotW / 2).clamp(
    half,
    math.max(half, width - half),
  );
  var top = heights[pos];
  for (var q = 0; q < n; q++) {
    final qx = slotW * q + slotW / 2;
    if ((qx - cx).abs() <= half + slotW / 4) top = math.max(top, heights[q]);
  }
  final px = (top - heights[pos]) / (maxMinor * 1.25) * 200;
  return (px / lineHeight).ceil();
}

class ForecastBars extends ConsumerWidget {
  const ForecastBars({
    super.key,
    required this.days,
    required this.tightest,
    required this.showLow,
    required this.selected,
    required this.onSelect,
  });

  final List<ForecastDay> days;
  final ForecastDay tightest;

  /// True when the tightest day is below the warn threshold: it gets the
  /// accent colour and a bold label (never colour alone).
  final bool showLow;
  final int? selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final digits = ref.watch(digitsModeProvider(lang));
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final n = days.length;
    final lowIndex = days.indexOf(tightest);
    final scale = MediaQuery.textScalerOf(context);
    final labelHeight = scale.scale(44);
    final every = n <= 10 ? 1 : (n / 8).ceil();

    var maxMinor = 1;
    for (final d in days) {
      if (d.left.minor > maxMinor) maxMinor = d.left.minor;
    }
    // A bar at or below zero keeps a small stub so the day stays visible.
    final stub = maxMinor * 0.05;
    double height(ForecastDay d) =>
        d.left.minor > stub ? d.left.minor.toDouble() : stub;

    final order = [for (var i = 0; i < n; i++) rtl ? n - 1 - i : i];
    String money(ForecastDay d) =>
        v2AxisMoney(ref, context, d.left.minor, d.left.currency);

    bool labelled(int i) => i == 0 || i == lowIndex || i == selected;

    final groups = <BarChartGroupData>[];
    for (var pos = 0; pos < n; pos++) {
      final i = order[pos];
      final isLow = showLow && i == lowIndex;
      groups.add(
        BarChartGroupData(
          x: pos,
          showingTooltipIndicators: labelled(i) ? [0] : const [],
          barRods: [
            BarChartRodData(
              toY: height(days[i]),
              width:
                  (n > 20
                          ? 6
                          : n > 10
                          ? 12
                          : 22)
                      .toDouble(),
              borderRadius: BorderRadius.circular(ZRadius.sm / 2),
              color: isLow
                  ? c.accent
                  : i == 0
                  ? c.primary
                  : c.brandMint.withValues(alpha: i == selected ? 1 : 0.55),
            ),
          ],
        ),
      );
    }

    Widget titleFor(double v, TitleMeta meta) {
      final pos = v.round();
      if (pos < 0 || pos >= n) return const SizedBox.shrink();
      final i = order[pos];
      if (i % every != 0 && !labelled(i)) return const SizedBox.shrink();
      final d = days[i].date;
      final bold = showLow && i == lowIndex;
      final style = ZType.caption.copyWith(
        color: c.text,
        fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
      );
      // English one-letter weekdays (S, T) are ambiguous: short names there.
      final day = DateTime(d.year, d.month, d.day);
      final weekday = lang == 'ar'
          ? DateFormat.EEEEE(lang).format(day)
          : DateFormat.E(lang).format(day);
      return SideTitleWidget(
        meta: meta,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(digits.render('${d.day}'), style: style),
            Text(weekday, style: style.copyWith(color: c.textMuted)),
          ],
        ),
      );
    }

    // A value label wider than its bar would sit on the taller neighbours:
    // lift it with blank lines until it clears them (T-435).
    final lineHeight = scale.scale(
      (ZType.caption.fontSize ?? 12) * (ZType.caption.height ?? 1.3),
    );
    return LayoutBuilder(
      builder: (context, box) {
        int lift(int pos, String text, FontWeight w) {
          final tp = TextPainter(
            text: TextSpan(
              text: text,
              style: ZType.caption.copyWith(fontWeight: w),
            ),
            textDirection: Directionality.of(context),
            textScaler: scale,
          )..layout();
          return forecastLabelLiftLines(
            heights: [for (final i in order) height(days[i])],
            pos: pos,
            labelWidth: tp.width,
            width: box.maxWidth,
            maxMinor: maxMinor,
            lineHeight: lineHeight,
          );
        }

        return SizedBox(
          height: 200 + labelHeight,
          child: Stack(
            children: [
              ExcludeSemantics(
                child: BarChart(
                  BarChartData(
                    maxY: maxMinor * 1.25,
                    minY: 0,
                    alignment: BarChartAlignment.spaceAround,
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    barTouchData: BarTouchData(
                      enabled: false,
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipColor: (_) => Colors.transparent,
                        tooltipPadding: EdgeInsets.zero,
                        tooltipMargin: 2,
                        fitInsideHorizontally: true,
                        getTooltipItem: (group, gi, rod, ri) {
                          final i = order[group.x];
                          final bold = showLow && i == lowIndex;
                          final text = l.commonCurrencyApproxChip(
                            money(days[i]),
                          );
                          return BarTooltipItem(
                            text +
                                '\n' *
                                    lift(
                                      group.x,
                                      text,
                                      bold ? FontWeight.w800 : FontWeight.w600,
                                    ),
                            ZType.caption.copyWith(
                              color: c.text,
                              fontWeight: bold
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                            ),
                          );
                        },
                      ),
                    ),
                    titlesData: FlTitlesData(
                      leftTitles: const AxisTitles(),
                      rightTitles: const AxisTitles(),
                      topTitles: const AxisTitles(),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: labelHeight,
                          getTitlesWidget: titleFor,
                        ),
                      ),
                    ),
                    barGroups: groups,
                  ),
                ),
              ),
              // One tappable, readable slot per day (the bars stay decorative).
              Positioned.fill(
                bottom: labelHeight,
                child: Row(
                  children: [
                    for (var pos = 0; pos < n; pos++)
                      Expanded(
                        child: Semantics(
                          button: true,
                          selected: order[pos] == selected,
                          label: a11yAmounts(
                            l,
                            order[pos] == lowIndex && showLow
                                ? l.insightsForecastBarLowA11y(
                                    forecastDayName(
                                      days[order[pos]].date,
                                      lang,
                                      digits,
                                    ),
                                    money(days[order[pos]]),
                                  )
                                : l.insightsForecastBarA11y(
                                    forecastDayName(
                                      days[order[pos]].date,
                                      lang,
                                      digits,
                                    ),
                                    money(days[order[pos]]),
                                  ),
                          ),
                          excludeSemantics: true,
                          onTap: () => onSelect(order[pos]),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => onSelect(order[pos]),
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
