// T-304: every bird tap vibrates and shows the next one-off reaction.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations.dart';
import 'package:zaghlol/core/theme/app_theme.dart';
import 'package:zaghlol/core/ui/z_haptics.dart';
import 'package:zaghlol/features/mascot/presentation/mascot_moments.dart';
import 'package:zaghlol/features/mascot/presentation/rive_mascot.dart';
import 'package:zaghlol/features/mascot/presentation/zaghlol_avatar.dart';
import 'package:zaghlol/features/mascot/presentation/zaghlol_mascot.dart';

class _FakeHandle implements RiveMascotHandle {
  final applied = <(ZaghlolMoment, bool)>[];
  @override
  final Widget widget = const SizedBox(width: 10, height: 10);
  @override
  void apply(ZaghlolMoment moment, bool talk, {bool replay = false}) =>
      applied.add((moment, replay));
  @override
  void dispose() {}
}

void main() {
  testWidgets('5 quick taps: 5 haptics, 5 different reactions, then the '
      'screen moment returns, one handle', (tester) async {
    var plays = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      ZHaptics.channel,
      (call) async {
        if (call.method == 'play') plays++;
        return true;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        ZHaptics.channel,
        null,
      ),
    );
    ZHaptics.reduceMotion = false;
    var loads = 0;
    final handle = _FakeHandle();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          zaghlolRivePresentProvider.overrideWith((ref) async => true),
          riveMascotLoaderProvider.overrideWithValue(() async {
            loads++;
            return handle;
          }),
        ],
        child: MaterialApp(
          theme: ZaghlolTheme.light,
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const Scaffold(
            body: Center(
              child: ZaghlolTapBubble(
                message: 'm',
                moment: ZaghlolMoment.tourGuide,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    handle.applied.clear();

    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byType(ZaghlolTapBubble));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(plays, 5);
    final moments = handle.applied.map((a) => a.$1).toList();
    expect(moments, kBirdTapReactions);
    for (var i = 1; i < moments.length; i++) {
      expect(moments[i], isNot(moments[i - 1]));
    }
    expect(handle.applied.every((a) => a.$2), isTrue);

    await tester.pump(const Duration(seconds: 2));
    expect(handle.applied.last.$1, ZaghlolMoment.tourGuide);
    expect(loads, 1);
  });
}
