// T-046: the Drift implementation of IngestStorePort. Drift's transaction is
// `BEGIN IMMEDIATE` (sqlite3 executor), and a nested `transaction` is a
// SAVEPOINT that drift rolls back on a throw while the outer transaction
// continues (design note §2, §10). Every value is bound as a parameter;
// failures are code-only (guardRead / guardWrite). Nothing here logs.

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/daos/capture_controls_dao.dart';
import '../../../core/db/daos/fee_notes_dao.dart';
import '../../../core/db/daos/raw_messages_dao.dart';
import '../../../core/db/daos/review_items_dao.dart';
import '../../../core/db/daos/transactions_dao.dart';
import '../../../core/db/daos/transfers_dao.dart';
import '../../../core/db/daos/write_errors.dart';
import '../../../core/db/db_errors.dart';
import '../../../core/settings/settings_keys.dart' as keys;
import '../../transactions/domain/transaction.dart';
import '../application/ingest_store_port.dart';
import '../domain/ingest_records.dart';

/// Settings keys ingest reads (database-schema §2.8).
const String kSettingPaydayDay = 'payday_day';
const String kSettingPaydayEras = 'payday_eras';
const String kSettingLanguage = 'language';

/// Most candidates one dedupe or merge read returns.
const int _maxCandidates = 100;

final class DriftIngestStore implements IngestStorePort {
  DriftIngestStore(this._db)
    : _raw = RawMessagesDao(_db),
      _txns = TransactionsDao(_db),
      _reviews = ReviewItemsDao(_db),
      _controls = CaptureControlsDao(_db);

  final AppDatabase _db;
  final RawMessagesDao _raw;
  final TransactionsDao _txns;
  final ReviewItemsDao _reviews;
  final CaptureControlsDao _controls;

  @override
  Future<T> inWriteTransaction<T>(Future<T> Function() body) =>
      guardWrite(() => _db.transaction(body));

  @override
  Future<T> inSavepoint<T>(Future<T> Function() body) => _db.transaction(body);

  @override
  Future<BatchContext> readContext() => guardRead(() async {
    final rules = await _db.select(_db.ignoreRules).get();
    final senders = await _db.select(_db.captureSenders).get();
    final templates = await _db
        .customSelect(
          'SELECT DISTINCT sender, channel FROM custom_templates',
          readsFrom: {_db.customTemplates},
        )
        .get();
    final settings =
        await (_db.select(_db.settings)..where(
              (s) => s.key.isIn([
                kSettingPaydayDay,
                kSettingPaydayEras,
                kSettingLanguage,
              ]),
            ))
            .get();
    String? setting(String key) {
      for (final s in settings) {
        if (s.key == key) return s.value;
      }
      return null;
    }

    return BatchContext(
      ignoreRules: [
        for (final r in rules)
          IgnoreRuleState(r.institutionCode, r.last4, r.channel),
      ],
      captureSenders: [
        for (final s in senders)
          CaptureSenderState(
            sender: s.sender,
            channel: s.channel,
            confirmedCount: s.confirmedCount,
            alwaysCapture: s.alwaysCapture != 0,
          ),
      ],
      customTemplateSenders: [
        for (final t in templates)
          (t.read<String>('sender'), t.read<String>('channel')),
      ],
      paydayDay: setting(kSettingPaydayDay),
      paydayEras: setting(kSettingPaydayEras),
      language: setting(kSettingLanguage),
    );
  });

  @override
  Future<bool> isIgnored({
    required String institutionCode,
    required String? last4,
    required String channel,
  }) => _controls.isIgnored(
    institutionCode: institutionCode,
    last4: last4,
    channel: channel,
  );

  @override
  Future<bool> hashExists(String bodyHash) =>
      guardRead(() => _raw.hashExists(bodyHash));

  @override
  Future<bool> insertRaw(RawInsert r) => _raw.insertIfNew(
    RawMessagesCompanion.insert(
      id: r.id,
      channel: r.channel,
      sender: Value(r.sender),
      institutionCode: Value(r.institutionCode),
      body: r.body,
      bodyHash: r.bodyHash,
      receivedAt: r.receivedAtMs,
      simSlot: Value(r.simSlot),
      parseStatus: r.parseStatus,
      templateId: Value(r.templateId),
      templateVersion: Value(r.templateVersion),
      registryVersion: r.registryVersion,
      createdAt: r.createdAtMs,
    ),
  );

  static const String _candidateColumns =
      't.id, t.account_id, a.last4 AS acc_last4, '
      'a.institution_code AS acc_inst, t.source, t.status, t.direction, '
      't.amount_minor, t.currency, t.original_amount_minor, '
      't.original_currency, t.occurred_at, t.occurred_tz_offset_min, '
      'r.received_at AS raw_rx, t.is_user_verified, t.deleted_at, '
      't.category_source, t.merchant_raw, t.merchant_norm, '
      't.counterparty_kind, t.counterparty_value, t.reference_no, '
      't.balance_after_minor, t.parse_confidence, t.amount_estimated, '
      't.fx_rate_e9, t.fx_rate_source';

  static const String _candidateFrom =
      'FROM transactions t JOIN accounts a ON a.id = t.account_id '
      'LEFT JOIN raw_messages r ON r.id = t.raw_message_id';

  @override
  Future<List<TxnCandidate>> crossChannelCandidates({
    required String dedupeKey,
    required int fromMs,
    required int toMs,
  }) => guardRead(() async {
    final rows = await _db
        .customSelect(
          'SELECT $_candidateColumns $_candidateFrom '
          'WHERE t.dedupe_key = ?1 AND t.occurred_at BETWEEN ?2 AND ?3 '
          'ORDER BY t.occurred_at, t.id LIMIT $_maxCandidates',
          variables: [
            Variable.withString(dedupeKey),
            Variable.withInt(fromMs),
            Variable.withInt(toMs),
          ],
          readsFrom: {_db.transactions, _db.accounts, _db.rawMessages},
        )
        .get();
    return [for (final r in rows) _candidate(r)];
  });

