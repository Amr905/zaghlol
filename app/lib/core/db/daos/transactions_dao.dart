// T-017: transactions and search (database-schema §2.2; design note §5).
// The FTS tables are maintained by triggers (financial.drift); this DAO only
// reads them. The search text is bound as a parameter, never interpolated,
// and never logged.

import 'package:drift/drift.dart';

import '../counted_spend_sql.dart';
import '../app_database.dart';
import '../excluded_accounts_sql.dart';
import '../fee_mark_sql.dart';
import 'write_errors.dart';

/// Longest search text used, in Unicode code points; longer input is cut.
const int maxSearchQueryRunes = 64;

const int _dayMs = 86400000;

/// The widest UTC offset, as in the chart queries.
const int _maxOffsetMs = 18 * 3600000;

/// Largest page [TransactionsDao.search] returns.
const int maxSearchLimit = 500;

/// Queries shorter than this (in code points) use the word-prefix table:
/// trigram matching needs three characters (T-016 §8(b)).
const int trigramMinRunes = 3;

/// The filters of [TransactionsDao.list] in storage terms (epoch ms; stored
/// codes). Empty sets mean "any".
final class TxnQuery {
  const TxnQuery({
    this.from,
    this.to,
    this.accountIds = const {},
    this.categoryIds = const {},
    this.includeUncategorized = false,
    this.directions = const {},
    this.sources = const {},
    this.currencies = const {},
    this.statuses = const {},
    this.text,
    this.merchantNorm,
    this.countedSpendOnly = false,
    this.fromDay,
    this.toDay,
  });

  /// Inclusive lower bound of `occurred_at`.
  final int? from;

  /// Exclusive upper bound of `occurred_at`.
  final int? to;
  final Set<String> accountIds;
  final Set<String> categoryIds;

  /// Also (or only, when [categoryIds] is empty) rows with no category.
  final bool includeUncategorized;
  final Set<String> directions;
  final Set<String> sources;
  final Set<String> currencies;
  final Set<String> statuses;
  final String? text;

  /// T-189: only rows of this normalized merchant (chart drill-down).
  final String? merchantNorm;

  /// T-412: only the rows a chart counts (visible account, external,
  /// spend direction, posted/pending); [directions] and [statuses] are
  /// ignored. [fromDay]..[toDay] (inclusive local epoch days) replace
  /// [from]/[to] when both are set.
  final bool countedSpendOnly;
  final int? fromDay;
  final int? toDay;
}

final class _Built {
  _Built(this.join, this.where, this.args, this.usesFts, this.short);
  final String join;
  final String where;
  final List<Variable> args;
  final bool usesFts;
  final bool short;

  Set<ResultSetImplementation<dynamic, dynamic>> reads(AppDatabase db) => {
    db.transactions,
    if (usesFts) db.transactionsFtsSrc,
    if (usesFts) db.transactionsFts,
    if (usesFts) db.transactionsFtsShort,
  };
}

class TransactionsDao {
  TransactionsDao(this._db);

  final AppDatabase _db;

  Future<void> insert(TransactionsCompanion row) =>
      guardWrite(() => _db.into(_db.transactions).insert(row));

  /// Writes the present fields of [row] to transaction [id]. Returns the
  /// number of rows changed (0 or 1).
  Future<int> updateById(String id, TransactionsCompanion row) => guardWrite(
    () => (_db.update(
      _db.transactions,
    )..where((t) => t.id.equals(id))).write(row),
  );

  /// T-381 (D-104): sets the fee type of transaction [id] (one of
  /// `FeeTypeCode.values`, fee_notes_dao.dart; null clears it). Only a `fee`
  /// row takes a type (plan-ahead.md §2): any other row is left unchanged
  /// and 0 is returned. T-391 (FU-506): the user's choice, so the row is
  /// marked `is_user_verified = 1` and a later re-parse never retypes it.
  Future<int> setFeeType(String id, String? feeType, {int? at}) => guardWrite(
    () =>
        (_db.update(_db.transactions)..where(
              (t) =>
                  t.id.equals(id) &
                  t.direction.equals('fee') &
                  t.deletedAt.isNull(),
            ))
            .write(
              TransactionsCompanion(
                feeType: Value(feeType),
                isUserVerified: const Value(1),
                updatedAt: at == null ? const Value.absent() : Value(at),
              ),
            ),
  );

