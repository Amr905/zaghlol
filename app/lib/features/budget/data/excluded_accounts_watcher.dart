// T-373 (D-100 2): when an account is marked "not mine" (hidden) or brought
// back, every cached cycle total is stale: the account's rows start or stop
// counting without any transaction changing. This watches the accounts
// table, compares the set of hidden ids and, only when it changed, drops all
// cycle summaries and tells readers to recompute. Nothing here logs; ids and
// labels never leave this file.

import 'dart:async';

import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import 'cycle_cache_invalidator.dart';

class ExcludedAccountsWatcher {
  ExcludedAccountsWatcher(
    this._db,
    this._invalidator, {
    required this.onChanged,
  });

  final AppDatabase _db;
  final CycleCacheInvalidator _invalidator;

  /// Called after the cache was dropped (bump the data version here).
  final void Function() onChanged;

  Set<String>? _last;
  StreamSubscription<void>? _sub;
  Future<void> _chain = Future<void>.value();

  /// Reads the current hidden set, then follows the accounts table.
  Future<void> start() async {
    _last = await _hiddenIds();
    _sub = _db
        .tableUpdates(TableUpdateQuery.onTable(_db.accounts))
        .listen((_) => _chain = _chain.then((_) => _check()));
  }

  /// Re-reads the hidden set once; resolves after any resulting drop.
  Future<void> check() => _chain = _chain.then((_) => _check());

  Future<void> _check() async {
    final now = await _hiddenIds();
    final before = _last;
    _last = now;
    if (before == null) return;
    if (before.length == now.length && before.containsAll(now)) return;
    await _invalidator.invalidateAll();
    onChanged();
  }

  Future<Set<String>> _hiddenIds() async => {
    for (final r
        in await _db
            .customSelect(
              'SELECT id FROM accounts WHERE is_hidden = 1',
              readsFrom: {_db.accounts},
            )
            .get())
      r.read<String>('id'),
  };

  Future<void> dispose() async {
    await _sub?.cancel();
    await _chain;
  }
}