  @override
  Future<List<TxnCandidate>> statusCandidates({
    required String institution,
    required String currency,
    required String status,
    required int fromMs,
    required int toMs,
  }) => guardRead(() async {
    final rows = await _db
        .customSelect(
          'SELECT $_candidateColumns $_candidateFrom '
          'WHERE a.institution_code = ?1 AND t.currency = ?2 '
          "AND t.status = ?3 AND t.direction = 'expense' "
          'AND t.deleted_at IS NULL AND t.occurred_at BETWEEN ?4 AND ?5 '
          'ORDER BY t.occurred_at, t.id LIMIT $_maxCandidates',
          variables: [
            Variable.withString(institution),
            Variable.withString(currency),
            Variable.withString(status),
            Variable.withInt(fromMs),
            Variable.withInt(toMs),
          ],
          readsFrom: {_db.transactions, _db.accounts, _db.rawMessages},
        )
        .get();
    return [for (final r in rows) _candidate(r)];
  });

  TxnCandidate _candidate(
    QueryRow r, {
    String? accountCurrency,
    bool fxRateMissing = false,
    int? copyRxMs,
  }) {
    final currency = r.read<String>('currency');
    final originalMinor = r.readNullable<int>('original_amount_minor');
    final originalCurrency = r.readNullable<String>('original_currency');
    final confidence = r.readNullable<double>('parse_confidence');
    return TxnCandidate(
      id: r.read<String>('id'),
      accountId: r.read<String>('account_id'),
      accountLast4: r.readNullable<String>('acc_last4'),
      accountInstitution: r.readNullable<String>('acc_inst'),
      source: r.read<String>('source'),
      status: TxnStatus.fromCode(r.read<String>('status')),
      direction: TxnDirection.fromCode(r.read<String>('direction')),
      amount: Money.fromStorage(r.read<int>('amount_minor'), currency),
      originalAmount: originalMinor == null || originalCurrency == null
          ? null
          : Money.fromStorage(originalMinor, originalCurrency),
      occurredAtMs: r.read<int>('occurred_at'),
      tzOffsetMin: r.read<int>('occurred_tz_offset_min'),
      rawReceivedAtMs: r.readNullable<int>('raw_rx'),
      isUserVerified: r.read<int>('is_user_verified') != 0,
      isDeleted: r.readNullable<int>('deleted_at') != null,
      categorySource: CategorySource.fromCode(
        r.read<String>('category_source'),
      ),
      merchantRaw: r.readNullable<String>('merchant_raw'),
      merchantNorm: r.readNullable<String>('merchant_norm'),
      counterpartyKind: r.readNullable<String>('counterparty_kind'),
      counterpartyValue: r.readNullable<String>('counterparty_value'),
      referenceNo: r.readNullable<String>('reference_no'),
      balanceAfterMinor: r.readNullable<int>('balance_after_minor'),
      // ignore: no_double_money (a confidence, 0..1, not money)
      parseConfidencePermille: confidence == null
          ? null
          : (confidence * 1000).round(),
      amountEstimated: r.read<int>('amount_estimated') != 0,
      fxRateE9: r.readNullable<int>('fx_rate_e9'),
      fxRateSource: FxRateSource.tryCode(
        r.readNullable<String>('fx_rate_source'),
      ),
      accountCurrency: accountCurrency,
      fxRateMissing: fxRateMissing,
      copyRxMs: copyRxMs,
    );
  }

  @override
  Future<List<TxnCandidate>> foreignTwinCandidates({
    required String institution,
    required String direction,
    required String originalCurrency,
    required int originalMinor,
    required int fromMs,
    required int toMs,
    bool includeRateMissing = false,
  }) => guardRead(() async {
    // FU-416: a row kept in the purchase's currency (no rate was known) is
    // the same purchase by its amount; only while its fxRateMissing item is
    // open (the user has not answered it).
    const missing =
        '(t.original_amount_minor IS NULL AND t.original_currency IS NULL '
        'AND t.currency = ?3 AND t.amount_minor = ?4 '
        'AND a.default_currency <> ?3 AND EXISTS (SELECT 1 FROM review_items '
        'i WHERE i.txn_id = t.id AND i.resolved_at IS NULL AND i.kind = ?8 '
        "AND json_valid(i.payload) AND json_extract(i.payload, '\$.reason') "
        '= ?9))';
    final rows = await _db
        .customSelect(
          'SELECT $_candidateColumns, a.default_currency AS acc_cur, '
          '$missing AS fx_missing, $_copyRx AS copy_rx $_candidateFrom '
          'WHERE a.institution_code = ?1 AND t.direction = ?2 '
          'AND ((t.original_currency = ?3 AND t.original_amount_minor = ?4 '
          'AND t.currency <> ?3) OR (?7 = 1 AND $missing)) '
          'AND t.occurred_at BETWEEN ?5 AND ?6 '
          'ORDER BY t.occurred_at, t.id LIMIT $_maxCandidates',
          variables: [
            Variable.withString(institution),
            Variable.withString(direction),
            Variable.withString(originalCurrency),
            Variable.withInt(originalMinor),
            Variable.withInt(fromMs),
            Variable.withInt(toMs),
            Variable.withInt(includeRateMissing ? 1 : 0),
            Variable.withString(ReviewKind.lowConfidence),
            Variable.withString(ReviewReason.fxRateMissing),
            Variable.withString(ReviewReason.crossChannelCopy),
          ],
          readsFrom: {
            _db.transactions,
            _db.accounts,
            _db.rawMessages,
            _db.reviewItems,
          },
        )
        .get();
    return [
      for (final r in rows)
        _candidate(
          r,
          accountCurrency: r.read<String>('acc_cur'),
          fxRateMissing: r.read<int>('fx_missing') != 0,
          copyRxMs: r.readNullable<int>('copy_rx'),
        ),
    ];
  });

