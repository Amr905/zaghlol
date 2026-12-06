// M11-4 fix: every ZSegmentedControl segment exposes a tap action to the
// semantics tree (excludeSemantics drops the InkWell's own action).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/theme/app_theme.dart';
import 'package:zaghlol/core/ui/z_segmented.dart';

void main() {
  testWidgets('each segment has a tap action; activating it selects', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var selected = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: ZaghlolTheme.light,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => ZSegmentedControl<int>(
              segments: const [
                ZSegment(value: 0, label: 'A'),
                ZSegment(value: 1, label: 'B'),
                ZSegment(value: 2, label: 'C'),
              ],
              selected: selected,
              onChanged: (v) => setState(() => selected = v),
            ),
          ),
        ),
      ),
    );
    for (final label in ['A', 'B', 'C']) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(label)),
        matchesSemantics(
          label: label,
          isButton: true,
          hasSelectedState: true,
          isSelected: label == 'A',
          hasTapAction: true,
        ),
      );
    }
    tester.semantics.tap(find.semantics.byLabel('C'));
    await tester.pump();
    expect(selected, 2);
    tester.semantics.tap(find.semantics.byLabel('B'));
    await tester.pump();
    expect(selected, 1);
    handle.dispose();
  });
}
