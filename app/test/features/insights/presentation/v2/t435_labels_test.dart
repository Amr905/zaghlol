// T-435: label collisions on the forecast bars and the saved-months chart.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/features/forecast/presentation/forecast_bars.dart';
import 'package:zaghlol/features/insights/presentation/v2/saved_months_chart.dart';

void main() {
  for (final rtl in [true, false]) {
    group(rtl ? 'rtl' : 'ltr', () {
      test('average label avoids the value label on its side', () {
        const label = Size(60, 14);
        // A value label of the first month sits where the start-side label
        // would go (above the line).
        final startX = rtl ? 400 - 4 - 60.0 : 4.0;
        final taken = [Rect.fromLTWH(startX, 80, 50, 14)];
        final o = averageLabelOffset(
          taken: taken,
          label: label,
          width: 400,
          lineY: 96,
          rtl: rtl,
        );
        final r = Rect.fromLTWH(o.dx, o.dy, 60, 14);
        expect(taken.any((t) => t.overlaps(r)), isFalse);
      });

      test('forecast low label is lifted over taller neighbours', () {
        // Rising bars; the lowest is at one end.
        final heights = [for (var i = 0; i < 20; i++) 100.0 + i * 5];
        final lines = forecastLabelLiftLines(
          heights: rtl ? heights.reversed.toList() : heights,
          pos: rtl ? 19 : 0,
          labelWidth: 90,
          width: 360,
          maxMinor: 195,
          lineHeight: 14,
        );
        expect(lines, greaterThan(0));
        // The tallest bar needs no lift.
        expect(
          forecastLabelLiftLines(
            heights: rtl ? heights.reversed.toList() : heights,
            pos: rtl ? 0 : 19,
            labelWidth: 90,
            width: 360,
            maxMinor: 195,
            lineHeight: 14,
          ),
          0,
        );
      });
    });
  }
}