  /// T-372 (FU-417): `received_at` of the newest raw merged into `t` as a
  /// copy (a `crossChannelCopy` mark; `?10` is its reason).
  static const String _copyRx =
      '(SELECT max(cr.received_at) FROM review_items ci '
      'JOIN raw_messages cr ON cr.id = ci.raw_message_id '
      'WHERE ci.txn_id = t.id AND ci.kind = ?8 AND json_valid(ci.payload) '
      "AND json_extract(ci.payload, '\$.reason') = ?10)";

  @override
  Future<Map<String, String>> assumedCurrencies() => guardRead(() async {
    final row =
        await (_db.select(_db.settings)
              ..where((s) => s.key.equals(keys.accountCurrencyAssumedKey)))
            .getSingleOrNull();
    return keys.Settings.accountCurrencyAssumed.parse(row?.value);
  });

  @override
  Future<void> writeAssumedCurrencies(
    Map<String, String> value, {
    required int atMs,
  }) => guardWrite(() async {
    if (value.isEmpty) {
      await (_db.delete(
        _db.settings,
      )..where((s) => s.key.equals(keys.accountCurrencyAssumedKey))).go();
      return;
    }
    await _db
        .into(_db.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(
            key: keys.accountCurrencyAssumedKey,
            value: keys.Settings.accountCurrencyAssumed.format(value),
            updatedAt: atMs,
          ),
        );
  });

  @override
  Future<AccountCurrencyFacts?> accountCurrencyFacts(String accountId) =>
      guardRead(() async {
        final r = await _db
            .customSelect(
              'SELECT a.default_currency AS cur, a.institution_code AS inst, '
              '(a.credit_limit_minor IS NOT NULL '
              'OR a.linked_account_id IS NOT NULL '
              'OR a.merged_into_id IS NOT NULL '
              'OR EXISTS (SELECT 1 FROM accounts c '
              'WHERE c.linked_account_id = a.id)) AS owned '
              'FROM accounts a WHERE a.id = ?1',
              variables: [Variable.withString(accountId)],
              readsFrom: {_db.accounts},
            )
            .getSingleOrNull();
        if (r == null) return null;
        final done =
            await (_db.select(_db.settings)..where(
                  (s) => s.key.equals(keys.Settings.accountReviewDone.name),
                ))
                .getSingleOrNull();
        final reviewed = keys.Settings.accountReviewDone
            .parse(done?.value)
            .contains(accountId);
        return AccountCurrencyFacts(
          currency: r.read<String>('cur'),
          institutionCode: r.readNullable<String>('inst'),
          userOwned: reviewed || r.read<int>('owned') != 0,
        );
      });

  @override
  Future<void> setAccountCurrency(
    String accountId,
    String currency, {
    required int atMs,
  }) => guardWrite(
    () => _db.customUpdate(
      'UPDATE accounts SET default_currency = ?2, updated_at = ?3 '
      'WHERE id = ?1',
      variables: [
        Variable.withString(accountId),
        Variable.withString(currency),
        Variable.withInt(atMs),
      ],
      updates: {_db.accounts},
    ),
  );

  /// Most rows one correction re-stores (a card's history); older ones past
  /// this stay as they are.
  static const int _maxRestoreRows = 5000;

  @override
  Future<List<RestoreCandidate>> restoreCandidates(
    String accountId,
  ) => guardRead(() async {
    // T-375 (D-101 2): income and transfer legs too, with their pair and
    // the pair's other leg (a deleted other leg reads as none).
    final rows = await _db
        .customSelect(
          'SELECT t.id, t.amount_minor, t.currency, '
          't.original_amount_minor, t.original_currency, t.occurred_at, '
          't.occurred_tz_offset_min, t.amount_estimated, t.fx_rate_e9, '
          't.fx_rate_source, t.is_user_verified, t.source, '
          '(EXISTS (SELECT 1 FROM offset_links o '
          'WHERE o.expense_txn_id = t.id OR o.source_txn_id = t.id) '
          'OR EXISTS (SELECT 1 FROM split_participants s '
          'WHERE s.expense_txn_id = t.id)) AS locked, '
          'EXISTS (SELECT 1 FROM review_items i WHERE i.txn_id = t.id '
          'AND i.resolved_at IS NULL AND i.kind = ?2 '
          "AND json_valid(i.payload) AND json_extract(i.payload, '\$.reason') "
          '= ?3) AS ask, '
          'p.id AS pair_id, p.kind AS pair_kind, ox.id AS other_id, '
          'ox.account_id AS other_account, ox.currency AS other_currency, '
          'ox.occurred_at AS other_at, '
          'ox.occurred_tz_offset_min AS other_tz '
          'FROM transactions t '
          'LEFT JOIN transfer_pairs p ON p.id = (SELECT q.id '
          'FROM transfer_pairs q WHERE q.out_txn_id = t.id '
          'OR q.in_txn_id = t.id ORDER BY q.id LIMIT 1) '
          'LEFT JOIN transactions ox ON ox.deleted_at IS NULL AND ox.id = '
          'CASE WHEN p.out_txn_id = t.id THEN p.in_txn_id '
          'ELSE p.out_txn_id END '
          'WHERE t.account_id = ?1 AND t.deleted_at IS NULL '
          "AND t.direction IN ('expense', 'refund', 'income', "
          "'transfer_out', 'transfer_in') "
          'ORDER BY t.occurred_at, t.id LIMIT $_maxRestoreRows',
          variables: [
            Variable.withString(accountId),
            Variable.withString(ReviewKind.lowConfidence),
            Variable.withString(ReviewReason.fxRateMissing),
          ],
          readsFrom: {
            _db.transactions,
            _db.transferPairs,
            _db.offsetLinks,
            _db.splitParticipants,
            _db.reviewItems,
          },
        )
        .get();
    return [
      for (final r in rows)
        RestoreCandidate(
          id: r.read<String>('id'),
          amount: Money.fromStorage(
            r.read<int>('amount_minor'),
            r.read<String>('currency'),
          ),
          original: _moneyOrNull(
            r.readNullable<int>('original_amount_minor'),
            r.readNullable<String>('original_currency'),
          ),
          occurredAtMs: r.read<int>('occurred_at'),
          tzOffsetMin: r.read<int>('occurred_tz_offset_min'),
          estimated: r.read<int>('amount_estimated') != 0,
          rateE9: r.readNullable<int>('fx_rate_e9'),
          rateSource: FxRateSource.tryCode(
            r.readNullable<String>('fx_rate_source'),
          ),
          userVerified: r.read<int>('is_user_verified') != 0,
          userTyped: _userTypedSources.contains(r.read<String>('source')),
          locked: r.read<int>('locked') != 0,
          hasOpenRateItem: r.read<int>('ask') != 0,
          pair: _restorePairOf(r),
        ),
    ];
  });

