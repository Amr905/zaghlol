// T-418 (UX 2.4, FR-CHT-16): the six periods of S-29 with today's budget as
// a dashed ink line. Slots before the first data month stay (stable layout)
// but draw no bar and a muted dash. Bars run from the start edge; the budget
// label sits at the end edge above the line. Ink, not apricot, for 3:1.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/z_tokens.dart';
import '../../domain/category_page_models.dart';

class CategoryPageBarsPainter extends CustomPainter {
  CategoryPageBarsPainter({
    required this.bars,
    required this.budgetMinor,
    required this.budgetLabel,
    required this.colors,
    required this.barColor,
    required this.textDirection,
    required this.textScale,
    required this.valueLabel,
    required this.periodLabel,
  });

  final List<CategoryPageBar> bars;

  /// Null: no line (no budget, or not a cycle period).
  final int? budgetMinor;
  final String? budgetLabel;
  final ZColors colors;
  final Color barColor;
  final TextDirection textDirection;
  final TextScaler textScale;
  final String Function(int) valueLabel;
  final String Function(CategoryPageBar) periodLabel;

  TextPainter _text(
    String s,
    Color color,
    double maxWidth, {
    bool bold = false,
  }) => TextPainter(
    text: TextSpan(
      text: s,
      style: ZType.caption.copyWith(
        color: color,
        fontWeight: bold ? FontWeight.w700 : null,
      ),
    ),
    textDirection: textDirection,
    textScaler: textScale,
    maxLines: 1,
    ellipsis: '…',
  )..layout(maxWidth: maxWidth);

  @override
  void paint(Canvas canvas, Size size) {
    if (bars.isEmpty) return;
    final rtl = textDirection == TextDirection.rtl;
    final slot = size.width / bars.length;
    final bw = math.min(26.0, slot * .6);
    const top = 34.0;
    final bottom = size.height - 22;
    var hi = budgetMinor ?? 1;
    for (final b in bars) {
      hi = math.max(hi, b.minor);
    }
    double yOf(int minor) => bottom - (bottom - top) * minor / math.max(hi, 1);

    final valueRects = <Rect>[];
    for (var i = 0; i < bars.length; i++) {
      final b = bars[i];
      final last = i == bars.length - 1;
      final cx = slot * (rtl ? bars.length - 1 - i : i) + slot / 2;
      final m = _text(
        periodLabel(b),
        last ? colors.text : colors.textMuted,
        slot,
        bold: last,
      );
      m.paint(canvas, Offset(cx - m.width / 2, size.height - m.height));
      if (!b.hasData) {
        final dash = _text('–', colors.textMuted, slot);
        dash.paint(canvas, Offset(cx - dash.width / 2, bottom - dash.height));
        continue;
      }
      final y = yOf(b.minor);
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTRB(cx - bw / 2, y, cx + bw / 2, math.max(bottom, y + 2)),
        const Radius.circular(5),
      );
      if (b.inProgress) {
        canvas.drawRRect(
          rect,
          Paint()..color = barColor.withValues(alpha: .25),
        );
        canvas.drawRRect(
          rect,
          Paint()
            ..color = barColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      } else {
        canvas.drawRRect(
          rect,
          Paint()..color = barColor.withValues(alpha: last ? 1 : .45),
        );
      }
      final v = _text(valueLabel(b.minor), colors.text, slot, bold: last);
      final vOffset = Offset(cx - v.width / 2, y - v.height - 2);
      v.paint(canvas, vOffset);
      valueRects.add(vOffset & v.size);
    }

    final line = budgetMinor;
    if (line != null) {
      final y = yOf(line);
      final paint = Paint()
        ..color = colors.text
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      // Dash 5, gap 4, from the start edge.
      for (var x = 0.0; x < size.width; x += 9) {
        final from = rtl ? size.width - x : x;
        final to = rtl
            ? math.max(0.0, size.width - x - 5)
            : math.min(size.width, x + 5);
        canvas.drawLine(Offset(from, y), Offset(to, y), paint);
      }
      final label = budgetLabel;
      if (label != null) {
        final t = _text(label, colors.text, size.width, bold: true);
        final dx = rtl ? 0.0 : size.width - t.width;
        final dy = budgetLabelTop(
          lineY: y,
          dx: dx,
          label: t.size,
          valueRects: valueRects,
          chartHeight: size.height,
        );
        t.paint(canvas, Offset(dx, dy));
      }
    }
  }

  /// T-430: where the budget label goes so it never covers a bar's value:
  /// above the line, else below it, else the top edge of the chart.
  @visibleForTesting
  static double budgetLabelTop({
    required double lineY,
    required double dx,
    required Size label,
    required List<Rect> valueRects,
    required double chartHeight,
  }) {
    final candidates = [lineY - label.height - 3, lineY + 3, 0.0];
    for (final c in candidates) {
      final r = Offset(dx, c) & label;
      if (c >= 0 &&
          c + label.height <= chartHeight &&
          !valueRects.any((v) => v.overlaps(r))) {
        return c;
      }
    }
    return candidates.last;
  }

  @override
  bool shouldRepaint(CategoryPageBarsPainter old) =>
      old.bars != bars ||
      old.budgetMinor != budgetMinor ||
      old.budgetLabel != budgetLabel ||
      old.colors != colors ||
      old.textDirection != textDirection ||
      old.textScale != textScale;
}
