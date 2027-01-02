import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/app/notification_taps.dart';
import 'package:zaghlol/features/notifications/domain/notification_routes.dart';

void main() {
  testWidgets('T-397: a recap route reaches the single recap call site', (
    tester,
  ) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) {
            ctx = c;
            return const SizedBox();
          },
        ),
      ),
    );
    final calls = <String?>[];
    for (final r in ['/recap', '/recap/2026-11-01']) {
      openNotificationTarget(
        notificationTargetFor(r)!,
        router: (_) => fail('recap must not use the router'),
        context: ctx,
        openRecap: (c, p) => calls.add(p),
      );
    }
    expect(calls, [null, '2026-11-01']);
  });

  testWidgets('T-397: goal, forecast and weekly routes push their screens', (
    tester,
  ) async {
    final pushed = <Route<dynamic>>[];
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [_Obs(pushed)],
        home: Builder(
          builder: (c) {
            ctx = c;
            return const SizedBox();
          },
        ),
      ),
    );
    final before = pushed.length;
    for (final r in ['/goals/g1', '/forecast', '/weekly/2026-11-13']) {
      openNotificationTarget(
        notificationTargetFor(r)!,
        router: (_) => fail('must push, not route'),
        context: ctx,
        openRecap: (c, p) => fail('not a recap'),
      );
    }
    expect(pushed.length - before, 3);
  });

  test('T-397: with no context nothing opens', () {
    var opened = false;
    openNotificationTarget(
      notificationTargetFor('/goals/g1')!,
      router: (_) => opened = true,
      context: null,
      openRecap: (c, p) => opened = true,
    );
    expect(opened, isFalse);
  });
}

class _Obs extends NavigatorObserver {
  _Obs(this.pushed);
  final List<Route<dynamic>> pushed;
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      pushed.add(route);
}