  /// T-375 (FU-457): sources whose amount the user typed or said.
  static const Set<String> _userTypedSources = {'manual', 'voice'};

  static RestorePair? _restorePairOf(QueryRow r) {
    final id = r.readNullable<String>('pair_id');
    if (id == null) return null;
    final otherId = r.readNullable<String>('other_id');
    final code = r.readNullable<String>('other_currency');
    return RestorePair(
      id: id,
      kind: r.read<String>('pair_kind'),
      otherId: otherId,
      otherAccountId: r.readNullable<String>('other_account'),
      otherCurrency: code == null ? null : Currency.tryOf(code),
      otherOccurredAtMs: r.readNullable<int>('other_at'),
      otherTzOffsetMin: r.readNullable<int>('other_tz'),
    );
  }

  @override
  Future<RestorePair?> transferPairOf(String txnId) => guardRead(() async {
    final r = await _db
        .customSelect(
          'SELECT p.id AS pair_id, p.kind AS pair_kind, ox.id AS other_id, '
          'ox.account_id AS other_account, ox.currency AS other_currency, '
          'ox.occurred_at AS other_at, '
          'ox.occurred_tz_offset_min AS other_tz '
          'FROM transfer_pairs p '
          'LEFT JOIN transactions ox ON ox.deleted_at IS NULL AND ox.id = '
          'CASE WHEN p.out_txn_id = ?1 THEN p.in_txn_id '
          'ELSE p.out_txn_id END '
          'WHERE p.out_txn_id = ?1 OR p.in_txn_id = ?1 '
          'ORDER BY p.id LIMIT 1',
          variables: [Variable.withString(txnId)],
          readsFrom: {_db.transactions, _db.transferPairs},
        )
        .getSingleOrNull();
    return r == null ? null : _restorePairOf(r);
  });

  @override
  Future<void> setTransferPairKind(String pairId, String kind) => guardWrite(
    () => _db.customUpdate(
      'UPDATE transfer_pairs SET kind = ?2 WHERE id = ?1',
      variables: [Variable.withString(pairId), Variable.withString(kind)],
      updates: {_db.transferPairs},
    ),
  );

  static Money? _moneyOrNull(int? minor, String? currency) =>
      minor == null || currency == null
      ? null
      : Money.fromStorage(minor, currency);

  @override
  Future<int> restoreFx(
    String txnId, {
    required Money amount,
    required Money? original,
    required bool estimated,
    required int? rateE9,
    required FxRateSource? rateSource,
    required int atMs,
  }) {
    final a = amount.toStorage();
    final o = original?.toStorage();
    return guardWrite(
      () => _txns.updateById(
        txnId,
        TransactionsCompanion(
          amountMinor: Value(a.minor),
          currency: Value(a.currency),
          originalAmountMinor: Value(o?.minor),
          originalCurrency: Value(o?.currency),
          amountEstimated: Value(estimated ? 1 : 0),
          fxRateE9: Value(rateE9),
          fxRateSource: Value(rateSource?.code),
          updatedAt: Value(atMs),
        ),
      ),
    );
  }

  @override
  Future<int> offsetLinkedMinor(String txnId) => guardRead(() async {
    final r = await _db
        .customSelect(
          'SELECT max('
          '(SELECT coalesce(sum(amount_minor), 0) FROM offset_links '
          'WHERE expense_txn_id = ?1), '
          '(SELECT coalesce(sum(amount_minor), 0) FROM offset_links '
          'WHERE source_txn_id = ?1)) AS m',
          variables: [Variable.withString(txnId)],
          readsFrom: {_db.offsetLinks},
        )
        .getSingle();
    return r.read<int>('m');
  });

  @override
  Future<int?> splitSharesMinor(String txnId) => guardRead(() async {
    final r = await _db
        .customSelect(
          'SELECT sum(share_minor) AS s FROM split_participants '
          'WHERE expense_txn_id = ?1',
          variables: [Variable.withString(txnId)],
          readsFrom: {_db.splitParticipants},
        )
        .getSingle();
    return r.read<int?>('s');
  });

