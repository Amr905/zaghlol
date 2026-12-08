// T-423: goal milestone and "a bit behind" alerts. Synthetic data; a fake
// gateway and an in-memory fired store.

import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/features/goals/application/goal_alerts.dart';
import 'package:zaghlol/features/notifications/data/notification_service.dart';
import 'package:zaghlol/features/notifications/domain/notification_types.dart';
import 'package:zaghlol/features/notifications/domain/quiet_hours.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

class _Gw implements NotificationGateway {
  final shown = <PlatformNotification>[];
  @override
  Future<void> show(PlatformNotification n) async => shown.add(n);
  @override
  Future<void> schedule(PlatformNotification n) async => shown.add(n);
  @override
  Future<void> cancelScheduled() async {}
  @override
  Future<void> cancel(int id) async {}
}

class _Rig {
  _Rig({this.on = true, this.hide = false}) {
    service = NotificationService(
      gateway: gw,
      now: () => DateTime(2026, 12, 8, 12),
      loadPrefs: () async => NotificationPrefs(
        typeEnabled: (t) => on,
        quietHours: const QuietHours(enabled: false, startMin: 0, endMin: 0),
        hideAmounts: hide,
      ),
      markFired: ({
        required kind,
        required subjectId,
        required periodKey,
        required threshold,
        required at,
      }) async => fired.add('$subjectId|$periodKey|$threshold'),
      unmarkFired:
          ({
            required kind,
            required subjectId,
            required periodKey,
            required threshold,
          }) async {
            fired.remove('$subjectId|$periodKey|$threshold');
          },
    );
  }
  final bool on;
  final bool hide;
  final gw = _Gw();
  final fired = <String>{};
  late final NotificationService service;

  Future<int> run(List<GoalAlertInput> goals, CivilDate today) => runGoalAlerts(
    goals: goals,
    today: today,
    notifications: service,
    isFired: (id, p, t) async => fired.contains('$id|$p|$t'),
    markSilently: (id, p, t) async {
      fired.add('$id|$p|$t');
    },
    text: (pct, name) => (
      title: 'Goals',
      body: 'Reached $pct% of $name',
      redactedTitle: 'Goals',
      redactedBody: 'A new milestone',
    ),
    behindText: (name) => (
      title: 'Goals',
      body: '$name needs a push',
      redactedTitle: 'Goals',
      redactedBody: 'A goal needs a push',
    ),
  );
}

GoalAlertInput goal({
  int percent = 0,
  bool active = true,
  bool date = true,
  bool behind = false,
  CivilDate? created,
}) => GoalAlertInput(
  id: 'g1',
  name: 'Trip',
  percent: percent,
  active: active,
  hasTargetDate: date,
  behind: behind,
  createdDay: created ?? CivilDate(2026, 1, 1),
);

void main() {
  final today = CivilDate(2026, 12, 8);

  test('each milestone is sent once; the route opens the goal', () async {
    final r = _Rig();
    await r.run([goal()], today); // first sight at 0
    expect(await r.run([goal(percent: 30)], today), 1);
    expect(r.gw.shown.single.payload, '/goals/g1');
    expect(await r.run([goal(percent: 30)], today), 0);
    expect(await r.run([goal(percent: 55)], today), 1);
    expect(await r.run([goal(percent: 80)], today), 1);
    expect(await r.run([goal(percent: 100)], today), 1);
    expect(r.gw.shown.length, 4);
  });

  test('a drop and a rise does not repeat', () async {
    final r = _Rig();
    await r.run([goal()], today);
    await r.run([goal(percent: 60)], today);
    await r.run([goal(percent: 10)], today);
    expect(await r.run([goal(percent: 60)], today), 0);
    expect(r.gw.shown.length, 1);
  });

  test('first run sends nothing for milestones already passed', () async {
    final r = _Rig();
    expect(await r.run([goal(percent: 80)], today), 0);
    expect(r.gw.shown, isEmpty);
    expect(await r.run([goal(percent: 80)], today), 0);
    // A later crossing still fires.
    expect(await r.run([goal(percent: 100)], today), 1);
  });

  test('jumping over several milestones sends the highest once', () async {
    final r = _Rig();
    await r.run([goal()], today);
    expect(await r.run([goal(percent: 80)], today), 1);
    expect(r.gw.shown.single.body, contains('75%'));
    expect(await r.run([goal(percent: 80)], today), 0);
  });

  test('switch off sends nothing and loses nothing', () async {
    final off = _Rig(on: false);
    await off.run([goal()], today);
    expect(await off.run([goal(percent: 60, behind: true)], today), 0);
    expect(off.gw.shown, isEmpty);
    expect(off.fired.where((k) => k.contains('|pct|')), isEmpty);
  });

  group('behind note', () {
    final old = goal(behind: true, percent: 10);
    test('once a month, again next month', () async {
      final r = _Rig();
      expect(await r.run([old], today), 1);
      expect(await r.run([old], CivilDate(2026, 12, 20)), 0);
      expect(await r.run([old], CivilDate(2027, 1, 3)), 1);
      expect(r.gw.shown.length, 2);
    });

    test('not in the first 7 days', () async {
      final r = _Rig();
      final young = goal(behind: true, created: CivilDate(2026, 12, 2));
      expect(await r.run([young], today), 0); // day 6
      expect(await r.run([young], CivilDate(2026, 12, 9)), 1); // day 7
    });

    test('never without a date, archived, completed or on track', () async {
      final r = _Rig();
      expect(await r.run([goal(behind: true, date: false)], today), 0);
      expect(await r.run([goal(behind: true, active: false)], today), 0);
      expect(await r.run([goal(behind: false)], today), 0);
      expect(r.gw.shown, isEmpty);
    });
  });

  test('hide amounts: the text has no goal name or amount', () async {
    final r = _Rig(hide: true);
    await r.run([goal()], today);
    await r.run([goal(percent: 50, behind: true)], today);
    for (final n in r.gw.shown) {
      expect(n.body, isNot(contains('Trip')));
      expect(n.body, isNot(contains('%')));
    }
    expect(r.gw.shown.length, 2);
  });

  test('a goal on a hidden account is skipped', () async {
    final r = _Rig();
    final g = GoalAlertInput(
      id: 'g2',
      name: 'X',
      percent: 90,
      active: true,
      hasTargetDate: true,
      behind: true,
      createdDay: CivilDate(2026, 1, 1),
      counted: false,
    );
    expect(await r.run([g], today), 0);
  });
}
