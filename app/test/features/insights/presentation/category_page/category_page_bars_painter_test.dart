// T-430: the budget label never sits on a bar's value label.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/features/insights/presentation/category_page/category_page_bars.dart';

void main() {
  const label = Size(60, 14);
  double top(List<Rect> values) => CategoryPageBarsPainter.budgetLabelTop(
    lineY: 100,
    dx: 200,
    label: label,
    valueRects: values,
    chartHeight: 200,
  );

  test('free space above the line: the label sits above it', () {
    expect(top(const []), 100 - 14 - 3);
  });

  test('a value label above the line: the label moves below it', () {
    final y = top([const Rect.fromLTWH(210, 80, 40, 14)]);
    expect(y, 103);
  });

  test('values above and below: the label goes to the top edge', () {
    final y = top([
      const Rect.fromLTWH(210, 80, 40, 14),
      const Rect.fromLTWH(210, 104, 40, 14),
    ]);
    expect(y, 0);
  });
}
