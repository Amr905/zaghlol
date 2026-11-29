import 'dart:async';
// UI-fix30: haptics fire through ZHaptics only, and can be switched off.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/ui/shell/app_shell.dart';
import 'package:zaghlol/core/ui/z_button.dart';
import 'package:zaghlol/core/ui/z_chip.dart';
import 'package:zaghlol/core/ui/z_currency_switcher.dart';
import 'package:zaghlol/core/ui/z_segmented.dart';
import 'package:zaghlol/core/ui/z_haptics.dart';

import '../../features/budget/presentation/budget_test_support.dart';

void main() {
  final nativeCalls = <MethodCall>[];
  final roles = <ZUiHaptic>[];
  const ids = {
    'tap': ZUiHaptic.tap,
    'selection': ZUiHaptic.selection,
    'toggleOn': ZUiHaptic.toggleOn,
    'toggleOff': ZUiHaptic.toggleOff,
    'confirm': ZUiHaptic.confirm,
    'warning': ZUiHaptic.warning,
    'error': ZUiHaptic.error,
    'longPress': ZUiHaptic.longPress,
  };

  // Roles are recovered from the beats sent over the channel.
  ZUiHaptic? roleOf(MethodCall c) {
    final hits = (c.arguments as Map)['hits'] as List;
    ZUiHaptic? hit;
    for (final e in ids.values) {
      final exp = [
        for (final h in ZHaptics.uiHits(e))
          [h.atMs, h.strength.index, h.intensityPct],
      ];
      if (exp.toString() == hits.toString()) {
        // tick/click share a row with toggle/selection; first match wins.
        hit ??= e;
      }
    }
    return hit;
  }

  setUp(() {
    nativeCalls.clear();
    roles.clear();
    ZHaptics.enabled = true;
    ZHaptics.reduceMotion = false;
    ZHaptics.resetDebounce();
    ZHaptics.clock = DateTime.now;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ZHaptics.channel, (c) async {
          nativeCalls.add(c);
          final r = roleOf(c);
          if (r != null) roles.add(r);
          return true;
        });
  });
  tearDown(() {
    ZHaptics.enabled = true;
    ZHaptics.clock = DateTime.now;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ZHaptics.channel, null);
  });

  test('old helpers route through the roles; disabled is silent', () async {
    ZHaptics.selection();
    await pumpEventQueue();
    ZHaptics.clock = () => DateTime(2030, 1, 1, 0, 0, 1);
    ZHaptics.light();
    ZHaptics.fire(ZHaptic.none);
    await pumpEventQueue();
    expect(roles, [ZUiHaptic.selection, ZUiHaptic.tap]);
    roles.clear();
    ZHaptics.enabled = false;
    ZHaptics.medium();
    await pumpEventQueue();
    expect(roles, isEmpty);
  });

  test('each role maps to its beats', () async {
    var t = DateTime(2030);
    ZHaptics.clock = () => t;
    for (final r in ZUiHaptic.values) {
      t = t.add(const Duration(seconds: 1));
      await ZHaptics.ui(r);
      final sent = (nativeCalls.last.arguments as Map)['hits'] as List;
      final expected = [
        for (final h in ZHaptics.uiHits(r))
          [h.atMs, h.strength.index, h.intensityPct],
      ];
      expect(sent, expected, reason: r.name);
      expect([
        for (final h in ZHaptics.uiHits(r)) h.intensityPct,
      ], everyElement(greaterThanOrEqualTo(70)));
    }
    expect(
      ZHaptics.uiHits(ZUiHaptic.confirm),
      ZHaptics.hits(ZHapticPattern.saved),
    );
    expect(
      ZHaptics.uiHits(ZUiHaptic.error),
      ZHaptics.hits(ZHapticPattern.oops),
    );
    expect(
      ZHaptics.uiHits(ZUiHaptic.toggleOn).first.strength,
      isNot(ZHaptics.uiHits(ZUiHaptic.toggleOff).first.strength),
    );
  });

  test(
    'same role within 80 ms plays once; other roles and later plays do',
    () async {
      var t = DateTime(2030);
      ZHaptics.clock = () => t;
      await ZHaptics.ui(ZUiHaptic.tap);
      t = t.add(const Duration(milliseconds: 40));
      await ZHaptics.ui(ZUiHaptic.tap);
      await ZHaptics.ui(ZUiHaptic.selection);
      expect(roles, [ZUiHaptic.tap, ZUiHaptic.selection]);
      t = t.add(const Duration(milliseconds: 90));
      await ZHaptics.ui(ZUiHaptic.tap);
      expect(roles.length, 3);
    },
  );

  test('confirm and the saved pattern do not stack', () async {
    await ZHaptics.ui(ZUiHaptic.confirm);
    await ZHaptics.play(ZHapticPattern.saved, reduceMotion: false);
    expect(nativeCalls, hasLength(1));
  });

  test('setting off is silent; reduce motion is still felt', () async {
    ZHaptics.enabled = false;
    await ZHaptics.ui(ZUiHaptic.error);
    expect(nativeCalls, isEmpty);
    ZHaptics.enabled = true;
    ZHaptics.reduceMotion = true;
    await ZHaptics.ui(ZUiHaptic.error);
    expect(nativeCalls, hasLength(1));
    ZHaptics.reduceMotion = false;
  });

  test('onToggle: on and off play different roles', () async {
    var t = DateTime(2030);
    ZHaptics.clock = () => t;
    final f = ZHaptics.onToggle((_) {})!;
    f(true);
    await pumpEventQueue();
    t = t.add(const Duration(seconds: 1));
    f(false);
    await pumpEventQueue();
    expect(roles, [ZUiHaptic.toggleOn, ZUiHaptic.toggleOff]);
  });

  testWidgets(
    'ZButton: tap once, destructive warns, save confirms, disabled silent',
    (tester) async {
      await tester.pumpWidget(
        harness(
          Column(
            children: [
              ZButton(label: 'a', onPressed: () {}),
              ZButton(
                label: 'd',
                variant: ZButtonVariant.destructive,
                onPressed: () {},
              ),
              ZButton(label: 's', haptic: ZHaptic.medium, onPressed: () {}),
              const ZButton(label: 'c', onPressed: null),
              ZButton(label: 'l', loading: true, onPressed: () {}),
            ],
          ),
          locale: const Locale('en'),
        ),
      );
      for (final l in ['a', 'd', 's', 'c']) {
        await tester.tap(find.text(l));
        await tester.pump();
        await tester.runAsync(pumpEventQueue);
        ZHaptics.resetDebounce();
      }
      await tester.tap(find.byType(ZButton).last);
      await tester.pump();
      await tester.runAsync(pumpEventQueue);
      expect(roles, [ZUiHaptic.tap, ZUiHaptic.warning, ZUiHaptic.confirm]);
    },
  );

  testWidgets('chip, segmented and currency switcher play selection', (
    tester,
  ) async {
    var seg = 'x';
    await tester.pumpWidget(
      harness(
        StatefulBuilder(
          builder: (c, set) => Column(
            children: [
              ZChip(label: 'chip', onTap: () {}),
              ZSegmentedControl<String>(
                segments: const [
                  ZSegment(value: 'x', label: 'sx'),
                  ZSegment(value: 'y', label: 'sy'),
                ],
                selected: seg,
                onChanged: (v) => set(() => seg = v),
              ),
              ZCurrencySwitcher(
                codes: const ['EGP', 'USD'],
                selected: 'EGP',
                onSelected: (_) {},
              ),
            ],
          ),
        ),
        locale: const Locale('en'),
      ),
    );
    Future<void> tapText(String t) async {
      await tester.tap(find.text(t));
      await tester.pump();
      await tester.runAsync(pumpEventQueue);
      ZHaptics.resetDebounce();
    }

    await tapText('chip');
    await tapText('sx'); // already selected: silent
    await tapText('sy');
    await tapText('USD');
    expect(roles, [
      ZUiHaptic.selection,
      ZUiHaptic.selection,
      ZUiHaptic.selection,
    ]);
  });

  testWidgets('shell: Add and a tab change tap; the current tab is silent', (
    tester,
  ) async {
    var added = 0;
    var picked = -1;
    await tester.pumpWidget(
      harness(
        ShellScaffold(
          body: const SizedBox.shrink(),
          selected: 0,
          onSelect: (i) => picked = i,
          onAdd: () => added++,
          labels: const ['a', 'b', 'c', 'd'],
          addLabel: 'add',
        ),
        locale: const Locale('en'),
      ),
    );
    await tester.tap(find.text('a'));
    await tester.pump();
    await tester.runAsync(pumpEventQueue);
    expect(roles, isEmpty);
    await tester.tap(find.byType(ZAddButton));
    await tester.pump();
    await tester.runAsync(pumpEventQueue);
    ZHaptics.resetDebounce();
    await tester.tap(find.text('c'));
    await tester.pump();
    await tester.runAsync(pumpEventQueue);
    expect(added, 1);
    expect(picked, 2);
    expect(roles, [ZUiHaptic.tap, ZUiHaptic.tap]);
  });

  group('async handlers decide after the outcome', () {
    Future<void> tapWith(
      WidgetTester tester,
      Future<void> Function() handler, {
      ZHaptic haptic = ZHaptic.medium,
    }) async {
      await tester.pumpWidget(
        harness(
          ZButton(label: 's', haptic: haptic, onPressed: handler),
          locale: const Locale('en'),
        ),
      );
      await tester.tap(find.text('s'));
      await tester.pump();
      await tester.runAsync(() async {
        await pumpEventQueue();
      });
      await tester.pump();
      await tester.runAsync(pumpEventQueue);
    }

    testWidgets('handler throws: error only', (tester) async {
      await tester.pumpWidget(
        harness(
          ZButton(
            label: 's',
            haptic: ZHaptic.medium,
            onPressed: () async {
              await Future<void>.value();
              throw StateError('x');
            },
          ),
          locale: const Locale('en'),
        ),
      );
      final reported = <Object>[];
      await runZonedGuarded(() async {
        await tester.tap(find.text('s'));
        await tester.pump();
        await tester.runAsync(pumpEventQueue);
      }, (e, st) => reported.add(e));
      expect(roles, [ZUiHaptic.error]);
    });

    test('async failure is reported to the zone', () async {
      final reported = <Object>[];
      await runZonedGuarded(() async {
        ZHaptics.withDefault(ZUiHaptic.tap, () async {
          await Future<void>.value();
          throw StateError('x');
        });
        await pumpEventQueue();
      }, (e, st) => reported.add(e));
      expect(reported, [isA<StateError>()]);
    });

    testWidgets('picker future: tap on press, not when it closes', (
      tester,
    ) async {
      final closed = Completer<void>();
      await tester.pumpWidget(
        harness(
          ZButton(
            label: 's',
            onPressed: () {
              unawaited(closed.future);
            },
          ),
          locale: const Locale('en'),
        ),
      );
      await tester.tap(find.text('s'));
      await tester.pump();
      await tester.pump();
      await tester.runAsync(pumpEventQueue);
      expect(roles, [ZUiHaptic.tap]);
      closed.complete();
    });

    testWidgets('awaits then plays confirm: one confirm', (tester) async {
      await tapWith(tester, () async {
        await Future<void>.value();
        await ZHaptics.ui(ZUiHaptic.confirm);
      });
      expect(roles, [ZUiHaptic.confirm]);
    });

    testWidgets('awaits then plays error: error only', (tester) async {
      await tapWith(tester, () async {
        await Future<void>.value();
        await ZHaptics.ui(ZUiHaptic.error);
      });
      expect(roles, [ZUiHaptic.error]);
    });

    testWidgets('sync validation error: error only', (tester) async {
      await tapWith(tester, () async {
        await ZHaptics.ui(ZUiHaptic.error);
      });
      expect(roles, [ZUiHaptic.error]);
    });

    testWidgets('silent async save: one confirm, after the write', (
      tester,
    ) async {
      var written = false;
      await tapWith(tester, () async {
        await Future<void>.value();
        written = true;
        expect(roles, isEmpty);
      });
      expect(written, isTrue);
      expect(roles, [ZUiHaptic.confirm]);
    });

    testWidgets('re-tapping the selected chip is silent', (tester) async {
      await tester.pumpWidget(
        harness(
          Column(
            children: [
              ZChip(label: 'on', selected: true, onTap: () {}),
              ZChip(label: 'off', onTap: () {}),
            ],
          ),
          locale: const Locale('en'),
        ),
      );
      await tester.tap(find.text('on'));
      await tester.pump();
      await tester.runAsync(pumpEventQueue);
      expect(roles, isEmpty);
      await tester.tap(find.text('off'));
      await tester.pump();
      await tester.runAsync(pumpEventQueue);
      expect(roles, [ZUiHaptic.selection]);
    });
  });
}