  @override
  Future<int> resolveOpenReviewsOf({
    required String txnId,
    required String reason,
    required String resolution,
    required int atMs,
  }) => guardWrite(
    () => _db.customUpdate(
      'UPDATE review_items SET resolved_at = ?2, resolution = ?3 '
      'WHERE txn_id = ?1 AND resolved_at IS NULL AND kind = ?4 '
      "AND json_valid(payload) AND json_extract(payload, '\$.reason') = ?5",
      variables: [
        Variable.withString(txnId),
        Variable.withInt(atMs),
        Variable.withString(resolution),
        Variable.withString(ReviewKind.lowConfidence),
        Variable.withString(reason),
      ],
      updates: {_db.reviewItems},
    ),
  );

  @override
  Future<int?> dailyRateE9({
    required String base,
    required String quote,
    required int notBeforeMs,
  }) => guardRead(() async {
    if (base == quote) return null;
    final r = await _db
        .customSelect(
          'SELECT base, rate_e9 FROM fx_rates '
          'WHERE ((base = ?1 AND quote = ?2) OR (base = ?2 AND quote = ?1)) '
          'AND as_of >= ?3 ORDER BY (base = ?2) LIMIT 1',
          variables: [
            Variable.withString(base),
            Variable.withString(quote),
            Variable.withInt(notBeforeMs),
          ],
          readsFrom: {_db.fxRates},
        )
        .getSingleOrNull();
    if (r == null) return _crossRateE9(base, quote, notBeforeMs);
    final rate = r.read<int>('rate_e9');
    return r.read<String>('base') == base ? rate : inverseRateE9(rate);
  });

  /// BUG-027: the feed is quoted against one base (USD, `fx.base`), so EUR
  /// -> EGP has no row of its own. Derive it through a common base C that
  /// has both rows, both fresh enough: (C -> quote) / (C -> base), one
  /// rounding (half up, as [inverseRateE9]). Null when there is no such C.
  Future<int?> _crossRateE9(String base, String quote, int notBeforeMs) async {
    final r = await _db
        .customSelect(
          'SELECT a.rate_e9 AS to_base, b.rate_e9 AS to_quote '
          'FROM fx_rates a JOIN fx_rates b ON b.base = a.base '
          'WHERE a.quote = ?1 AND b.quote = ?2 '
          'AND a.as_of >= ?3 AND b.as_of >= ?3 '
          'ORDER BY min(a.as_of, b.as_of) DESC, a.base LIMIT 1',
          variables: [
            Variable.withString(base),
            Variable.withString(quote),
            Variable.withInt(notBeforeMs),
          ],
          readsFrom: {_db.fxRates},
        )
        .getSingleOrNull();
    if (r == null) return null;
    final toBase = r.read<int>('to_base');
    final toQuote = r.read<int>('to_quote');
    if (toBase <= 0 || toQuote <= 0) return null;
    final q = roundDiv(
      BigInt.from(toQuote) * BigInt.from(1000000000),
      BigInt.from(toBase),
      MoneyRounding.halfAwayFromZero,
    );
    if (q <= BigInt.zero || q > BigInt.from(maxFxRateE9)) return null;
    return q.toInt();
  }

  @override
  Future<void> insertResolvedReview({
    required String id,
    required String kind,
    required String resolution,
    required int atMs,
    String? rawMessageId,
    String? txnId,
    Map<String, Object?>? payload,
  }) => guardWrite(
    () => _db
        .into(_db.reviewItems)
        .insert(
          ReviewItemsCompanion.insert(
            id: id,
            kind: kind,
            rawMessageId: Value(rawMessageId),
            txnId: Value(txnId),
            payload: Value(payload == null ? null : jsonEncode(payload)),
            createdAt: atMs,
            resolvedAt: Value(atMs),
            resolution: Value(resolution),
          ),
        ),
  );

  @override
  Future<bool> categoryExists(String id) => guardRead(() async {
    final r = await _db
        .customSelect(
          'SELECT 1 AS x FROM categories WHERE id = ?1 AND is_archived = 0',
          variables: [Variable.withString(id)],
          readsFrom: {_db.categories},
        )
        .getSingleOrNull();
    return r != null;
  });

  @override
  Future<void> insertTxn(TxnInsert t) {
    final amount = t.amount.toStorage();
    final original = t.originalAmount?.toStorage();
    return _txns.insert(
      TransactionsCompanion.insert(
        id: t.id,
        accountId: t.accountId,
        rawMessageId: Value(t.rawMessageId),
        source: t.source.code,
        direction: t.direction.code,
        status: Value(t.status.code),
        amountMinor: amount.minor,
        currency: amount.currency,
        originalAmountMinor: Value(original?.minor),
        originalCurrency: Value(original?.currency),
        occurredAt: t.occurredAtMs,
        occurredTzOffsetMin: t.tzOffsetMin,
        merchantRaw: Value(t.merchantRaw),
        merchantNorm: Value(t.merchantNorm),
        catalogMerchantId: Value(t.catalogMerchantId),
        counterpartyKind: Value(t.counterpartyKind),
        counterpartyValue: Value(t.counterpartyValue),
        categoryId: Value(t.categoryId),
        categorySource: t.categorySource.code,
        isUserVerified: Value(t.isUserVerified ? 1 : 0),
        referenceNo: Value(t.referenceNo),
        balanceAfterMinor: Value(t.balanceAfterMinor),
        templateId: Value(t.templateId),
        parseConfidence: Value(_confidence(t.parseConfidencePermille)),
        dedupeKey: Value(t.dedupeKey),
        amountEstimated: Value(t.amountEstimated ? 1 : 0),
        fxRateE9: Value(t.fxRateE9),
        fxRateSource: Value(t.fxRateSource?.code),
        feeType: Value(t.feeType),
        createdAt: t.createdAtMs,
        updatedAt: t.createdAtMs,
      ),
    );
  }