  /// Whether [id] may be marked as a fee (`feeMarkableWhere`, M-1).
  Future<bool> isFeeMarkable(String id) => guardRead(() async {
    final rows = await _db
        .customSelect(
          'SELECT 1 FROM transactions t WHERE t.id = ?1 AND $feeMarkableWhere',
          variables: [Variable.withString(id)],
          readsFrom: {_db.transactions},
        )
        .get();
    return rows.isNotEmpty;
  });

  /// T-391 (FR-FEE-04): the user marks a plain posted expense as a fee of
  /// [feeType] (rule: `feeMarkableWhere`). Same row, same amount; verified by
  /// the user. T-434 (FR-FEE-06): when the `sys:fees` category exists the
  /// row moves to it (source `user`) and its category and source before the
  /// mark are kept in `pre_fee_category_id` / `pre_fee_category_source`, for
  /// [unmarkFee]; without `sys:fees` the category is left alone and nothing
  /// is kept. One statement: every right-hand side reads the row as it was.
  /// Returns the rows changed: 0 means refused (not eligible).
  Future<int> markAsFee(String id, String feeType, {required int at}) =>
      guardWrite(
        () => _db.customUpdate(
          "UPDATE transactions AS t SET direction = 'fee', fee_type = ?2, "
          'is_user_verified = 1, updated_at = ?3, '
          'pre_fee_category_source = CASE WHEN $_feesExists '
          'THEN t.category_source ELSE NULL END, '
          'pre_fee_category_id = CASE WHEN $_feesExists '
          'THEN t.category_id ELSE NULL END, '
          'category_id = CASE WHEN $_feesExists '
          "THEN '$feesCategoryId' ELSE t.category_id END, "
          'category_source = CASE WHEN $_feesExists '
          "THEN 'user' ELSE t.category_source END "
          'WHERE t.id = ?1 AND $feeMarkableWhere',
          variables: [
            Variable.withString(id),
            Variable.withString(feeType),
            Variable.withInt(at),
          ],
          updates: {_db.transactions},
        ),
      );

  /// T-391 (FR-FEE-04): "Not a fee": a live `fee` row becomes a plain
  /// `expense` again (same amount, same spend), type cleared, verified by
  /// the user so a re-parse leaves it alone. T-434 (FR-FEE-06): a row still
  /// in `sys:fees` gets back exactly the category and source it had before
  /// [markAsFee] (uncategorised and archived categories included); a row
  /// nobody marked (a parser fee, or marked before v10), or whose kept
  /// category no longer exists, becomes uncategorised (`NULL`, `none`). A row
  /// the user moved out of `sys:fees` meanwhile keeps that later choice. The
  /// kept values are cleared. Returns the rows changed.
  Future<int> unmarkFee(String id, {required int at}) => guardWrite(
    () => _db.customUpdate(
      "UPDATE transactions AS t SET direction = 'expense', fee_type = NULL, "
      'is_user_verified = 1, updated_at = ?2, '
      'category_id = CASE WHEN $_notInFees THEN t.category_id '
      'WHEN $_keptRestorable THEN t.pre_fee_category_id ELSE NULL END, '
      'category_source = CASE WHEN $_notInFees THEN t.category_source '
      "WHEN $_keptRestorable THEN t.pre_fee_category_source ELSE 'none' END, "
      'pre_fee_category_source = NULL, pre_fee_category_id = NULL '
      "WHERE t.id = ?1 AND t.direction = 'fee' AND t.deleted_at IS NULL",
      variables: [Variable.withString(id), Variable.withInt(at)],
      updates: {_db.transactions},
    ),
  );

  /// Soft delete for Undo (FR-TXN-06). Only a live row changes: an already
  /// deleted row keeps its original `deleted_at` (the purge clock). Returns
  /// the number of rows changed (0 or 1).
  Future<int> softDelete(String id, {required int at}) => guardWrite(
    () =>
        (_db.update(
          _db.transactions,
        )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
          TransactionsCompanion(deletedAt: Value(at), updatedAt: Value(at)),
        ),
  );

