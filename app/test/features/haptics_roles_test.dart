// T-307: feature screens play the right haptic role, once per action.
// Plays are read from the native pattern channel; each test uses a role that
// no earlier test used within 80 ms (the role debounce). Synthetic data only.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/core/theme/app_theme.dart';
import 'package:zaghlol/core/ui/z_haptics.dart';
import 'package:zaghlol/features/settings/presentation/settings_widgets.dart';
import 'package:zaghlol/features/transactions/presentation/list/txn_row.dart';

import 'transactions/presentation/detail/exchange_detail_test.dart'
    show exchangeDetail;
import 'transactions/presentation/detail_edit_harness.dart';
import 'transactions/presentation/list/list_harness.dart';

/// Strength index of the first hit: tick 0, click 1, thud 2.
typedef Play = List<List<int>>;

void main() {
  setUpAll(initDateFormatting);

  final plays = <Play>[];
  final platformHaptics = <MethodCall>[];
  setUp(() {
    plays.clear();
    platformHaptics.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            platformHaptics.add(call);
          }
          return null;
        });
    ZHaptics.enabled = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ZHaptics.channel, (call) async {
          if (call.method == 'play') {
            final hits = (call.arguments as Map)['hits'] as List;
            plays.add([
              for (final h in hits) [for (final v in h as List) v as int],
            ]);
          }
          return true;
        });
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ZHaptics.channel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  testWidgets('Add transaction: failed validation plays error once', (
    tester,
  ) async {
    final ed = FakeEditor();
    await pumpEditor(tester, ed);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(ed.added, isEmpty);
    expect(plays, hasLength(1));
    // error = two thuds (strength index 2), like the `oops` pattern.
    expect([for (final h in plays.single) h[1]], [2, 2]);
  });

  testWidgets('Transactions: long press enters selection with one click', (
    tester,
  ) async {
    await pumpList(
      tester,
      Harness(
        FakeRepo([
          for (var i = 0; i < 4; i++)
            txnRec('t$i', merchant: 'Shop$i', minor: 1000 + i),
        ]),
      ),
    );
    expect(plays, isEmpty);
    await tester.longPress(find.byType(TxnRow).first);
    await tester.pumpAndSettle();
    expect(plays, hasLength(1));
    expect(plays.single, [
      [0, 1, 85],
    ]);
  });

  testWidgets('Delete: warning on the menu tap and on the confirm', (
    tester,
  ) async {
    final h = Harness(FakeRepo([]));
    await pumpDetail(tester, h, id: 'xo', detail: AsyncData(exchangeDetail()));
    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(plays, hasLength(1));
    expect(plays.single, [
      [0, 2, 90],
    ]);
    // Past the 80 ms debounce, the dialog confirm is its own action.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 120)),
    );
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(h.actions.calls, ['delete:1']);
    expect(plays, hasLength(2));
    expect(plays.last, [
      [0, 2, 90],
    ]);
  });

  testWidgets('Settings switch ticks once per flip', (tester) async {
    var on = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: ZaghlolTheme.light,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => SettingsSwitchRow(
              title: 'Row',
              value: on,
              onChanged: (v) => setState(() => on = v),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(on, isTrue);
    // T-306's `onToggle` plays through the pattern channel; until it merges
    // the switch ticks through Flutter's HapticFeedback. Either way: once.
    expect(plays.length + platformHaptics.length, 1);
    if (plays.isNotEmpty) {
      // Switching on is a light tick (strength index 0).
      expect(plays.single.single[1], 0);
    }
  });

  testWidgets('Haptics off: nothing plays', (tester) async {
    ZHaptics.enabled = false;
    addTearDown(() => ZHaptics.enabled = true);
    await pumpEditor(tester, FakeEditor());
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(plays, isEmpty);
  });
}