  @override
  Future<void> insertExchangePair({
    required String id,
    required String outTxnId,
    required String inTxnId,
    required int createdAtMs,
  }) async {
    await TransferPairsDao(_db).insert(
      TransferPairsCompanion.insert(
        id: id,
        outTxnId: outTxnId,
        inTxnId: Value(inTxnId),
        kind: TransferPairKind.fxConversion,
        createdAt: createdAtMs,
      ),
    );
    for (final leg in [outTxnId, inTxnId]) {
      final n = await guardWrite(
        () => _db.customUpdate(
          'UPDATE transactions SET is_internal = 1, transfer_pair_id = ?2, '
          'updated_at = ?3 WHERE id = ?1 AND deleted_at IS NULL '
          'AND transfer_pair_id IS NULL',
          variables: [
            Variable.withString(leg),
            Variable.withString(id),
            Variable.withInt(createdAtMs),
          ],
          updates: {_db.transactions},
        ),
      );
      // Exactly one row: the leg this savepoint just inserted.
      if (n != 1) throw DbWriteException(DbWriteException.constraint);
    }
  }

  @override
  Future<String?> exchangeInLegOf(String outTxnId) => guardRead(() async {
    final row = await _db
        .customSelect(
          'SELECT p.in_txn_id AS in_id FROM transfer_pairs p '
          'JOIN transactions o ON o.id = p.out_txn_id '
          'JOIN transactions i ON i.id = p.in_txn_id '
          "WHERE p.out_txn_id = ?1 AND p.kind IN ('fx_conversion', "
          "'cross_currency') AND o.deleted_at IS NULL "
          'AND i.deleted_at IS NULL',
          variables: [Variable.withString(outTxnId)],
          readsFrom: {_db.transferPairs, _db.transactions},
        )
        .getSingleOrNull();
    return row?.read<String>('in_id');
  });

  @override
  Future<void> recordCrossChannelCopy({
    required String id,
    required String rawMessageId,
    required String txnId,
    required String source,
    required int atMs,
    String? statusClass,
  }) => guardWrite(
    () => _db
        .into(_db.reviewItems)
        .insert(
          ReviewItemsCompanion.insert(
            id: id,
            kind: ReviewKind.lowConfidence,
            rawMessageId: Value(rawMessageId),
            txnId: Value(txnId),
            payload: Value(
              jsonEncode({
                'reason': ReviewReason.crossChannelCopy,
                'source': source,
                'statusClass': ?statusClass,
              }),
            ),
            createdAt: atMs,
            resolvedAt: Value(atMs),
            resolution: const Value(ReviewReason.crossChannelCopyResolution),
          ),
        ),
  );

  @override
  Future<bool> hasCrossChannelCopy(
    String txnId,
    String source, {
    String? statusClass,
  }) => guardRead(() async {
    final row = await _db
        .customSelect(
          'SELECT 1 AS x FROM review_items WHERE txn_id = ?1 '
          'AND kind = ?2 AND resolution = ?3 AND json_valid(payload) '
          "AND json_extract(payload, '\$.reason') = ?4 "
          "AND json_extract(payload, '\$.source') = ?5 "
          "AND (?6 IS NULL OR json_extract(payload, '\$.statusClass') IS NULL "
          "OR json_extract(payload, '\$.statusClass') = ?6) LIMIT 1",
          variables: [
            Variable.withString(txnId),
            Variable.withString(ReviewKind.lowConfidence),
            Variable.withString(ReviewReason.crossChannelCopyResolution),
            Variable.withString(ReviewReason.crossChannelCopy),
            Variable.withString(source),
            Variable<String>(statusClass),
          ],
          readsFrom: {_db.reviewItems},
        )
        .getSingleOrNull();
    return row != null;
  });

  @override
  Future<BalanceJumpFacts?> balanceJumpFacts({
    required String accountId,
    required String currency,
    required int asOfMs,
    required int lookbackMs,
  }) => guardRead(() async {
    final acc = await _db
        .customSelect(
          'SELECT kind, linked_account_id FROM accounts '
          'WHERE id = ?1 AND merged_into_id IS NULL',
          variables: [Variable.withString(accountId)],
          readsFrom: {_db.accounts},
        )
        .getSingleOrNull();
    if (acc == null) return null;
    final kind = acc.read<String>('kind');
    if (kind == 'credit' || kind == 'bnpl') return null;
    final prev = await _db
        .customSelect(
          'SELECT balance_minor, as_of FROM account_balances '
          'WHERE account_id = ?1 AND currency = ?2',
          variables: [
            Variable.withString(accountId),
            Variable.withString(currency),
          ],
          readsFrom: {_db.accountBalances},
        )
        .getSingleOrNull();
    final prevMinor = prev?.readNullable<int>('balance_minor');
    final prevAt = prev?.read<int>('as_of');
    if (prevMinor == null || prevAt == null || prevAt >= asOfMs) return null;
    // The ledger: the account, the account it is linked to, and every
    // live card linked to either (T-266: one ledger, counted once).
    final root = acc.readNullable<String>('linked_account_id') ?? accountId;
    final eff = await _db
        .customSelect(
          'SELECT COALESCE(SUM(CASE '
          "WHEN direction IN ('income','refund','transfer_in') "
          'THEN amount_minor '
          "WHEN direction IN ('expense','fee','transfer_out') "
          'THEN -amount_minor ELSE 0 END), 0) AS eff '
          'FROM transactions WHERE currency = ?1 '
          "AND deleted_at IS NULL AND status = 'posted' "
          'AND occurred_at > ?2 AND occurred_at <= ?3 '
          'AND account_id IN (SELECT id FROM accounts WHERE id = ?4 '
          'OR (linked_account_id = ?4 AND merged_into_id IS NULL))',
          variables: [
            Variable.withString(currency),
            Variable.withInt(prevAt),
            Variable.withInt(asOfMs),
            Variable.withString(root),
          ],
          readsFrom: {_db.transactions, _db.accounts},
        )
        .getSingle();
    final foreign = await _db
        .customSelect(
          'SELECT EXISTS (SELECT 1 FROM transactions WHERE currency <> ?1 '
          "AND direction IN ('income','transfer_in') AND is_internal = 0 "
          "AND deleted_at IS NULL AND status = 'posted' "
          'AND occurred_at > ?2 AND occurred_at <= ?3) AS f',
          variables: [
            Variable.withString(currency),
            Variable.withInt(asOfMs - lookbackMs),
            Variable.withInt(asOfMs),
          ],
          readsFrom: {_db.transactions},
        )
        .getSingle();
    return BalanceJumpFacts(
      egpPerUnitE9: await _egpPerUnitE9(currency),
      previousMinor: prevMinor,
      countedEffectMinor: eff.read<int>('eff'),
      foreignCredit: foreign.read<int>('f') != 0,
    );
  });