  /// Undo of [softDelete]. Only a soft-deleted row changes (0 or 1).
  Future<int> restore(String id, {required int at}) => guardWrite(
    () =>
        (_db.update(
          _db.transactions,
        )..where((t) => t.id.equals(id) & t.deletedAt.isNotNull())).write(
          TransactionsCompanion(
            deletedAt: const Value(null),
            updatedAt: Value(at),
          ),
        ),
  );

  /// Hard-deletes rows soft-deleted at or before [cutoff] (epoch ms). Rows
  /// that were never soft-deleted are untouched. The schema's cascades
  /// remove their transfer pairs, offset links and split participants; the
  /// triggers remove their search rows. Returns the number removed.
  Future<int> purgeDeletedAtOrBefore(int cutoff) => guardWrite(
    () =>
        (_db.delete(_db.transactions)..where(
              (t) =>
                  t.deletedAt.isNotNull() &
                  t.deletedAt.isSmallerOrEqualValue(cutoff),
            ))
            .go(),
  );

  /// Runs [body] in one database transaction (all or none).
  Future<T> inTransaction<T>(Future<T> Function() body) =>
      guardWrite(() => _db.transaction(body));

  /// T-309: `default_currency` of account [accountId] (null: no such row).
  Future<String?> accountCurrencyOf(String accountId) async {
    final row = await _db
        .customSelect(
          'SELECT default_currency FROM accounts WHERE id = ?1',
          variables: [Variable.withString(accountId)],
          readsFrom: {_db.accounts},
        )
        .getSingleOrNull();
    return row?.read<String>('default_currency');
  }

  /// T-309 (FU-418): resolves the open `low_confidence` items of [txnId]
  /// whose payload reason is [reason]. Returns how many.
  Future<int> resolveOpenReviewsOf(
    String txnId, {
    required String reason,
    required String resolution,
    required int at,
  }) => guardWrite(
    () => _db.customUpdate(
      'UPDATE review_items SET resolved_at = ?2, resolution = ?3 '
      "WHERE txn_id = ?1 AND resolved_at IS NULL AND kind = 'low_confidence' "
      "AND json_valid(payload) AND json_extract(payload, '\$.reason') = ?4",
      variables: [
        Variable.withString(txnId),
        Variable.withInt(at),
        Variable.withString(resolution),
        Variable.withString(reason),
      ],
      updates: {_db.reviewItems},
    ),
  );

  /// Live transactions matching [q], newest first (FR-TXN-01).
  ///
  /// With [afterOccurredAt] and [afterId] (both or neither), only rows after
  /// that one in this order (keyset paging, FU-131).
  Future<List<TransactionRow>> list(
    TxnQuery q, {
    required int limit,
    int offset = 0,
    int? afterOccurredAt,
    String? afterId,
  }) async {
    final built = _build(q);
    final keyset = afterOccurredAt != null && afterId != null;
    final rows = await guardRead(
      () => _db
          .customSelect(
            'SELECT t.* FROM transactions t${built.join} '
            'WHERE ${built.where} '
            '${keyset ? 'AND (t.occurred_at < ? OR (t.occurred_at = ? AND t.id > ?)) ' : ''}'
            'ORDER BY t.occurred_at DESC, t.id LIMIT ? OFFSET ?',
            variables: [
              ...built.args,
              if (keyset) ...[
                Variable.withInt(afterOccurredAt),
                Variable.withInt(afterOccurredAt),
                Variable.withString(afterId),
              ],
              Variable.withInt(limit.clamp(0, maxSearchLimit)),
              Variable.withInt(offset < 0 ? 0 : offset),
            ],
            readsFrom: built.reads(_db),
          )
          .get(),
    );
    return [for (final r in rows) _db.transactions.map(r.data)];
  }

  /// How many live transactions match [q].
  Future<int> countMatching(TxnQuery q) async {
    final built = _build(q);
    final row = await guardRead(
      () => _db
          .customSelect(
            'SELECT count(*) AS c FROM transactions t${built.join} '
            'WHERE ${built.where}',
            variables: built.args,
            readsFrom: built.reads(_db),
          )
          .getSingle(),
    );
    return row.read<int>('c');
  }

