import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/features/forecast/data/tight_day_notice.dart';
import 'package:zaghlol/features/forecast/domain/forecast_view.dart';
import 'package:zaghlol/features/notifications/data/notification_service.dart';
import 'package:zaghlol/features/notifications/domain/notification_types.dart';
import 'package:zaghlol/features/notifications/domain/quiet_hours.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

final egp = Currency.of('EGP');

class FakeGw implements NotificationGateway {
  final scheduled = <PlatformNotification>[];
  final cancelled = <int>[];
  @override
  Future<void> show(PlatformNotification n) async {}
  @override
  Future<void> schedule(PlatformNotification n) async => scheduled.add(n);
  @override
  Future<void> cancelScheduled() async {}
  @override
  Future<void> cancel(int id) async => cancelled.add(id);
}

NotificationService service(
  FakeGw gw, {
  bool on = true,
  bool hide = false,
  DateTime? now,
  QuietHours? quiet,
}) => NotificationService(
  gateway: gw,
  now: () => now ?? DateTime(2026, 11, 10, 12),
  loadPrefs: () async => NotificationPrefs(
    typeEnabled: (t) => t != NotificationType.tightDay || on,
    quietHours:
        quiet ?? const QuietHours(enabled: false, startMin: 0, endMin: 0),
    hideAmounts: hide,
  ),
  markFired: ({
    required kind,
    required subjectId,
    required periodKey,
    required threshold,
    required at,
  }) async => true,
  unmarkFired: ({
    required kind,
    required subjectId,
    required periodKey,
    required threshold,
  }) async {},
);

final today = CivilDate(2026, 11, 10);

/// A ready forecast whose lowest day is [low] days from today and below the
/// warn threshold (0) when [tight].
ForecastOutcome outcome({int low = 4, bool tight = true}) {
  final lastDay = today.plusDays(9);
  final r = buildForecast(
    start: Money.fromStorage(1000, 'EGP'),
    today: today,
    lastDay: lastDay,
    dues: [
      ForecastItem(
        id: 'd',
        date: today.plusDays(low),
        amount: Money.fromStorage(tight ? 5000 : 10, 'EGP'),
      ),
    ],
    incomes: const [],
    setAside: Money.zero(egp),
    everydayPerDay: Money.zero(egp),
    warnBelow: Money.zero(egp),
  );
  return ForecastReady(
    ForecastView(
      result: r,
      start: Money.fromStorage(1000, 'EGP'),
      startSource: ForecastStartSource.balances,
      everydayPerDay: Money.zero(egp),
      everydaySource: EverydaySource.currentPace,
      setAside: Money.zero(egp),
      warnBelow: Money.zero(egp),
      today: today,
      lastDay: lastDay,
    ),
  );
}

Future<bool> run(FakeGw gw, ForecastOutcome o, {NotificationService? s}) =>
    scheduleTightDayNotice(
      notifications: s ?? service(gw),
      outcome: o,
      today: today,
      title: 'T',
      body: 'B',
    );

void main() {
  test('schedules 19:00 the evening before the tightest day', () async {
    final gw = FakeGw();
    expect(await run(gw, outcome(low: 4)), isTrue);
    final n = gw.scheduled.single;
    expect(n.at, DateTime(2026, 11, 13, 19).toUtc());
    expect(n.type, NotificationType.tightDay);
    expect(n.payload, '/forecast');
    expect(
      n.id,
      NotificationService.idFor(
        type: NotificationType.tightDay,
        subjectId: tightDayNoticeSubject,
        periodKey: '2026-11-14',
      ),
    );
  });

  test('again with the same input replaces: same id', () async {
    final gw = FakeGw();
    await run(gw, outcome());
    await run(gw, outcome());
    expect(gw.scheduled.map((n) => n.id).toSet(), hasLength(1));
  });

  test('not tight: nothing scheduled, every horizon day cancelled', () async {
    final gw = FakeGw();
    expect(await run(gw, outcome(tight: false)), isFalse);
    expect(gw.scheduled, isEmpty);
    expect(gw.cancelled.toSet(), hasLength(maxForecastDays));
  });

  test('empty forecast: nothing scheduled, earlier alarms cancelled', () async {
    final gw = FakeGw();
    final ok = await run(gw, const ForecastEmpty(ForecastEmptyReason.noStart));
    expect(ok, isFalse);
    expect(gw.scheduled, isEmpty);
    expect(gw.cancelled, isNotEmpty);
  });

  test('the tight day moved: the old day alarm is cancelled', () async {
    final gw = FakeGw();
    await run(gw, outcome(low: 6));
    final oldId = gw.scheduled.single.id;
    gw.cancelled.clear();
    await run(gw, outcome(low: 3));
    expect(gw.cancelled, contains(oldId));
  });

  test('toggle off: no alarm, the day alarm cancelled', () async {
    final gw = FakeGw();
    final ok = await run(gw, outcome(), s: service(gw, on: false));
    expect(ok, isFalse);
    expect(gw.scheduled, isEmpty);
    expect(
      gw.cancelled,
      contains(
        NotificationService.idFor(
          type: NotificationType.tightDay,
          subjectId: tightDayNoticeSubject,
          periodKey: '2026-11-14',
        ),
      ),
    );
  });

  test(
    'tomorrow is the tight day and 19:00 has passed: not scheduled',
    () async {
      final gw = FakeGw();
      final late = service(gw, now: DateTime(2026, 11, 10, 20));
      expect(await run(gw, outcome(low: 1), s: late), isFalse);
      expect(gw.scheduled, isEmpty);
    },
  );

  test('the tight day is today: no evening before is left', () async {
    final gw = FakeGw();
    expect(await run(gw, outcome(low: 0)), isFalse);
    expect(gw.scheduled, isEmpty);
  });

  test('quiet hours move it; hide-amounts keeps the same text', () async {
    final gw = FakeGw();
    final s = service(
      gw,
      hide: true,
      quiet: const QuietHours(
        enabled: true,
        startMin: 18 * 60,
        endMin: 21 * 60,
      ),
    );
    expect(await run(gw, outcome(), s: s), isTrue);
    expect(gw.scheduled.single.at, DateTime(2026, 11, 13, 21).toUtc());
    expect(gw.scheduled.single.body, 'B');
  });
}