  /// FU-366: 1 [currency] in EGP (rate / 1e9), from the direct row or the
  /// inverse of the EGP row; null when neither is stored.
  Future<int?> _egpPerUnitE9(String currency) async {
    if (currency == 'EGP') return null;
    final r = await _db
        .customSelect(
          'SELECT base, quote, rate_e9 FROM fx_rates '
          "WHERE (base = ?1 AND quote = 'EGP') "
          "OR (base = 'EGP' AND quote = ?1) "
          "ORDER BY (base = 'EGP') LIMIT 1",
          variables: [Variable.withString(currency)],
          readsFrom: {_db.fxRates},
        )
        .getSingleOrNull();
    if (r == null) return null;
    final rate = r.read<int>('rate_e9');
    if (rate <= 0) return null;
    if (r.read<String>('base') == currency) return rate;
    final inv =
        (BigInt.from(1000000000) * BigInt.from(1000000000)) ~/
        BigInt.from(rate);
    return inv > BigInt.zero && inv <= BigInt.from(9007199254740991)
        ? inv.toInt()
        : null;
  }

  @override
  Future<int> updateTxn(String txnId, TxnPatch p, {required int atMs}) {
    Value<T> v<T extends Object>(T? x) =>
        x == null ? Value<T>.absent() : Value<T>(x);
    final amount = p.amount?.toStorage();
    final original = p.originalAmount?.toStorage();
    return _txns.updateById(
      txnId,
      TransactionsCompanion(
        accountId: v(p.accountId),
        status: v(p.status?.code),
        amountMinor: v(amount?.minor),
        currency: v(amount?.currency),
        originalAmountMinor: v(original?.minor),
        originalCurrency: v(original?.currency),
        merchantRaw: v(p.merchantRaw),
        merchantNorm: v(p.merchantNorm),
        counterpartyKind: v(p.counterpartyKind),
        counterpartyValue: v(p.counterpartyValue),
        referenceNo: v(p.referenceNo),
        balanceAfterMinor: v(p.balanceAfterMinor),
        parseConfidence: v(_confidence(p.parseConfidencePermille)),
        categoryId: v(p.categoryId),
        categorySource: v(p.categorySource?.code),
        catalogMerchantId: v(p.catalogMerchantId),
        dedupeKey: v(p.dedupeKey),
        amountEstimated: p.confirmFx == null
            ? const Value.absent()
            : const Value(0),
        fxRateE9: v(p.confirmFx),
        fxRateSource: p.confirmFx == null
            ? const Value.absent()
            : Value(FxRateSource.bank.code),
        updatedAt: Value(atMs),
      ),
    );
  }

  // ignore: no_double_money (a confidence, 0..1, not money)
  static double? _confidence(int? permille) =>
      // ignore: no_double_money (a confidence, 0..1, not money)
      permille == null ? null : permille.clamp(0, 1000) / 1000;

  @override
  Future<void> insertReview({
    required String id,
    required String kind,
    required int createdAtMs,
    String? rawMessageId,
    String? txnId,
    Map<String, Object?>? payload,
  }) => _reviews.insert(
    id: id,
    kind: kind,
    rawMessageId: rawMessageId,
    txnId: txnId,
    payload: payload,
    createdAt: createdAtMs,
  );

  @override
  Future<List<StoredRaw>> rawsToReparse({
    required int registryVersion,
    required String afterId,
    required int limit,
  }) => guardRead(() async {
    final rows = await _db
        .customSelect(
          'SELECT id, channel, sender, body, received_at, sim_slot, '
          'parse_status, template_id, template_version, registry_version '
          'FROM raw_messages WHERE id > ?1 '
          "AND channel IN ('sms', 'notification', 'shortcut_message', "
          "'apple_pay') "
          "AND (parse_status = 'reparse_pending' "
          "OR (parse_status IN ('review', 'parsed') "
          'AND registry_version < ?2)) '
          'ORDER BY id LIMIT ?3',
          variables: [
            Variable.withString(afterId),
            Variable.withInt(registryVersion),
            Variable.withInt(limit),
          ],
          readsFrom: {_db.rawMessages},
        )
        .get();
    return [
      for (final r in rows)
        StoredRaw(
          id: r.read<String>('id'),
          channel: r.read<String>('channel'),
          sender: r.readNullable<String>('sender'),
          body: r.read<String>('body'),
          receivedAtMs: r.read<int>('received_at'),
          simSlot: r.readNullable<int>('sim_slot'),
          parseStatus: r.read<String>('parse_status'),
          templateId: r.readNullable<String>('template_id'),
          templateVersion: r.readNullable<int>('template_version'),
          registryVersion: r.read<int>('registry_version'),
        ),
    ];
  });