  /// The SQL for [q]. Every value is a bound parameter; the text is never
  /// interpolated. A text of 1–2 digits (either digit system) also matches
  /// amounts whose whole-unit part equals the number ("50" finds 50.00),
  /// because the trigram table needs three characters and the short table
  /// holds names only.
  _Built _build(TxnQuery q) {
    final where = <String>['t.deleted_at IS NULL'];
    final args = <Variable>[];
    void inList(String column, Iterable<Object> values) {
      if (values.isEmpty) return;
      where.add('$column IN (${List.filled(values.length, '?').join(',')})');
      for (final v in values) {
        args.add(v is int ? Variable.withInt(v) : Variable.withString('$v'));
      }
    }

    if (q.countedSpendOnly) {
      where
        ..add(accountCountsSql('t'))
        ..add(countedExternalSql('t'))
        ..add(countedSpendDirectionsSql)
        ..add(countedStatusSql);
      final a = q.fromDay;
      final b = q.toDay;
      if (a != null && b != null) {
        where.add(countedDayBoundsSql);
        args
          ..add(Variable.withInt(a * _dayMs - _maxOffsetMs))
          ..add(Variable.withInt((b + 1) * _dayMs + _maxOffsetMs))
          ..add(Variable.withInt(a))
          ..add(Variable.withInt(b));
      }
    }
    if (q.from != null) {
      where.add('t.occurred_at >= ?');
      args.add(Variable.withInt(q.from!));
    }
    if (q.to != null) {
      where.add('t.occurred_at < ?');
      args.add(Variable.withInt(q.to!));
    }
    inList('t.account_id', q.accountIds);
    if (q.includeUncategorized) {
      if (q.categoryIds.isEmpty) {
        where.add('t.category_id IS NULL');
      } else {
        where.add(
          '(t.category_id IS NULL OR t.category_id IN '
          '(${List.filled(q.categoryIds.length, '?').join(',')}))',
        );
        for (final v in q.categoryIds) {
          args.add(Variable.withString(v));
        }
      }
    } else {
      inList('t.category_id', q.categoryIds);
    }
    if (!q.countedSpendOnly) inList('t.direction', q.directions);
    inList('t.source', q.sources);
    inList('t.currency', q.currencies);
    if (!q.countedSpendOnly) inList('t.status', q.statuses);
    if (q.merchantNorm != null) {
      where.add('t.merchant_norm = ?');
      args.add(Variable.withString(q.merchantNorm!));
    }

    var join = '';
    var short = false;
    final text = q.text == null ? '' : _clip(_sanitize(q.text!).trim());
    if (text.isNotEmpty) {
      join = ' JOIN transactions_fts_src s ON s.txn_id = t.id';
      final phrase = '"${text.replaceAll('"', '""')}"';
      short = text.runes.length < trigramMinRunes;
      if (!short) {
        where.add(
          's.id IN (SELECT rowid FROM transactions_fts '
          'WHERE transactions_fts MATCH ?)',
        );
        args.add(Variable.withString(phrase));
      } else {
        final digits = _latinDigits(text);
        final isNumber = RegExp(r'^[0-9]{1,2}$').hasMatch(digits);
        final names =
            's.id IN (SELECT rowid FROM transactions_fts_short '
            'WHERE transactions_fts_short MATCH ?)';
        args.add(Variable.withString('$phrase*'));
        if (isNumber) {
          final n = int.parse(digits);
          // "50.00 ٥٠٫٠٠" (exponent > 0) or "50 ٥٠" (exponent 0).
          where.add('($names OR s.amount_text LIKE ? OR s.amount_text LIKE ?)');
          args
            ..add(Variable.withString('$n.%'))
            ..add(Variable.withString('$n %'));
        } else {
          where.add(names);
        }
      }
    }
    return _Built(join, where.join(' AND '), args, text.isNotEmpty, short);
  }

  static String _latinDigits(String text) {
    final out = StringBuffer();
    for (final c in text.runes) {
      if (c >= 0x0660 && c <= 0x0669) {
        out.writeCharCode(0x30 + c - 0x0660);
      } else if (c >= 0x06F0 && c <= 0x06F9) {
        out.writeCharCode(0x30 + c - 0x06F0);
      } else {
        out.writeCharCode(c);
      }
    }
    return out.toString();
  }

