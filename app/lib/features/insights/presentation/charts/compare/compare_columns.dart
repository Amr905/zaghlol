// T-420 (charts-plus C-42, UX §1.3): the paired columns. Each group is one
// 48 dp+ button holding a painted pair (earlier period at the start edge,
// the shown period at the end edge) and a two-line label. The ghost bar is an
// empty dashed outline; a zero side is a 2 dp stub. Bar heights are scaled
// from integer minor units inside the painter, the only doubles here. No
// apricot, no shadows (True Black safe).

import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import '../../../../../core/theme/z_tokens.dart';
import '../../v2/pace_chart.dart' show paceLineColor;

/// What one group draws and says.
final class CompareColumn {
  const CompareColumn({
    required this.id,
    required this.label,
    required this.a11y,
    required this.now,
    required this.then,
  });

  /// The group id (null = Other, '' = uncategorised).
  final String? id;
  final String label;
  final String a11y;
  final int now;
  final int then;
}

const double compareGroupMinWidth = ZSpacing.minTarget;
const double comparePlotHeight = 160;
const double _barMax = 22;
const double _barGap = 4;
const double _stub = 2;

/// How many groups fit [plotWidth] (UX-D-28): at most 6, each >= 48 dp.
int compareMaxGroups(double plotWidth) {
  final n = (plotWidth / compareGroupMinWidth).floor();
  return math.max(1, math.min(6, n));
}

class CompareColumns extends StatelessWidget {
  const CompareColumns({
    super.key,
    required this.columns,
    required this.selected,
    required this.onTap,
  });

  final List<CompareColumn> columns;
  final int? selected;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final c = ZColors.of(context);
    var maxMinor = 1;
    for (final g in columns) {
      maxMinor = math.max(maxMinor, math.max(g.now, g.then));
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < columns.length; i++)
          Expanded(
            child: Semantics(
              button: true,
              selected: i == selected,
              label: columns[i].a11y,
              excludeSemantics: true,
              onTap: () => onTap(i),
              child: GestureDetector(
                key: Key('compare-group-$i'),
                behavior: HitTestBehavior.opaque,
                onTap: () => onTap(i),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: compareGroupMinWidth,
                    minHeight: ZSpacing.minTarget,
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        height: comparePlotHeight,
                        width: double.infinity,
                        child: CustomPaint(
                          painter: _PairPainter(
                            now: columns[i].now,
                            then: columns[i].then,
                            maxMinor: maxMinor,
                            selected: i == selected,
                            rtl: rtl,
                            nowColor: paceLineColor(c),
                            ghostColor: c.textMuted,
                            selectedColor: c.primaryContainer,
                            baselineColor: c.outline,
                          ),
                        ),
                      ),
                      const SizedBox(height: ZSpacing.xs),
                      Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: 2,
                        ),
                        child: CompareAxisLabel(
                          text: columns[i].label,
                          style: ZType.caption.copyWith(color: c.textMuted),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A dashed rounded outline: dash 4, gap 3.
void paintDashedRRect(Canvas canvas, RRect rr, Paint paint) {
  final path = Path()..addRRect(rr);
  for (final PathMetric m in path.computeMetrics()) {
    var d = 0.0;
    while (d < m.length) {
      canvas.drawPath(m.extractPath(d, math.min(d + 4, m.length)), paint);
      d += 7;
    }
  }
}

class _PairPainter extends CustomPainter {
  _PairPainter({
    required this.now,
    required this.then,
    required this.maxMinor,
    required this.selected,
    required this.rtl,
    required this.nowColor,
    required this.ghostColor,
    required this.selectedColor,
    required this.baselineColor,
  });

  final int now;
  final int then;
  final int maxMinor;
  final bool selected;
  final bool rtl;
  final Color nowColor;
  final Color ghostColor;
  final Color selectedColor;
  final Color baselineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final barW = math.min(_barMax, w * 0.36);
    final pairW = 2 * barW + _barGap;
    final left0 = (w - pairW) / 2;
    // The earlier bar sits at the start edge, the shown one at the end edge.
    final thenX = rtl ? left0 + barW + _barGap : left0;
    final nowX = rtl ? left0 : left0 + barW + _barGap;
    final base = h - 1;

    if (selected) {
      final colW = math.min(w, pairW + 2 * ZSpacing.md);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH((w - colW) / 2, 0, colW, h),
          const Radius.circular(ZRadius.md),
        ),
        Paint()..color = selectedColor,
      );
    }
    canvas.drawLine(
      Offset(0, base + 0.5),
      Offset(w, base + 0.5),
      Paint()
        ..color = baselineColor
        ..strokeWidth = 1,
    );

    double heightOf(int minor) =>
        minor <= 0 ? _stub : math.max(_stub, minor / maxMinor * (base - 2));

    final ghost = Paint()
      ..color = ghostColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final hThen = heightOf(then);
    if (then <= 0) {
      paintDashedRRect(
        canvas,
        RRect.fromRectAndRadius(
          Rect.fromLTWH(thenX, base - _stub, barW, _stub),
          const Radius.circular(1),
        ),
        ghost,
      );
    } else {
      paintDashedRRect(
        canvas,
        RRect.fromRectAndCorners(
          Rect.fromLTWH(thenX + 0.75, base - hThen, barW - 1.5, hThen - 0.75),
          topLeft: const Radius.circular(6),
          topRight: const Radius.circular(6),
        ),
        ghost,
      );
    }
    final hNow = heightOf(now);
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(nowX, base - hNow, barW, hNow),
        topLeft: const Radius.circular(6),
        topRight: const Radius.circular(6),
      ),
      Paint()..color = nowColor,
    );
  }

  @override
  bool shouldRepaint(_PairPainter o) =>
      o.now != now ||
      o.then != then ||
      o.maxMinor != maxMinor ||
      o.selected != selected ||
      o.rtl != rtl ||
      o.nowColor != nowColor ||
      o.ghostColor != ghostColor ||
      o.selectedColor != selectedColor ||
      o.baselineColor != baselineColor;
}

