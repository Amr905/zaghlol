// T-417 M-1: with two tab navigators (the shell's Offstage + TickerMode
// arrangement) only the visible tab's Ask screen can host the consent sheet.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/features/ask/presentation/llm_ask_ui.dart';

class _Screen extends ConsumerStatefulWidget {
  const _Screen(this.name);
  final String name;
  @override
  ConsumerState<_Screen> createState() => _ScreenState();
}

class _ScreenState extends ConsumerState<_Screen> {
  late final AskConsentHost host;
  @override
  void initState() {
    super.initState();
    host = ref.read(askConsentHostProvider);
    host.attach(this, context, ref);
  }

  @override
  void dispose() {
    host.detach(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Text(widget.name);
}

Widget _tab(bool active, String name, Key key) => Offstage(
  offstage: !active,
  child: TickerMode(
    enabled: active,
    child: Navigator(
      key: key,
      onGenerateRoute: (_) =>
          MaterialPageRoute<void>(builder: (_) => _Screen(name)),
    ),
  ),
);

void main() {
  Future<AskConsentHost> pump(WidgetTester t, int active) async {
    await t.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: StatefulBuilder(
            builder: (c, set) => Stack(
              children: [
                _tab(active == 0, 'insights', const ValueKey('n0')),
                _tab(active == 1, 'zaghlol', const ValueKey('n1')),
              ],
            ),
          ),
        ),
      ),
    );
    return ProviderScope.containerOf(t.element(find.byType(Stack).first))
        .read(askConsentHostProvider);
  }

  String? nameOf(AskConsentHost h) {
    final c = h.context;
    return c == null ? null : (c.widget as _Screen).name;
  }

  testWidgets('Insights tab visible: it hosts, the hidden Zaghlol tab never', (
    t,
  ) async {
    final host = await pump(t, 0);
    expect(host.attachedCount, 2);
    expect(nameOf(host), 'insights');
  });

  testWidgets('Zaghlol tab visible (attached first or last): it hosts', (
    t,
  ) async {
    final host = await pump(t, 1);
    expect(host.attachedCount, 2);
    expect(nameOf(host), 'zaghlol');
    // Switch back: the other one.
    await t.pumpWidget(const SizedBox());
    final h2 = await pump(t, 0);
    expect(nameOf(h2), 'insights');
  });

  testWidgets('no visible screen: null (the request is declined)', (t) async {
    await t.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Stack(
            children: [
              _tab(false, 'a', const ValueKey('a')),
              _tab(false, 'b', const ValueKey('b')),
            ],
          ),
        ),
      ),
    );
    final host = ProviderScope.containerOf(t.element(find.byType(Stack).first))
        .read(askConsentHostProvider);
    expect(host.attachedCount, 2);
    expect(host.context, isNull);
  });
}