  Future<TransactionRow?> byId(String id) => (_db.select(
    _db.transactions,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Transactions whose merchant, counterparty, note or amount text contains
  /// [query] (FR-TXN-01), newest first, soft-deleted rows excluded.
  ///
  /// Three or more characters: substring match on `transactions_fts`
  /// (trigram, case- and Latin-diacritic-insensitive; amounts in Latin and
  /// Arabic-Indic digits). One or two characters: word-prefix match on
  /// merchant and counterparty in `transactions_fts_short` (digits-only
  /// short queries find nothing there: amounts are not in that table).
  /// The text is trimmed and cut to [maxSearchQueryRunes]; FTS5 syntax in it
  /// (`"`, `*`, `NEAR`, `AND`, column filters) is matched literally. C0/C1
  /// control characters (incl. NUL) and lone surrogates become spaces
  /// first. A database failure is a code-only [DbReadException] that never
  /// carries the query.
  Future<List<TransactionRow>> search(String query, {int limit = 100}) async {
    final text = _clip(_sanitize(query).trim());
    if (text.isEmpty || limit <= 0) return const [];
    final short = text.runes.length < trigramMinRunes;
    final phrase = '"${text.replaceAll('"', '""')}"';
    final fts = short ? 'transactions_fts_short' : 'transactions_fts';
    final rows = await guardRead(
      () => _db
          .customSelect(
            'SELECT t.* FROM $fts f '
            'JOIN transactions_fts_src s ON s.id = f.rowid '
            'JOIN transactions t ON t.id = s.txn_id '
            'WHERE $fts MATCH ?1 AND t.deleted_at IS NULL '
            'ORDER BY t.occurred_at DESC, t.id '
            'LIMIT ?2',
            variables: [
              Variable.withString(short ? '$phrase*' : phrase),
              Variable.withInt(limit > maxSearchLimit ? maxSearchLimit : limit),
            ],
            readsFrom: {
              _db.transactions,
              _db.transactionsFtsSrc,
              if (short) _db.transactionsFtsShort else _db.transactionsFts,
            },
          )
          .get(),
    );
    return [for (final r in rows) _db.transactions.map(r.data)];
  }

  /// Rebuilds both search indexes from `transactions_fts_src` (recovery
  /// only; the triggers keep them in sync).
  Future<void> rebuildSearchIndexes() => guardWrite(
    () => _db.transaction(() async {
      await _db.customStatement(
        "INSERT INTO transactions_fts (transactions_fts) VALUES ('rebuild')",
      );
      await _db.customStatement(
        'INSERT INTO transactions_fts_short (transactions_fts_short) '
        "VALUES ('rebuild')",
      );
    }),
  );

  /// C0 (incl. NUL), DEL, C1 and lone surrogates: FTS5 fails on NUL
  /// ("unterminated string"), and none of them can match indexed text.
  static final RegExp _unsafe = RegExp(
    r'[\u0000-\u001F\u007F-\u009F]|[\uD800-\uDBFF](?![\uDC00-\uDFFF])|'
    r'(?<![\uD800-\uDBFF])[\uDC00-\uDFFF]',
  );

  static String _sanitize(String text) => text.replaceAll(_unsafe, ' ');

  static String _clip(String text) {
    final runes = text.runes;
    if (runes.length <= maxSearchQueryRunes) return text;
    return String.fromCharCodes(runes.take(maxSearchQueryRunes)).trim();
  }
}

/// T-434: the id of the Fees system category (FR-FEE-06).
const String feesCategoryId = 'sys:fees';

/// T-434: the `sys:fees` category row exists (the FK target of a mark).
const String _feesExists =
    "EXISTS (SELECT 1 FROM categories c WHERE c.id = '$feesCategoryId')";

/// T-434: row `t` is not in `sys:fees` (the user moved it after the mark).
const String _notInFees = "coalesce(t.category_id, '') <> '$feesCategoryId'";

/// T-434: row `t` keeps a category from a mark that can be put back: the
/// mark was recorded (source set) and the kept category is uncategorised or
/// still exists (archived counts).
const String _keptRestorable =
    't.pre_fee_category_source IS NOT NULL AND (t.pre_fee_category_id IS NULL '
    'OR EXISTS (SELECT 1 FROM categories c '
    'WHERE c.id = t.pre_fee_category_id))';
