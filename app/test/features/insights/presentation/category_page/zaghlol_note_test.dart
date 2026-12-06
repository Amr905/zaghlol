// T-418: C-43 Zaghlol note: text, optional 40 dp still avatar, optional one
// button; ar + en, light + dark; the avatar never blocks the button.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/ui/zaghlol_note.dart';
import 'package:zaghlol/features/mascot/presentation/zaghlol_avatar.dart';

import 'category_page_test_support.dart';

Future<void> _pump(
  WidgetTester tester,
  ZaghlolNote note, {
  Locale locale = const Locale('ar', 'EG'),
  bool dark = false,
  double scale = 1.0,
}) async {
  await tester.binding.setSurfaceSize(const Size(360, 600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    harness(
      note,
      locale: locale,
      dark: dark,
      scale: scale,
      overrides: chartOverrides(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final locale in const [Locale('ar', 'EG'), Locale('en')]) {
    for (final dark in [false, true]) {
      final name = '${locale.languageCode} ${dark ? 'dark' : 'light'}';
      testWidgets('text only: no avatar, no button ($name)', (tester) async {
        await _pump(
          tester,
          const ZaghlolNote(text: 'hello'),
          locale: locale,
          dark: dark,
        );
        expect(find.text('hello'), findsOneWidget);
        expect(find.byType(ZaghlolAvatar), findsNothing);
        expect(find.byKey(const Key('zaghlol-note-button')), findsNothing);
      });

      testWidgets('avatar is 40 dp and the button is 48 dp ($name)', (
        tester,
      ) async {
        var taps = 0;
        await _pump(
          tester,
          ZaghlolNote(
            text: 'hello',
            showAvatar: true,
            buttonLabel: 'go',
            onButton: () => taps++,
          ),
          locale: locale,
          dark: dark,
          scale: 1.3,
        );
        expect(
          tester.getSize(find.byKey(const ValueKey('zaghlol-avatar'))).width,
          40,
        );
        final button = find.byKey(const Key('zaghlol-note-button'));
        expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
        await tester.tap(button);
        expect(taps, 1);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
