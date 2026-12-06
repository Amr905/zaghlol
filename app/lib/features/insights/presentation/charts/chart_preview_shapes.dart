// T-416 (C-45): the fixed "what this chart will look like" drawing shown in a
// chart's not-enough-data state. Const data, drawn once, never animated,
// mirrored in RTL, decorative (excluded from semantics).

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/z_tokens.dart';
import '../../domain/chart_models.dart';

enum ChartPreviewShape { columns, ring, rows, line, grid }

/// UX §4.3: the shape of each chart.
const Map<ChartId, ChartPreviewShape> chartPreviewShapeOf = {
  ChartId.cashFlow: ChartPreviewShape.columns,
  ChartId.monthVsAverage: ChartPreviewShape.columns,
  ChartId.installmentTimeline: ChartPreviewShape.columns,
  ChartId.categoryDonut: ChartPreviewShape.ring,
  ChartId.fiftyThirtyTwenty: ChartPreviewShape.ring,
  ChartId.topMerchants: ChartPreviewShape.rows,
  ChartId.subscriptionsAnnual: ChartPreviewShape.rows,
  ChartId.cardsSplit: ChartPreviewShape.rows,
  ChartId.burnCurve: ChartPreviewShape.line,
  ChartId.netWorth: ChartPreviewShape.line,
  ChartId.personalInflation: ChartPreviewShape.line,
  ChartId.dayHourPattern: ChartPreviewShape.grid,
};

const List<double> kPreviewColumns = [0.45, 0.70, 0.55, 0.90, 0.60, 0.80];
const List<int> kPreviewRingBp = [4500, 3000, 2500];
const List<double> kPreviewRows = [1.0, 0.78, 0.56, 0.38];
const List<(double, double)> kPreviewLine = [
  (0, .75),
  (.2, .62),
  (.4, .66),
  (.6, .45),
  (.8, .38),
  (1, .2),
];
const List<double> kPreviewGridTints = [
  .25, .5, .25, .75, .5, 1, .25, //
  .5, .75, 1, .5, .25, .75, .5, //
  1, .25, .5, .75, .25, .5, 1, //
  .25, .75, .5, 1, .5, .25, .75,
];

/// The 80 dp preview. Static: no controller, no ticker.
class ChartPreviewShapeView extends StatelessWidget {
  const ChartPreviewShapeView({super.key, required this.shape});
  final ChartPreviewShape shape;

  @override
  Widget build(BuildContext context) {
    final c = ZColors.of(context);
    final dark = c.brightness == Brightness.dark;
    return ExcludeSemantics(
      child: SizedBox(
        height: 80,
        width: double.infinity,
        child: CustomPaint(
          painter: _PreviewPainter(
            shape: shape,
            fill: dark
                ? c.surfaceAlt
                : c.primaryContainer.withValues(alpha: .7),
            stroke: (dark ? c.brandMint : c.primary).withValues(alpha: .35),
            rtl: Directionality.of(context) == TextDirection.rtl,
          ),
        ),
      ),
    );
  }
}

class _PreviewPainter extends CustomPainter {
  const _PreviewPainter({
    required this.shape,
    required this.fill,
    required this.stroke,
    required this.rtl,
  });
  final ChartPreviewShape shape;
  final Color fill;
  final Color stroke;
  final bool rtl;

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;

  void _dotted(Canvas canvas, Path path, Paint paint) {
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, math.min(d + 2, m.length)), paint);
        d += 9; // 2 on, 7 off
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (rtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    final fillP = Paint()..color = fill;
    final strokeP = Paint()
      ..color = stroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    final w = size.width, h = size.height;
    switch (shape) {
      case ChartPreviewShape.columns:
        final n = kPreviewColumns.length;
        final cw = math.min(32.0, w / (n * 2));
        final gap = (w - cw * n) / (n + 1);
        for (var i = 0; i < n; i++) {
          final ch = h * kPreviewColumns[i];
          final r = RRect.fromRectAndRadius(
            Rect.fromLTWH(gap + i * (cw + gap), h - ch, cw, ch),
            const Radius.circular(ZRadius.sm),
          );
          canvas.drawRRect(r, fillP);
          _dotted(canvas, Path()..addRRect(r), strokeP);
        }
      case ChartPreviewShape.ring:
        final d = math.min(w, h);
        final rect = Rect.fromCenter(
          center: Offset(w / 2, h / 2),
          width: d - 8,
          height: d - 8,
        );
        final thick = Paint()
          ..color = fill
          ..style = PaintingStyle.stroke
          ..strokeWidth = 14;
        var start = -math.pi / 2;
        for (var i = 0; i < kPreviewRingBp.length; i++) {
          final sweep = 2 * math.pi * kPreviewRingBp[i] / 10000;
          canvas.drawArc(rect, start + .04, sweep - .08, false, thick);
          start += sweep;
        }
        _dotted(canvas, Path()..addOval(rect.inflate(7)), strokeP);
        _dotted(canvas, Path()..addOval(rect.deflate(7)), strokeP);
      case ChartPreviewShape.rows:
        final n = kPreviewRows.length;
        final rh = h / (n * 1.6);
        final gap = (h - rh * n) / (n - 1);
        for (var i = 0; i < n; i++) {
          final r = RRect.fromRectAndRadius(
            Rect.fromLTWH(0, i * (rh + gap), w * kPreviewRows[i], rh),
            const Radius.circular(ZRadius.sm),
          );
          canvas.drawRRect(r, fillP);
          _dotted(canvas, Path()..addRRect(r), strokeP);
        }
      case ChartPreviewShape.line:
        final line = Path();
        for (var i = 0; i < kPreviewLine.length; i++) {
          final p = Offset(kPreviewLine[i].$1 * w, kPreviewLine[i].$2 * h);
          i == 0 ? line.moveTo(p.dx, p.dy) : line.lineTo(p.dx, p.dy);
        }
        final area = Path.from(line)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close();
        canvas.drawPath(area, fillP);
        _dotted(canvas, line, strokeP);
      case ChartPreviewShape.grid:
        const cols = 7, rowsN = 4;
        final cw = w / cols, ch = h / rowsN;
        for (var i = 0; i < cols * rowsN; i++) {
          final r = RRect.fromRectAndRadius(
            Rect.fromLTWH(
              (i % cols) * cw + 2,
              (i ~/ cols) * ch + 2,
              cw - 4,
              ch - 4,
            ),
            const Radius.circular(ZRadius.sm),
          );
          canvas.drawRRect(
            r,
            Paint()
              ..color = fill.withValues(alpha: fill.a * kPreviewGridTints[i]),
          );
          _dotted(canvas, Path()..addRRect(r), strokeP);
        }
    }
  }
}
