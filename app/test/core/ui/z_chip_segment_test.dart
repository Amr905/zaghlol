// T-378: the segmented choice look (account review mockup): selected is the
// primary fill (light green #0F7A55 / white text; True Black white / black),
// unselected the mint container; radius 12; 48dp target.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/theme/app_theme.dart';
import 'package:zaghlol/core/ui/z_chip.dart';

Future<void> _pump(WidgetTester t, {required bool dark}) => t.pumpWidget(
  MaterialApp(
    theme: dark ? ZaghlolTheme.dark : ZaghlolTheme.light,
    home: Scaffold(
      body: Row(
        children: [
          Expanded(
            child: ZChip(
              key: const ValueKey('on'),
              label: 'Debit',
              selected: true,
              style: ZChipStyle.segment,
              onTap: () {},
            ),
          ),
          Expanded(
            child: ZChip(
              key: const ValueKey('off'),
              label: 'Credit',
              style: ZChipStyle.segment,
              onTap: () {},
            ),
          ),
        ],
      ),
    ),
  ),
);

BoxDecoration _fill(WidgetTester t, String key) =>
    t
            .widget<Ink>(
              find.descendant(
                of: find.byKey(ValueKey(key)),
                matching: find.byType(Ink),
              ),
            )
            .decoration!
        as BoxDecoration;

Text _text(WidgetTester t, String key) => t.widget<Text>(
  find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(Text)),
);

void main() {
  testWidgets('light: dark green selected, mint unselected, radius 12', (
    t,
  ) async {
    await _pump(t, dark: false);
    expect(_fill(t, 'on').color, const Color(0xFF0F7A55));
    expect(_text(t, 'on').style!.color, const Color(0xFFFFFFFF));
    expect(_text(t, 'on').style!.fontWeight, FontWeight.w700);
    expect(_fill(t, 'off').color, const Color(0xFFD7F3E5));
    expect(_text(t, 'off').style!.color, const Color(0xFF0F2A20));
    expect(_fill(t, 'on').borderRadius, BorderRadius.circular(12));
    // Equal width, 48dp target.
    final on = t.getSize(find.byKey(const ValueKey('on')));
    final off = t.getSize(find.byKey(const ValueKey('off')));
    expect(on.width, off.width);
    expect(on.height, greaterThanOrEqualTo(48));
  });

  testWidgets('True Black: white selected with black text', (t) async {
    await _pump(t, dark: true);
    expect(_fill(t, 'on').color, const Color(0xFFFFFFFF));
    expect(_text(t, 'on').style!.color, const Color(0xFF000000));
  });

  testWidgets('announces selected state', (t) async {
    final handle = t.ensureSemantics();
    await _pump(t, dark: false);
    expect(find.bySemanticsLabel('Debit'), findsOneWidget);
    expect(
      t.getSemantics(find.bySemanticsLabel('Debit')),
      matchesSemantics(
        label: 'Debit',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasSelectedState: true,
        isSelected: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });
}
