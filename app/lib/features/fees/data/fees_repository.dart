// T-391 (D-104): reads and writes behind the fees radar and the fee line of
// S-12. Widgets call this through providers; none touches the database.
//
// What counts (FR-FEE-05, BR-FEE-02): `fee` transactions (posted, live,
// on an account that counts) and the notes of fees stated inside a purchase
// amount. A note is shown on the radar but is never a second transaction and
// no spend query reads it, so no total changes. A fee row refunded in full
// through an offset link drops out.
//
// User choices (FR-FEE-04): marking sets `is_user_verified = 1` on the row so
// a re-parse never undoes it. Removing or retyping a note sets it on the
// parent, because a removed note leaves no row to carry the choice
// (FU-506, `upsertFeeNoteUnlessUserOwned`).
// Nothing here logs; no amounts, merchants or ids appear in errors.

import 'package:drift/drift.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/daos/fee_notes_dao.dart';
import '../../../core/db/daos/transactions_dao.dart';
import '../../../core/db/daos/write_errors.dart';
import '../../../core/db/excluded_accounts_sql.dart';
import '../../transactions/application/transactions_changed_event.dart';
import '../domain/fees_models.dart';

const int _dayMs = 86400000;
const int _maxOffsetMs = 18 * 3600000;
const String _localMs = '(t.occurred_at + t.occurred_tz_offset_min * 60000)';

const String _periodWhere =
    "t.deleted_at IS NULL AND t.status = 'posted' "
    'AND t.currency = ?1 AND t.occurred_at >= ?2 AND t.occurred_at < ?3 '
    'AND ($_localMs / 86400000) BETWEEN ?4 AND ?5';

class FeesRepository {
  FeesRepository(
    this._db, {
    required this.nowMs,
    this.loadSchedule,
    this.events,
  });

  final AppDatabase _db;

  /// With [events], a successful mark or unmark publishes
  /// `TransactionsChanged` so Home, budget, streak and charts refresh.
  final Future<PaydaySchedule> Function()? loadSchedule;
  final DomainEventBus? events;
  final int Function() nowMs;

  List<Variable> _args(Currency c, CivilDate from, CivilDate to) => [
    Variable.withString(c.code),
    Variable.withInt(from.epochDay * _dayMs - _maxOffsetMs),
    Variable.withInt((to.epochDay + 1) * _dayMs + _maxOffsetMs),
    Variable.withInt(from.epochDay),
    Variable.withInt(to.epochDay),
  ];

  /// The fees of [currency] between [from] and [to] (local days, inclusive),
  /// newest first.
  Future<List<FeeEntry>> entries(
    Currency currency,
    CivilDate from,
    CivilDate to,
  ) => guardRead(() async {
    final rows = await _db
        .customSelect(
          'SELECT t.id AS id, coalesce(t.fee_type, \'other\') AS k, '
          't.m AS m, t.occurred_at AS at, 0 AS inc, '
          'coalesce(t.merchant_norm, t.merchant_raw) AS lbl '
          'FROM (SELECT t2.*, (t2.amount_minor - coalesce((SELECT sum(l.amount_minor) '
          'FROM offset_links l WHERE l.expense_txn_id = t2.id), 0)) AS m '
          'FROM transactions t2) t '
          "WHERE t.direction = 'fee' AND t.m > 0 AND ${accountCountsSql('t')} "
          'AND $_periodWhere '
          'UNION ALL '
          'SELECT t.id, f.fee_type, f.fee_minor, t.occurred_at, 1, '
          'coalesce(t.merchant_norm, t.merchant_raw) '
          'FROM fee_notes f JOIN transactions t ON t.id = f.txn_id '
          "WHERE t.direction <> 'fee' AND ${accountCountsSql('t')} "
          'AND f.currency = ?1 AND $_periodWhere '
          'ORDER BY 4 DESC, 1',
          variables: _args(currency, from, to),
          readsFrom: {_db.transactions, _db.feeNotes, _db.offsetLinks},
        )
        .get();
    return [
      for (final r in rows)
        FeeEntry(
          txnId: r.read<String>('id'),
          type: r.read<String>('k'),
          amount: Money(currency, r.read<int>('m')),
          occurredAt: DateTime.fromMillisecondsSinceEpoch(
            r.read<int>('at'),
            isUtc: true,
          ).toLocal(),
          included: r.read<int>('inc') == 1,
          label: r.readNullable<String>('lbl'),
        ),
    ];
  });