/// The legend swatch of the compared period: an empty dashed square.
class DashedSwatch extends StatelessWidget {
  const DashedSwatch({super.key, required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: const Size(12, 12), painter: _SwatchPainter(color));
}

class _SwatchPainter extends CustomPainter {
  _SwatchPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    paintDashedRRect(
      canvas,
      RRect.fromRectAndRadius(
        (Offset.zero & size).deflate(0.75),
        const Radius.circular(3),
      ),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_SwatchPainter o) => o.color != color;
}

/// The axis label under a group: wraps only at word boundaries, at most two
/// lines; a word wider than the column (or text past line two) ends in an
/// ellipsis instead of breaking inside the word.
class CompareAxisLabel extends StatelessWidget {
  const CompareAxisLabel({super.key, required this.text, required this.style});
  final String text;
  final TextStyle style;

  static List<String> lines(
    String text,
    TextStyle style,
    double width,
    TextDirection dir,
    TextScaler scaler,
  ) {
    double measure(String s) {
      final tp = TextPainter(
        text: TextSpan(text: s, style: style),
        textDirection: dir,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final w = tp.width;
      tp.dispose();
      return w;
    }

    final words = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final out = <String>[];
    var cur = '';
    final rest = words.toList();
    for (var i = 0; i < rest.length; i++) {
      final cand = cur.isEmpty ? rest[i] : '$cur ${rest[i]}';
      if (cur.isEmpty || measure(cand) <= width) {
        cur = cand;
      } else {
        out.add(cur);
        // The second line takes everything left; it ellipsizes if too long.
        cur = rest.sublist(i).join(' ');
        break;
      }
    }
    if (cur.isNotEmpty) out.add(cur);
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final dir = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, cons) {
        final ls = lines(text, style, cons.maxWidth, dir, scaler);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final line in ls)
              SizedBox(
                width: double.infinity,
                child: Text(
                  line,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: style,
                ),
              ),
          ],
        );
      },
    );
  }
}