  @override
  Future<bool> promoteRaw(PromoteRaw p) => guardWrite(() async {
    final changed = await _db.customUpdate(
      'UPDATE raw_messages SET parse_status = ?3, registry_version = ?4, '
      'institution_code = coalesce(?5, institution_code), '
      'template_id = coalesce(?6, template_id), '
      'template_version = coalesce(?7, template_version) '
      'WHERE id = ?1 AND parse_status = ?2',
      variables: [
        Variable.withString(p.id),
        Variable.withString(p.fromStatus),
        Variable.withString(p.toStatus),
        Variable.withInt(p.registryVersion),
        Variable<String>(p.institutionCode),
        Variable<String>(p.templateId),
        Variable<int>(p.templateVersion),
      ],
      updates: {_db.rawMessages},
    );
    if (changed != 1) return false;
    if (p.fromStatus == 'review' && p.toStatus == 'parsed') {
      await _db.customUpdate(
        "UPDATE review_items SET resolved_at = ?2, resolution = 'reparsed' "
        'WHERE raw_message_id = ?1 AND resolved_at IS NULL',
        variables: [Variable.withString(p.id), Variable.withInt(p.atMs)],
        updates: {_db.reviewItems},
      );
    }
    return true;
  });

  @override
  Future<ReparseTarget?> txnOfRaw(String rawId) => guardRead(() async {
    final rows = await _db
        .customSelect(
          'SELECT $_candidateColumns, '
          '(t.transfer_pair_id IS NOT NULL OR t.is_internal = 1) AS linked '
          '$_candidateFrom WHERE t.raw_message_id = ?1 '
          'ORDER BY t.id LIMIT 1',
          variables: [Variable.withString(rawId)],
          readsFrom: {_db.transactions, _db.accounts, _db.rawMessages},
        )
        .get();
    if (rows.isEmpty) return null;
    return ReparseTarget(
      _candidate(rows.single),
      linked: rows.single.read<int>('linked') != 0,
    );
  });

  @override
  Future<String?> parentTxnIdOfRaw(String rawId) => guardRead(() async {
    final rows = await _db
        .customSelect(
          'SELECT t.id FROM transactions t WHERE t.raw_message_id = ?1 '
          "AND t.direction <> 'fee' AND t.deleted_at IS NULL "
          'ORDER BY t.id LIMIT 1',
          variables: [Variable.withString(rawId)],
          readsFrom: {_db.transactions},
        )
        .get();
    return rows.isEmpty ? null : rows.first.read<String>('id');
  });

  @override
  Future<void> upsertFeeNote({
    required String txnId,
    required Money fee,
    required String feeType,
  }) => FeeNotesDao(_db).upsert(txnId: txnId, fee: fee, feeType: feeType);

  @override
  Future<bool> upsertFeeNoteUnlessUserOwned({
    required String txnId,
    required Money fee,
    required String feeType,
  }) async {
    final dao = FeeNotesDao(_db);
    if (await dao.byTxn(txnId) != null) return false;
    final parent = await TransactionsDao(_db).byId(txnId);
    if (parent == null || parent.isUserVerified == 1) return false;
    await dao.upsert(txnId: txnId, fee: fee, feeType: feeType);
    return true;
  }

  @override
  Future<int> retypeFeeRows(
    String rawId,
    String feeType, {
    required int atMs,
  }) => guardWrite(
    () => _db.customUpdate(
      'UPDATE transactions SET fee_type = ?2, updated_at = ?3 '
      "WHERE raw_message_id = ?1 AND direction = 'fee' "
      "AND (fee_type IS NULL OR fee_type = 'other') AND is_user_verified = 0 "
      'AND deleted_at IS NULL',
      variables: [
        Variable.withString(rawId),
        Variable.withString(feeType),
        Variable.withInt(atMs),
      ],
      updates: {_db.transactions},
    ),
  );

  @override
  Future<List<String>> oldDueOfferTxns(String rawId) => guardRead(() async {
    final rows = await _db
        .customSelect(
          'SELECT t.id FROM transactions t WHERE t.raw_message_id = ?1 '
          'AND t.deleted_at IS NULL AND t.is_user_verified = 0 '
          "AND t.source IN ('sms', 'notification', 'shortcut', 'apple_pay') "
          "AND t.direction IN ('expense', 'fee') "
          "AND t.category_source <> 'user' AND t.note IS NULL "
          'AND t.transfer_pair_id IS NULL AND t.is_internal = 0 '
          'AND NOT EXISTS (SELECT 1 FROM split_participants s '
          'WHERE s.expense_txn_id = t.id) '
          'AND NOT EXISTS (SELECT 1 FROM recurring_occurrences ro '
          'WHERE ro.txn_id = t.id) '
          'AND NOT EXISTS (SELECT 1 FROM offset_links o '
          'WHERE o.expense_txn_id = t.id OR o.source_txn_id = t.id) '
          'AND NOT EXISTS (SELECT 1 FROM review_items i WHERE i.txn_id = t.id '
          "AND json_valid(i.payload) AND json_extract(i.payload, '\$.reason') "
          '= ?2) '
          'ORDER BY t.id',
          variables: [
            Variable.withString(rawId),
            Variable.withString(ReviewReason.oldDueNotice),
          ],
          readsFrom: {
            _db.transactions,
            _db.splitParticipants,
            _db.offsetLinks,
            _db.recurringOccurrences,
            _db.reviewItems,
          },
        )
        .get();
    return [for (final r in rows) r.read<String>('id')];
  });
}