  /// Currencies that have at least one fee between [from] and [to].
  Future<List<Currency>> currencies(CivilDate from, CivilDate to) =>
      guardRead(() async {
        final rows = await _db
            .customSelect(
              'SELECT DISTINCT t.currency AS c FROM transactions t '
              "WHERE t.direction = 'fee' AND ${accountCountsSql('t')} "
              "AND t.deleted_at IS NULL AND t.status = 'posted' "
              'AND t.occurred_at >= ?1 AND t.occurred_at < ?2 '
              'AND ($_localMs / 86400000) BETWEEN ?3 AND ?4 '
              'UNION SELECT DISTINCT f.currency FROM fee_notes f '
              'JOIN transactions t ON t.id = f.txn_id '
              "WHERE t.deleted_at IS NULL AND t.status = 'posted' "
              'AND t.occurred_at >= ?1 AND t.occurred_at < ?2 '
              'AND ($_localMs / 86400000) BETWEEN ?3 AND ?4 '
              'ORDER BY 1',
              variables: [
                Variable.withInt(from.epochDay * _dayMs - _maxOffsetMs),
                Variable.withInt((to.epochDay + 1) * _dayMs + _maxOffsetMs),
                Variable.withInt(from.epochDay),
                Variable.withInt(to.epochDay),
              ],
              readsFrom: {_db.transactions, _db.feeNotes},
            )
            .get();
        return [for (final r in rows) ?Currency.tryOf(r.read<String>('c'))];
      });

  /// Any live fee of [currency] ever (the Overview card stays hidden until
  /// one exists).
  Future<bool> anyFee(Currency currency) => guardRead(() async {
    final rows = await _db
        .customSelect(
          'SELECT 1 AS x FROM transactions t '
          "WHERE t.direction = 'fee' AND t.deleted_at IS NULL "
          "AND t.status = 'posted' AND t.currency = ?1 "
          'AND ${accountCountsSql('t')} '
          'UNION ALL SELECT 1 FROM fee_notes f JOIN transactions t '
          'ON t.id = f.txn_id WHERE t.deleted_at IS NULL '
          "AND t.status = 'posted' AND f.currency = ?1 "
          'AND ${accountCountsSql('t')} LIMIT 1',
          variables: [Variable.withString(currency.code)],
          readsFrom: {_db.transactions, _db.feeNotes},
        )
        .get();
    return rows.isNotEmpty;
  });

  /// What S-12 shows about [txnId]'s fee, or null.
  Future<TxnFeeInfo?> infoOf(String txnId) => guardRead(() async {
    final t = await TransactionsDao(_db).byId(txnId);
    if (t == null || t.deletedAt != null) return null;
    if (t.direction == 'fee') return TxnIsFee(t.feeType ?? FeeTypeCode.other);
    final n = await FeeNotesDao(_db).byTxn(txnId);
    if (n == null) return null;
    final cur = Currency.tryOf(n.currency);
    final fee = cur == null ? null : Money.tryMinor(cur, n.feeMinor);
    return fee == null ? null : TxnHasFeeNote(n.feeType, fee);
  });

  /// Whether S-12 may offer "Mark as a fee" for [txnId] (M-1).
  Future<bool> canMarkAsFee(String txnId) =>
      TransactionsDao(_db).isFeeMarkable(txnId);

  /// FR-FEE-04: mark a plain posted expense as a fee of [type]. Same amount,
  /// same spend. False when refused (not eligible); nothing changed.
  Future<bool> markAsFee(String txnId, String type) async {
    final ok =
        await TransactionsDao(_db).markAsFee(txnId, type, at: nowMs()) == 1;
    if (ok) await _publish(txnId);
    return ok;
  }

  Future<void> _publish(String txnId) async {
    final bus = events;
    final load = loadSchedule;
    final t = await TransactionsDao(_db).byId(txnId);
    if (bus == null || load == null || t == null) return;
    bus.publish(
      await transactionsChangedFor(_db, await load(), [
        (
          id: t.id,
          accountId: t.accountId,
          occurredAt: t.occurredAt,
          offsetMin: t.occurredTzOffsetMin,
        ),
      ]),
    );
  }

  /// FR-FEE-04: "Not a fee" on a fee row.
  Future<bool> unmarkFee(String txnId) async {
    final ok = await TransactionsDao(_db).unmarkFee(txnId, at: nowMs()) == 1;
    if (ok) await _publish(txnId);
    return ok;
  }

  /// Retypes a fee row or a note, whichever [txnId] has.
  Future<bool> setType(String txnId, String type) => guardWrite(() async {
    final txns = TransactionsDao(_db);
    if (await txns.setFeeType(txnId, type, at: nowMs()) == 1) return true;
    return _db.transaction(() async {
      final n = await FeeNotesDao(_db).setType(txnId, type);
      if (n == 1) await _verify(txnId);
      return n == 1;
    });
  });

  /// "Not a fee" on a fee stated inside the amount: the note goes, the
  /// transaction stays as it is (its amount already held the fee).
  Future<bool> removeNote(String txnId) => guardWrite(
    () => _db.transaction(() async {
      final n = await FeeNotesDao(_db).delete(txnId);
      if (n == 1) await _verify(txnId);
      return n == 1;
    }),
  );

  Future<void> _verify(String txnId) async {
    await TransactionsDao(_db).updateById(
      txnId,
      TransactionsCompanion(
        isUserVerified: const Value(1),
        updatedAt: Value(nowMs()),
      ),
    );
  }
}
