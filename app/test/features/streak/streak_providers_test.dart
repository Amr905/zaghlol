// FU-509 (T-393): one waiting streak run at most; failures use their own code.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/daos/misc_daos.dart' show DiagLevel;
import 'package:zaghlol/core/logging/diag_logger.dart';
import 'package:zaghlol/features/streak/data/streak_close_job.dart';
import 'package:zaghlol/features/streak/data/streak_providers.dart';

class _Job implements StreakCloseJob {
  int calls = 0;
  Completer<void>? gate;
  Object? failWith;

  @override
  Future<StreakCloseResult> run() async {
    calls++;
    await gate?.future;
    if (failWith != null) throw failWith!;
    return const StreakCloseResult();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Store implements DiagStore {
  final codes = <String>[];

  @override
  Future<void> append({
    required int at,
    required DiagLevel level,
    required String code,
    required Map<String, Object?> fields,
  }) async => codes.add(code);

  @override
  Future<void> prune({required int olderThan, required int keepAtMost}) async {}
}

void main() {
  late _Job job;
  late _Store store;
  late ProviderContainer container;

  setUp(() {
    job = _Job();
    store = _Store();
    container = ProviderContainer(
      overrides: [
        streakCloseJobProvider.overrideWith((ref) async => job),
        diagLoggerProvider.overrideWith((ref) async => DiagLogger(store)),
      ],
    );
    addTearDown(container.dispose);
  });

  test('a burst of calls while one runs queues exactly one more run', () async {
    job.gate = Completer<void>();
    final run = container.read(streakRunProvider);
    final first = run();
    for (var i = 0; i < 20; i++) {
      unawaited(run());
    }
    await Future<void>.delayed(Duration.zero);
    job.gate!.complete();
    await first;
    expect(job.calls, 2);
  });

  test('a lone call runs once and bumps the data version', () async {
    await container.read(streakRunProvider)();
    expect(job.calls, 1);
    expect(container.read(streakDataVersionProvider), 1);
    await container.read(streakRunProvider)();
    expect(job.calls, 2);
  });

  test('a failure records STREAK_CLOSE_FAILED, not RESUME_FAILED', () async {
    job.failWith = StateError('synthetic');
    await container.read(streakRunProvider)();
    expect(store.codes, ['STREAK_CLOSE_FAILED']);
  });
}
