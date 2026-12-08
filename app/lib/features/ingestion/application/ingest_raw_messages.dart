// T-046: IngestRawMessages, the single path from a raw message to a stored
// transaction (design note in docs/04-tasks/tasks/T-046.md; parsing-engine
// §6; BR-ING-02, NFR-REL-01).
//
// Order: parse every message before the transaction (pure; never on the
// DB). Then ONE write transaction per batch (`BEGIN IMMEDIATE`): step 0
// reads the capture controls and builds the Guard; each message runs in its
// own savepoint (Guard re-check → stage-0 drop → dedupe 1 → disposition →
// dedupe 2 → pending/settled → account → categorize → insert raw + txn →
// balance → review items → hooks). Commit, then emit events, then return;
// the caller acks `ackable` only after this returned.
//
// Privacy: nothing here logs or prints. No outcome, exception, review
// payload or diag code carries a body, sender, last-4, merchant or amount
// (review payloads hold ids, reason codes, confidence and typed amounts the
// user is asked to confirm).

import 'dart:convert';

import 'package:crypto/crypto.dart' show sha256;
import 'package:zaghlol_domain/zaghlol_domain.dart';
// T-075's `CategorySource` is mapped to the stored one by code.
import 'package:zaghlol_parsing/zaghlol_parsing.dart' hide CategorySource;

import '../../../core/db/daos/review_items_dao.dart'
    show ReviewKind, ReviewReason;
import '../../../core/db/db_errors.dart';
import '../../../core/settings/settings_keys.dart'
    show AccountCurrencyAssumedCodec;
import '../../accounts/domain/account.dart';
import '../../accounts/domain/accounts_repository.dart';
import '../../categorization/domain/categorize_input.dart';
import '../../transactions/domain/transaction.dart';
import '../domain/body_hash.dart';
import '../domain/currency_evidence.dart';
import '../domain/ingest_policy.dart';
import '../domain/ingest_ports.dart';
import '../domain/ingest_records.dart';
import '../domain/ingest_rules.dart';
import '../domain/ingest_types.dart';
import 'ingest_store_port.dart';

/// Largest batch one call accepts (the spool drains 20; native caps 100).
const int kMaxIngestBatch = 100;

/// `raw_messages.parse_status` values.
abstract final class RawStatus {
  static const String parsed = 'parsed';
  static const String review = 'review';
  static const String reparsePending = 'reparse_pending';
}

/// Diag codes (fixed set, design note §12).
abstract final class IngestDiag {
  static const String dupHash = 'ING_DUP_HASH';

  /// The `body_hash` unique index caught a copy the dedupe-1 read missed
  /// (should not happen inside BEGIN IMMEDIATE; the backstop).
  static const String dupRace = 'ING_DUP_RACE';
  static const String mergeCrossChannel = 'ING_MERGE_XCH';
  static const String mergePending = 'ING_MERGE_PENDING';
  static const String messageFailed = 'ING_MSG_FAILED';
  static const String configInvalid = 'ING_CONFIG_INVALID';

  /// CR-1/F2: a message that failed alone was stored for review.
  static const String quarantined = 'ING_QUARANTINED';

  /// CR-1/F2: a message could not be stored even alone (kept in the spool).
  static const String kept = 'ING_KEPT';

  /// `ING_DROP_<REASON>` with the drop reason upper-cased.
  static String drop(String reason) => 'ING_DROP_${reason.toUpperCase()}';
}

typedef IngestClock = DateTime Function();
typedef IngestIdGenerator = String Function();

final class IngestRawMessages {
  IngestRawMessages({
    required this._store,
    required this._pipeline,
    required this._guardBase,
    required this._accounts,
    required this._newCategorizer,
    required this._newId,
    IngestClock? clock,
    LocalZone? zone,
    this._cycleKeyOf,
    List<PostPersistHook> hooks = const [],
    this._cardNoticeHook = const NoopCardNoticeHook(),
    this._diag = const NoDiag(),
    this._events,
  }) : _now = clock ?? DateTime.now,
       _zone = zone ?? const _UtcZone(),
       _hooks = List.unmodifiable(hooks);

  final IngestStorePort _store;
  final ParsingPipeline _pipeline;
  final GuardConfigSource _guardBase;
  final AccountsRepository _accounts;
  final CategorizerFactory _newCategorizer;
  final IngestIdGenerator _newId;
  final IngestClock _now;
  final LocalZone _zone;
  final CycleKeyOf? _cycleKeyOf;
  final List<PostPersistHook> _hooks;
  final CardNoticeHook _cardNoticeHook;
  final DiagSink _diag;
  final DomainEventBus? _events;

  List<int>? _baseBytes;
  GuardConfig? _baseConfig;
  final List<(List<int>, CaptureGuard)> _guardCache = [];
  CaptureGuard? _baseGuard;

  /// The payday schedule in force (T-051): `payday_eras`, reconciled with
  /// `payday_day` as `PaydayScheduleStore` does.
  PaydaySchedule _scheduleOf(BatchContext ctx) {
    final ms = _nowMs();
    return PaydaySchedule.resolve(
      erasJson: ctx.paydayEras,
      paydayDay: paydayDayOf(ctx.paydayDay),
      today: CivilDate.fromLocalMs(ms, _zone.offsetAtInstant(ms)),
    );
  }

  int _nowMs() => _now().toUtc().millisecondsSinceEpoch;

  /// Ingests [batch] in one write transaction. Throws [IngestBatchFailed]
  /// when nothing of it may be acked (CONFIG_INVALID, a transient database
  /// failure, an oversized batch).
  ///
  /// CR-1/F2: when the batch transaction fails with an error that is not
  /// transient, its messages are retried one per transaction, and one that
  /// still fails is stored alone for review (`ingestFailed`), so one poison
  /// message never blocks the others or the spool behind them. A message
  /// that can't be stored even that way is left out of `ackable` (kept in
  /// the spool, never deleted) and listed in [IngestBatchResult.kept].
  Future<IngestBatchResult> call(List<IncomingMessage> batch) async {
    if (batch.isEmpty) return IngestBatchResult.empty;
    if (batch.length > kMaxIngestBatch) {
      throw IngestBatchFailed(IngestBatchFailed.tooLarge);
    }
    // §9: an unusable base stops the batch before the transaction; nothing
    // is acked, so a build defect can't delete captured messages.
    if (batch.any((m) => m.origin.isBackground) && _base() == null) {
      _diag.count(IngestDiag.configInvalid, 1);
      throw IngestBatchFailed(IngestBatchFailed.configInvalid);
    }
    // Pure work outside the transaction (§2a, §2b).
    final prepared = [for (final m in batch) _prepare(m)];
    // §8: one categorizer per batch, made before BEGIN.
    final categorizer = await _guarded(_newCategorizer);
    final _BatchState state;
    try {
      state = await _run(prepared, categorizer);
    } on IngestBatchFailed catch (e) {
      if (!_isolatable(e)) rethrow;
      return _isolate(batch, prepared, categorizer, e.code);
    }
    // Committed.
    return _finish(batch, state);
  }

  /// Failures a per-message retry can get past (a defect or an unstorable
  /// message). Transient and configuration failures can't.
  static bool _isolatable(IngestBatchFailed e) =>
      !e.isTransient &&
      e.code != IngestBatchFailed.configInvalid &&
      e.code != IngestBatchFailed.tooLarge;

  /// Runs [body], mapping every error to an [IngestBatchFailed] code (never
  /// the error's text).
  static Future<T> _guarded<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on IngestBatchFailed {
      rethrow;
    } on DbWriteException catch (e) {
      throw IngestBatchFailed(
        e.code == DbWriteException.writeFailed
            ? IngestBatchFailed.writeFailed
            : IngestBatchFailed.unstorable,
      );
    } on DbReadException {
      throw IngestBatchFailed(IngestBatchFailed.readFailed);
    } on Object {
      throw IngestBatchFailed(IngestBatchFailed.internal);
    }
  }

  /// One write transaction over [prepared] (§2, §10).
  Future<_BatchState> _run(
    List<_Prepared> prepared,
    Categorizer categorizer,
  ) async {
    final state = _BatchState();
    await _guarded(
      () => _store.inWriteTransaction(() async {
        final ctx = await _store.readContext();
        state.schedule = _scheduleOf(ctx);
        final guard = _guardFor(ctx);
        final scope = _BatchScope(
          ctx,
          _LabelLanguage.of(ctx.language),
          categorizer,
          prepared,
        );
        for (final p in prepared) {
          if (state.outcomes.containsKey(p.m.deliveryId)) continue;
          final local = _Changes();
          final outcome = await _one(p, scope, guard, local);
          state.outcomes[p.m.deliveryId] = outcome;
          state.changes.addAll(local);
        }
      }),
    );
    return state;
  }

  /// CR-1/F2: one transaction per message; a message that still fails is
  /// quarantined (stored alone for review); one that can't be stored even
  /// so is kept in the spool. A transient failure stops here: what already
  /// committed is published, nothing is acked, and its re-delivery is a
  /// `duplicate`.
  Future<IngestBatchResult> _isolate(
    List<IncomingMessage> batch,
    List<_Prepared> prepared,
    Categorizer categorizer,
    String batchCode,
  ) async {
    final total = _BatchState();
    final kept = <String>[];
    try {
      for (final p in prepared) {
        final id = p.m.deliveryId;
        if (total.outcomes.containsKey(id) || kept.contains(id)) continue;
        _BatchState one;
        try {
          // A batch of one already failed alone.
          if (prepared.length == 1) throw IngestBatchFailed(batchCode);
          one = await _run([p], categorizer);
        } on IngestBatchFailed catch (e) {
          if (!_isolatable(e)) rethrow;
          try {
            one = await _quarantine(p, e.code);
          } on IngestBatchFailed catch (e2) {
            if (!_isolatable(e2)) rethrow;
            _diag.count(IngestDiag.kept, 1);
            kept.add(id);
            continue;
          }
        }
        total.addAll(one);
      }
    } on IngestBatchFailed {
      if (total.outcomes.isNotEmpty) _finish(batch, total, kept: kept);
      rethrow;
    }
    return _finish(batch, total, kept: kept);
  }

  /// Stores [p] alone as raw `review` + an `unrecognized` item (`reason:
  /// ingestFailed`, [code] only), in its own transaction. The Guard
  /// re-check, the stage-0 drop and dedupe 1 still come first (an OTP is
  /// never stored; a committed copy stays a duplicate). No account,
  /// categorizer, merge or hook runs.
  Future<_BatchState> _quarantine(_Prepared p, String code) async {
    final state = _BatchState();
    await _guarded(
      () => _store.inWriteTransaction(() async {
        final ctx = await _store.readContext();
        state.schedule = _scheduleOf(ctx);
        final local = _Changes();
        final pre = await _precheck(p, _guardFor(ctx), local);
        IngestOutcome outcome;
        if (pre != null) {
          outcome = pre;
        } else {
          try {
            outcome = await _store.inSavepoint(
              () => _storeFailed(p, p.result, code),
            );
            local.diag(IngestDiag.quarantined);
          } on _RaceLost {
            outcome = const IngestDuplicate();
          }
        }
        state.outcomes[p.m.deliveryId] = outcome;
        state.changes.addAll(local);
      }),
    );
    return state;
  }

  // ---------------------------------------------------------------------
  // T-076: re-parse of a stored message.

  /// Parses the stored [row] again with the current registry and applies
  /// what changed, in one write transaction. Skips the Guard and dedupe 1
  /// (the row is already stored); dedupe 2 and the pending/settled merge
  /// still apply. Rules:
  /// - `review` / `reparse_pending` row that now parses into a transaction
  ///   (or a balance notice): the SAME raw row becomes `parsed` (its open
  ///   review items resolve) and the normal pipeline writes the
  ///   transaction. Anything that would again end in review, or still has
  ///   no handler, changes nothing and creates no review item (FU-109:
  ///   a personal-origin message never enters review; the origin is not
  ///   stored, so a re-parse never creates review items itself). A match
  ///   in the pending/settled merge only promotes the raw row: the matched
  ///   transaction (amount, status, fields) is never written in re-parse
  ///   mode, so no review item comes from the merge either.
  /// - `parsed` row whose template changed: only the NULL fields of its
  ///   transaction are filled (the cross-channel attach rule), and only
  ///   when that transaction is live, not user-verified, not part of a
  ///   transfer pair and consistent with the new parse. Amount, direction,
  ///   status and category are never changed.
  /// - `parsed` row that now reads as a card due notice (T-250): see
  ///   [_reparseNotice]; at most a Remove/Keep review item, once.
  /// - A user-verified or deleted transaction is never written.
  /// - Nothing is ever deleted.
  /// A row the user or another engine changed since it was read is skipped
  /// (the status guard of [IngestStorePort.promoteRaw]).
  Future<ReparseResult> reparse(StoredRaw row) async {
    final p = _prepare(
      IncomingMessage(
        deliveryId: row.id,
        channel: row.channel,
        source: row.sender ?? '',
        body: row.body,
        receivedAtMs: row.receivedAtMs,
        simSlot: row.simSlot,
        origin: MessageOrigin.reparse,
      ),
      existing: row,
    );
    final categorizer = await _guarded(_newCategorizer);
    final state = _BatchState();
    var outcome = ReparseOutcome.unchanged;
    await _guarded(
      () => _store.inWriteTransaction(() async {
        final ctx = await _store.readContext();
        state.schedule = _scheduleOf(ctx);
        final scope = _BatchScope(
          ctx,
          _LabelLanguage.of(ctx.language),
          categorizer,
          [p],
        );
        final local = _Changes();
        try {
          outcome = await _store.inSavepoint(
            () => _reparseOne(p, row, scope, local),
          );
          state.changes.addAll(local);
        } on _RaceLost {
          outcome = ReparseOutcome.skipped;
        }
      }),
    );
    final done = _finish(const [], state);
    return ReparseResult(outcome, done.changedTxnIds);
  }

  Future<ReparseOutcome> _reparseOne(
    _Prepared p,
    StoredRaw row,
    _BatchScope b,
    _Changes local,
  ) async {
    final result = p.result;
    final registryVersion = _pipeline.registry.registryVersion;
    // Anything but a clean transaction or balance notice: no change. A
    // review or parsed row is stamped so the next start skips it; a
    // pending row is retried next time.
    final CreateTxn? create;
    final bool balanceOnly;
    if (result is ParseGeneric &&
        row.parseStatus == RawStatus.review &&
        p.txnSource != null &&
        genericAutoSaveEligible(result) &&
        genericTxnDirection(result) != null) {
      // SMS-AUTO: a stored review message that the new rules save as read.
      // Same raw row, one transaction; open review items resolve with the
      // promotion (a second run finds the row `parsed` and does nothing).
      await _persist(p, b, local, result);
      return ReparseOutcome.converted;
    }
    var exchange = false;
    if (result is ParseParsed && p.txnSource != null) {
      final d = dispositionOf(result.event, result.direction);
      create = d is CreateTxn && result.fields.amount != null ? d : null;
      balanceOnly = d is BalanceOnlyEvent;
      // T-272: a conversion with both amounts becomes an exchange pair.
      exchange = d is ExchangeEvent && isValidExchange(result.fields);
    } else {
      create = null;
      balanceOnly = false;
    }
    Future<ReparseOutcome> stamp() async {
      if (row.parseStatus == RawStatus.reparsePending) {
        return ReparseOutcome.unchanged;
      }
      final done = await _store.promoteRaw(
        PromoteRaw(
          id: row.id,
          fromStatus: row.parseStatus,
          toStatus: row.parseStatus,
          registryVersion: registryVersion,
          atMs: _nowMs(),
        ),
      );
      return done ? ReparseOutcome.unchanged : ReparseOutcome.skipped;
    }

    if (row.parseStatus == RawStatus.parsed && result is ParseNotice) {
      return _reparseNotice(row, result, registryVersion);
    }
    if (row.parseStatus == RawStatus.parsed) {
      if (result is! ParseParsed || create == null) return stamp();
      final changed =
          result.templateId != row.templateId ||
          result.templateVersion != row.templateVersion;
      if (!changed) {
        final o = await stamp();
        if (o == ReparseOutcome.skipped) return o;
        // T-390: the fee note and type do not depend on the template change.
        return await _reparseFees(row, result, create)
            ? ReparseOutcome.updated
            : o;
      }
      final target = await _store.txnOfRaw(row.id);
      final t = target?.candidate;
      final amount = result.fields.amount;
      if (target == null ||
          t == null ||
          amount == null ||
          target.linked ||
          t.isUserVerified ||
          t.isDeleted ||
          t.direction != create.direction ||
          t.status != create.status ||
          t.amount != amount) {
        return stamp();
      }
      // Stamp first (conditional on the row's state), then fill.
      final done = await _store.promoteRaw(
        PromoteRaw(
          id: row.id,
          fromStatus: RawStatus.parsed,
          toStatus: RawStatus.parsed,
          registryVersion: registryVersion,
          atMs: _nowMs(),
          institutionCode: result.institutionCode,
          templateId: result.templateId,
          templateVersion: result.templateVersion,
        ),
      );
      if (!done) throw const _RaceLost();
      await _attach(
        local,
        b,
        t,
        result,
        _occurred(result.fields.occurredAt).$1,
      );
      final feesWritten = await _reparseFees(row, result, create);
      return local.txns.isEmpty && !feesWritten
          ? ReparseOutcome.unchanged
          : ReparseOutcome.updated;
    }

    // review / reparse_pending.
    if (create == null && !balanceOnly && !exchange) return stamp();
    final outcome = await _persist(p, b, local, result);
    return switch (outcome) {
      IngestInserted() ||
      IngestMergedCrossChannel() ||
      IngestMergedPending() ||
      IngestBalanceOnly() => ReparseOutcome.converted,
      _ => throw const _RaceLost(),
    };
  }

  /// T-250 (D-83): a `parsed` row that now reads as a card due notice. Before
  /// batch 67 such a message could be auto-saved as spending. The row is
  /// stamped (conditional on its state), the notice goes to the dues layer
  /// (newer-wins, so an old notice never replaces a newer due) and every
  /// untouched auto-saved transaction of the row gets ONE Remove/Keep review
  /// item. Nothing is deleted or changed here: only the user's tap removes.
  Future<ReparseOutcome> _reparseNotice(
    StoredRaw row,
    ParseNotice result,
    int registryVersion,
  ) async {
    final done = await _store.promoteRaw(
      PromoteRaw(
        id: row.id,
        fromStatus: RawStatus.parsed,
        toStatus: RawStatus.parsed,
        registryVersion: registryVersion,
        atMs: _nowMs(),
        institutionCode: result.institutionCode,
        templateId: result.templateId,
        templateVersion: result.templateVersion,
      ),
    );
    if (!done) throw const _RaceLost();
    // Fix 70 (M-2): a due date already behind us (device local date) is a
    // statement the user long settled; re-parse never replays its payments,
    // so applying it would show an unpaid due and move the reminder back.
    if (!_dueIsPast(result.dueDate)) {
      await _cardNoticeHook.onCardNotice(
        CardNoticeEvent(
          rawId: row.id,
          notice: result,
          receivedAtMs: row.receivedAtMs,
        ),
      );
    }
    final offers = await _store.oldDueOfferTxns(row.id);
    for (final txnId in offers) {
      await _review(
        kind: ReviewKind.lowConfidence,
        rawId: row.id,
        txnId: txnId,
        payload: const {'reason': ReviewReason.oldDueNotice},
      );
    }
    return offers.isEmpty ? ReparseOutcome.unchanged : ReparseOutcome.offered;
  }

  /// [due] carries y/m/d at UTC midnight; compared with today's local date.
  bool _dueIsPast(DateTime? due) {
    if (due == null) return false;
    final now = DateTime.fromMillisecondsSinceEpoch(_nowMs());
    return DateTime.utc(
      due.year,
      due.month,
      due.day,
    ).isBefore(DateTime.utc(now.year, now.month, now.day));
  }

  // ---------------------------------------------------------------------
  // Before the transaction.

  GuardConfig? _base() {
    if (_baseBytes != null) return _baseConfig;
    final bytes = List<int>.unmodifiable(_guardBase.baseBytes());
    _baseBytes = bytes;
    final load = parseGuardConfig(bytes);
    _baseConfig = load.mode == GuardConfigMode.invalid ? null : load.config;
    return _baseConfig;
  }

  _Prepared _prepare(IncomingMessage m, {StoredRaw? existing}) {
    final regChannel = _registryChannelOf(m);
    final wallOffset = _zone.offsetAtInstant(m.receivedAtMs);
    final receivedWall = DateTime.fromMillisecondsSinceEpoch(
      m.receivedAtMs + clampTzOffset(wallOffset) * 60000,
      isUtc: true,
    );
    ParseResult result;
    if (regChannel == null) {
      result = const ParseUnrecognized(UnrecognizedReason.unknownSource);
    } else {
      try {
        result = _pipeline.parse(
          ParseRequest(
            body: m.body,
            source: m.source,
            channel: regChannel,
            receivedAt: receivedWall,
          ),
        );
      } on Object {
        result = const ParseUnrecognized(UnrecognizedReason.internalError);
      }
    }
    final senderKey = senderKeyOf(m.channel, m.source);
    return _Prepared(
      m: m,
      result: result,
      senderKey: senderKey,
      bodyHash: bodyHashV1(senderKey: senderKey, body: m.body),
      txnSource: txnSourceOf(m.channel),
      existing: existing,
    );
  }

  /// The parser channel. Background messages keep their own channel (the
  /// Guard drops anything else); user-confirmed paste/OCR/PDF/CSV text is
  /// parsed like a share.
  static RegistryChannel? _registryChannelOf(IncomingMessage m) {
    final direct = RegistryChannel.fromWire(m.channel);
    if (direct != null) return direct;
    if (m.origin == MessageOrigin.userConfirmed &&
        txnSourceOf(m.channel) != null) {
      return RegistryChannel.share;
    }
    return null;
  }

  // ---------------------------------------------------------------------
  // Step 0: the Guard (§9).

  _Guard? _guardFor(BatchContext ctx) {
    final base = _baseConfig;
    final baseBytes = _baseBytes;
    if (base == null || baseBytes == null) return null;
    final version = base.registryVersion;
    final rules = [
      for (final r in ctx.ignoreRules)
        GuardIgnoreRuleInput(
          institutionCode: r.institutionCode,
          last4: r.last4,
          channel: r.channel,
        ),
    ];
    final always = [
      for (final s in ctx.captureSenders)
        if (s.alwaysCapture)
          GuardUserSenderInput(sender: s.sender, channel: s.channel),
    ];
    final custom = [
      for (final (sender, channel) in ctx.customTemplateSenders)
        GuardUserSenderInput(sender: sender, channel: channel),
    ];
    final full = _guardWith(baseBytes, version, rules, always, custom);
    if (full != null) return _Guard(full);

    // F1: the user part can't be built as a whole (a row the Guard can't
    // express, or a cap). Never switch the user's keeps off: leave out only
    // the rows the builder rejects one by one, and check every registry keep
    // against the database ignore rules (which also covers the rules left
    // out). If the senders still don't fit, a sender the user asked to
    // capture is kept in Dart when the base Guard calls it not financial.
    final okRules = [
      for (final r in rules)
        if (_ruleOk(version, r)) r,
    ];
    final okSenders = [
      for (final s in always)
        if (_senderOk(version, s)) s,
      if (kCaptureCustomTemplateSendersWithoutGold)
        for (final s in custom)
          if (_senderOk(version, s)) s,
    ];
    final withRules = _guardWith(
      baseBytes,
      version,
      okRules,
      okSenders,
      const [],
    );
    if (withRules != null) return _Guard(withRules, dbIgnoreCheck: true);
    final sendersOnly = _guardWith(
      baseBytes,
      version,
      const [],
      okSenders,
      const [],
    );
    if (sendersOnly != null) return _Guard(sendersOnly, dbIgnoreCheck: true);
    return _Guard(
      _baseGuard ??= CaptureGuard(base),
      dbIgnoreCheck: true,
      userSenders: {
        for (final s in okSenders)
          if (GuardChannel.fromWire(s.channel) case final ch?)
            (ch.wire, guardSourceKey(ch, s.sender)),
      },
    );
  }

  /// The Guard over the base plus a user part built from these rows, or
  /// null when the builder or the loader rejects it. The last few built
  /// guards are cached by their user bytes (the rows rarely change).
  CaptureGuard? _guardWith(
    List<int> baseBytes,
    int version,
    List<GuardIgnoreRuleInput> rules,
    List<GuardUserSenderInput> always,
    List<GuardUserSenderInput> custom,
  ) {
    final built = buildGuardUserConfig(
      baseRegistryVersion: version,
      ignoreRules: rules,
      alwaysCaptureSenders: always,
      customTemplateSenders: custom,
      goldActive: false,
    );
    final userBytes = built.bytes;
    if (userBytes == null) return null;
    for (final (bytes, guard) in _guardCache) {
      if (_sameBytes(bytes, userBytes)) return guard;
    }
    final load = parseGuardConfig(baseBytes, userBytes);
    if (load.mode != GuardConfigMode.full) return null;
    final guard = CaptureGuard(load.config);
    _guardCache.add((userBytes, guard));
    if (_guardCache.length > 2) _guardCache.removeAt(0);
    return guard;
  }

  static bool _ruleOk(int version, GuardIgnoreRuleInput r) =>
      buildGuardUserConfig(
        baseRegistryVersion: version,
        ignoreRules: [r],
        alwaysCaptureSenders: const [],
        customTemplateSenders: const [],
        goldActive: false,
      ).ok;

  static bool _senderOk(int version, GuardUserSenderInput s) =>
      buildGuardUserConfig(
        baseRegistryVersion: version,
        ignoreRules: const [],
        alwaysCaptureSenders: [s],
        customTemplateSenders: const [],
        goldActive: false,
      ).ok;

  static bool _sameBytes(List<int>? a, List<int> b) {
    if (a == null || a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  // ---------------------------------------------------------------------
  // One message.

  Future<IngestOutcome> _one(
    _Prepared p,
    _BatchScope b,
    _Guard? guard,
    _Changes local,
  ) async {
    final pre = await _precheck(p, guard, local);
    if (pre != null) return pre;
    final result = p.result;
    try {
      return await _store.inSavepoint(() => _persist(p, b, local, result));
    } on _RaceLost {
      local.clear();
      local.diag(IngestDiag.dupRace);
      return const IngestDuplicate();
    } on Object catch (e) {
      if (!_isMessageLevel(e)) rethrow;
      // §10: the message alone goes to review; the batch continues.
      local.clear();
      local.diag(IngestDiag.messageFailed);
      try {
        return await _store.inSavepoint(
          () => _storeFailed(
            p,
            result,
            e is SafeException ? e.code : 'INGEST_FAILED',
          ),
        );
      } on _RaceLost {
        return const IngestDuplicate();
      } on IngestBatchFailed {
        rethrow;
      } on DbWriteException catch (e2) {
        if (e2.code == DbWriteException.writeFailed) rethrow;
        throw IngestBatchFailed(IngestBatchFailed.unstorable);
      }
    }
  }

  /// Steps 1 to 3 (Guard re-check, stage-0 drop, dedupe 1): the outcome
  /// when the message stops here, else null.
  Future<IngestOutcome?> _precheck(
    _Prepared p,
    _Guard? guard,
    _Changes local,
  ) async {
    final m = p.m;
    // (1) Guard re-check, background origins only.
    if (m.origin.isBackground) {
      if (guard == null) {
        throw IngestBatchFailed(IngestBatchFailed.configInvalid);
      }
      final decision = guard.guard.decide(
        channel: m.channel,
        source: m.source,
        body: m.body,
      );
      if (decision is GuardDrop &&
          !(decision.reason == GuardDropReason.notFinancial &&
              m.origin != MessageOrigin.inboxScanPersonal &&
              guard.isUserSender(m.channel, m.source))) {
        return _dropped(decision.reason.wire, local);
      }
      if (guard.dbIgnoreCheck && decision is GuardKeep) {
        final inst = decision.inst;
        final channel = GuardChannel.fromWire(m.channel);
        final ignoreChannel = channel == null
            ? null
            : guardIgnoreChannel(channel);
        if (inst != null &&
            ignoreChannel != null &&
            await _store.isIgnored(
              institutionCode: inst,
              last4: decision.last4,
              channel: ignoreChannel.wire,
            )) {
          return _dropped('ignored_rule', local);
        }
      }
    }
    if (p.txnSource == null) return _dropped('unknown_channel', local);
    // (2) Stage-0 drop (OTP / promotion): nothing is written.
    final result = p.result;
    if (result is ParseDropped) {
      return _dropped(
        result.reason == DropReason.globalPattern
            ? 'parser_global'
            : 'parser_institution',
        local,
      );
    }
    // (3) Dedupe 1.
    if (await _store.hashExists(p.bodyHash)) {
      local.diag(IngestDiag.dupHash);
      return const IngestDuplicate();
    }
    return null;
  }

  IngestOutcome _dropped(String reason, _Changes local) {
    local.diag(IngestDiag.drop(reason));
    return IngestDropped(reason);
  }

  static bool _isMessageLevel(Object e) =>
      (e is DbWriteException && e.code != DbWriteException.writeFailed) ||
      e is AccountsException ||
      e is TransactionsException ||
      e is CurrencyMismatch ||
      e is MoneyOverflow ||
      e is CorruptMoney ||
      e is UnknownCurrency;

  Future<IngestOutcome> _storeFailed(
    _Prepared p,
    ParseResult result,
    String code,
  ) async {
    // FU-109: a personal-origin message never enters the review queue.
    if (p.m.origin == MessageOrigin.inboxScanPersonal) {
      return const IngestDropped('personal_unparsed');
    }
    final rawId = await _insertRaw(
      p,
      status: RawStatus.review,
      institution: _institutionOf(result),
      templateId: _templateIdOf(result),
    );
    await _review(
      kind: ReviewKind.unrecognized,
      rawId: rawId,
      payload: {'reason': 'ingestFailed', 'code': code},
    );
    return IngestReview(rawId, ReviewKind.unrecognized);
  }

  static String? _institutionOf(ParseResult r) => switch (r) {
    ParseParsed(:final institutionCode) => institutionCode,
    ParseUnrecognized(:final institutionCode) => institutionCode,
    ParseNotice(:final institutionCode) => institutionCode,
    _ => null,
  };

  static String? _templateIdOf(ParseResult r) => switch (r) {
    ParseParsed(:final templateId) => templateId,
    ParseUnrecognized(:final templateId) => templateId,
    ParseNotice(:final templateId) => templateId,
    _ => null,
  };

  Future<IngestOutcome> _persist(
    _Prepared p,
    _BatchScope b,
    _Changes local,
    ParseResult result,
  ) async {
    if (p.m.origin == MessageOrigin.inboxScanPersonal &&
        _wouldGoToReview(result)) {
      // FU-109 M-1: a personal sender's message that is not a clean
      // transaction is not stored at all.
      return const IngestDropped('personal_unparsed');
    }
    switch (result) {
      case ParseDropped():
        // Handled before the savepoint.
        return const IngestDropped('parser_global');
      case ParseUnrecognized():
        return _unrecognized(p, result);
      case ParseGeneric():
        return _generic(p, b, local, result);
      case ParseNotice():
        return _notice(p, result);
      case ParseParsed():
        return switch (dispositionOf(result.event, result.direction)) {
          CreateTxn(:final direction, :final status) => _parsed(
            p,
            b,
            local,
            result,
            direction,
            status,
          ),
          BalanceOnlyEvent() => _balanceOnly(p, b.labels, local, result),
          DeferredEvent() => _deferred(p, result),
          UndirectedEvent() => _undirected(p, result),
          ExchangeEvent() => _exchange(p, b, local, result),
        };
    }
  }

  /// True for the results that end in a review item (or a stored review raw
  /// row) instead of a transaction, balance or deferred row.
  static bool _wouldGoToReview(ParseResult r) => switch (r) {
    ParseUnrecognized() || ParseGeneric() || ParseNotice() => true,
    ParseParsed() => dispositionOf(r.event, r.direction) is UndirectedEvent,
    ParseDropped() => false,
  };

  Future<IngestOutcome> _unrecognized(_Prepared p, ParseUnrecognized r) async {
    final rawId = await _insertRaw(
      p,
      status: RawStatus.review,
      institution: r.institutionCode,
      templateId: r.templateId,
    );
    await _review(
      kind: ReviewKind.unrecognized,
      rawId: rawId,
      payload: {
        'reason': r.reason.name,
        'institutionCode': ?r.institutionCode,
        'templateId': ?r.templateId,
      },
    );
    return IngestReview(rawId, ReviewKind.unrecognized);
  }

  /// T-241: a card due reminder or statement. Stores the raw message as
  /// `parsed` and tells the dues hook. Writes no transaction and no review
  /// item for a templated notice: this is the only place a [ParseNotice] is
  /// handled. A notice found by the generic gate (no template) also gets a
  /// review item until T-245, so a gate mistake stays visible.
  Future<IngestOutcome> _notice(_Prepared p, ParseNotice r) async {
    final rawId = await _insertRaw(
      p,
      status: RawStatus.parsed,
      institution: r.institutionCode,
      templateId: r.templateId,
      templateVersion: r.templateVersion,
    );
    await _cardNoticeHook.onCardNotice(
      CardNoticeEvent(rawId: rawId, notice: r, receivedAtMs: p.m.receivedAtMs),
    );
    if (r.templateId == null) {
      await _review(
        kind: ReviewKind.lowConfidence,
        rawId: rawId,
        payload: {
          'reason': 'genericNotice',
          'institutionCode': ?r.institutionCode,
        },
      );
    }
    return IngestNotice(rawId);
  }

  Future<IngestOutcome> _deferred(_Prepared p, ParseParsed r) async {
    final rawId = await _insertRaw(
      p,
      status: RawStatus.reparsePending,
      institution: r.institutionCode,
      templateId: r.templateId,
      templateVersion: r.templateVersion,
    );
    return IngestDeferred(rawId);
  }

  Future<IngestOutcome> _undirected(_Prepared p, ParseParsed r) async {
    final rawId = await _insertRaw(
      p,
      status: RawStatus.review,
      institution: r.institutionCode,
      templateId: r.templateId,
      templateVersion: r.templateVersion,
    );
    await _review(
      kind: ReviewKind.unrecognized,
      rawId: rawId,
      payload: {
        'reason': 'directionUnknown',
        'institutionCode': r.institutionCode,
        'templateId': r.templateId,
      },
    );
    return IngestReview(rawId, ReviewKind.unrecognized);
  }

  Future<IngestOutcome> _balanceOnly(
    _Prepared p,
    _LabelLanguage labels,
    _Changes local,
    ParseParsed r,
  ) async {
    final rawId = await _insertRaw(
      p,
      status: RawStatus.parsed,
      institution: r.institutionCode,
      templateId: r.templateId,
      templateVersion: r.templateVersion,
    );
    final f = r.fields;
    final first = f.balance ?? f.available;
    if (first != null) {
      final account = await _resolve(
        local,
        institution: r.institutionCode,
        last4: f.last4,
        currency: first.currency,
        label: labels.institutionLabel(_pipeline.registry, r.institutionCode),
        kind: inferAccountKind(
          event: r.event.wire,
          balanceIsAvailableLimit: f.balanceIsAvailableLimit,
          hasLast4: f.last4 != null,
        ),
      );
      await _recordBalance(
        local,
        accountId: account.id,
        occurredAtMs: _occurred(f.occurredAt).$1,
        balance: f.balance,
        available: f.available,
      );
    }
    return IngestBalanceOnly(rawId);
  }

  // ---------------------------------------------------------------------
  // Parsed transactions (§4–§8).

  Future<IngestOutcome> _parsed(
    _Prepared p,
    _BatchScope b,
    _Changes local,
    ParseParsed r,
    TxnDirection direction,
    TxnStatus status,
  ) async {
    final f = r.fields;
    final amount = f.amount;
    if (amount == null) {
      // A template event that needs an amount came without one.
      return _unrecognized(
        p,
        ParseUnrecognized(
          UnrecognizedReason.invalidAmount,
          institutionCode: r.institutionCode,
          templateId: r.templateId,
        ),
      );
    }
    final userConfirmed = p.m.origin == MessageOrigin.userConfirmed;
    final inst = r.institutionCode;
    final (occurredMs, offsetMin) = _occurred(f.occurredAt);
    final dedupeKey = dedupeKeyOf(inst, direction, amount);
    final merchantNorm = _nonEmpty(f.merchant?.key);
    final labels = b.labels;

    // (5b) T-309 (D-97): another message of a stored foreign purchase
    // (matched on its original amount, same rules as dedupe 2 and
    // pending/settled); it may carry the bank's billed amount.
    final foreign = _foreignAmountOf(inst, f, amount, direction);
    var twins = const <String>[];
    if (foreign != null && !userConfirmed) {
      final (merged, several) = await _foreignTwin(
        p,
        b,
        local,
        r,
        foreign: foreign,
        direction: direction,
        status: status,
        occurredMs: occurredMs,
        merchantNorm: merchantNorm,
      );
      if (merged != null) return merged;
      twins = several;
    }

    // (6) Dedupe 2, cross-channel.
    final candidates = await _store.crossChannelCandidates(
      dedupeKey: dedupeKey,
      fromMs: occurredMs - kCrossChannelFetchMs,
      toMs: occurredMs + kCrossChannelFetchMs,
    );
    final matches = crossChannelMatches(
      NewTxnKeys(
        source: p.txnSource!.code,
        status: status,
        occurredAtMs: occurredMs,
        receivedAtMs: p.m.receivedAtMs,
        last4: f.last4,
      ),
      candidates,
    );
    if (userConfirmed && matches.isNotEmpty) {
      // §11: never auto-merge user input; the screen asks.
      return IngestPossibleDuplicate([for (final c in matches) c.id]);
    }
    // T-286 (FU-383): a match that already took a copy from this message's
    // source is another real payment with the same amounts, not this one's
    // copy: it is stored below with a possibleDuplicate item.
    if (matches.length == 1 &&
        !await _store.hasCrossChannelCopy(
          matches.single.id,
          p.txnSource!.code,
          statusClass: _markClass(status),
        )) {
      final target = matches.single;
      // Raw first (CR-6 backstop), then the attach and its mark.
      final rawId = await _insertRaw(
        p,
        status: RawStatus.parsed,
        institution: inst,
        templateId: r.templateId,
        templateVersion: r.templateVersion,
      );
      await _attach(local, b, target, r, occurredMs);
      await _markCopy(p, rawId, target.id, statusClass: _markClass(status));
      local.diag(IngestDiag.mergeCrossChannel);
      return IngestMergedCrossChannel(target.id);
    }
    final possibleDuplicates = [
      for (final c in matches) c.id,
      for (final id in twins)
        if (!matches.any((c) => c.id == id)) id,
    ];

    // (7) Pending / settled (A-63, EC-54), both arrival orders.
    if (!userConfirmed &&
        possibleDuplicates.isEmpty &&
        direction == TxnDirection.expense &&
        (status == TxnStatus.posted || status == TxnStatus.pending)) {
      final newIsPending = status == TxnStatus.pending;
      final found = await _store.statusCandidates(
        institution: inst,
        currency: amount.currency.code,
        status: newIsPending ? TxnStatus.posted.code : TxnStatus.pending.code,
        fromMs: newIsPending
            ? occurredMs - kPendingSlackMs
            : occurredMs - kPendingWindowMs,
        toMs: newIsPending
            ? occurredMs + kPendingWindowMs
            : occurredMs + kPendingSlackMs,
      );
      final pick = pickPendingMatch(
        newAmountMinor: amount.minor,
        newIsPending: newIsPending,
        candidates: [
          for (final c in found)
            if (last4Compatible(f.last4, c.accountLast4) &&
                merchantCompatible(merchantNorm, c.merchantNorm))
              c,
        ],
      );
      if (pick != null) {
        // Raw first (CR-6 backstop), then the merge.
        await _insertRaw(
          p,
          status: RawStatus.parsed,
          institution: inst,
          templateId: r.templateId,
          templateVersion: r.templateVersion,
        );
        if (p.m.origin == MessageOrigin.reparse) {
          // Re-parse: never touch an existing transaction (user-verified or
          // not); the raw row is only promoted above.
        } else if (newIsPending) {
          // A late pending message: the payment is already posted.
          await _attach(local, b, pick, r, occurredMs);
        } else {
          await _settle(local, pick, r, amount, occurredMs);
        }
        local.diag(IngestDiag.mergePending);
        return IngestMergedPending(pick.id);
      }
    }

    // (8) Account.
    final home = _homeOf(inst);
    // T-372 (D-100 1): a card first seen through a foreign-only purchase
    // takes its currency from the run's other messages of the same card.
    final NewAccountCurrency? choice =
        home != null &&
            isForeignOnly(
              home: home,
              direction: direction,
              amount: amount,
              original: f.originalAmount,
              balance: f.balance,
              available: f.available,
            )
        ? newAccountCurrencyOf(home, _runEvidence(b, p, inst, f.last4))
        : null;
    final (resolved, created) = await _resolveWithCreated(
      local,
      institution: inst,
      last4: f.last4,
      currency:
          choice?.currency ?? _newAccountCurrency(home, f, amount, direction),
      label: labels.institutionLabel(_pipeline.registry, inst),
      kind: inferAccountKind(
        event: r.event.wire,
        balanceIsAvailableLimit: f.balanceIsAvailableLimit,
        hasLast4: f.last4 != null,
      ),
    );
    var account = resolved;
    if (created) {
      if (choice != null && choice.assumed) {
        await _assume(account.id, account.defaultCurrency);
      }
    } else {
      // T-372: this message may show that an assumed currency is wrong;
      // corrected before the purchase is planned in it.
      final corrected = await _maybeCorrect(
        local,
        account.id,
        currencyEvidenceOf(
          home: home,
          direction: direction,
          amount: amount,
          original: f.originalAmount,
          balance: f.balance,
          available: f.available,
          atMs: occurredMs,
        ),
      );
      if (corrected) account = await _accounts.byId(account.id) ?? account;
    }
    // (8b) T-309 (D-97): stored in the account's currency.
    final fx = await _fxPlan(
      account,
      amount,
      f.originalAmount,
      direction,
      home: home,
    );
    final stored = fx.amount;
    // (9) Categorize.
    final counterparty = _counterpartyOf(f.counterparty);
    final merchantRaw = _nonEmpty(f.merchant?.display);
    final category = await _categorize(
      b.categorizer,
      merchantRaw: merchantRaw,
      merchantNorm: merchantNorm,
      counterpartyKind: counterparty?.$1,
      counterpartyValue: counterparty?.$2,
      eventCategoryId: ingestEventCategoryOf(r.event),
    );
    // (10) Raw + transaction; raw first (CR-6 backstop).
    final rawId = await _insertRaw(
      p,
      status: RawStatus.parsed,
      institution: inst,
      templateId: r.templateId,
      templateVersion: r.templateVersion,
    );
    final txnId = _newId();
    final balance = f.balance;
    await _store.insertTxn(
      TxnInsert(
        id: txnId,
        accountId: account.id,
        rawMessageId: rawId,
        source: p.txnSource!,
        direction: direction,
        status: status,
        amount: stored,
        originalAmount: fx.original,
        occurredAtMs: occurredMs,
        tzOffsetMin: offsetMin,
        merchantRaw: merchantRaw,
        merchantNorm: merchantNorm,
        catalogMerchantId: category.catalogMerchantId,
        counterpartyKind: counterparty?.$1,
        counterpartyValue: counterparty?.$2,
        categoryId: category.categoryId,
        categorySource: category.source,
        isUserVerified: userConfirmed,
        referenceNo: _nonEmpty(f.ref),
        balanceAfterMinor:
            balance != null && balance.currency == stored.currency
            ? balance.minor
            : null,
        templateId: r.templateId,
        parseConfidencePermille: r.confidencePermille,
        dedupeKey: dedupeKey,
        createdAtMs: _nowMs(),
        amountEstimated: fx.estimated,
        fxRateE9: fx.rateE9,
        fxRateSource: fx.source,
        feeType: direction == TxnDirection.fee ? _feeTypeCode(r) : null,
      ),
    );
    local.txn(txnId, account.id, occurredMs, offsetMin);
    // T-309: the fee stated beside the charge is its own row.
    await _insertFee(
      p,
      local,
      r,
      rawId: rawId,
      purchaseId: txnId,
      accountId: account.id,
      occurredMs: occurredMs,
      offsetMin: offsetMin,
      userConfirmed: userConfirmed,
    );
    if (fx.rateMissing) {
      await _review(
        kind: ReviewKind.lowConfidence,
        rawId: rawId,
        txnId: txnId,
        payload: {
          'reason': ReviewReason.fxRateMissing,
          'currency': account.defaultCurrency.code,
        },
      );
    }
    // (11) Balance (newest wins; never summed or converted).
    await _recordBalance(
      local,
      accountId: account.id,
      occurredAtMs: occurredMs,
      balance: f.balance,
      available: f.available,
      sourceTxnId: txnId,
    );
    // (12) Review items.
    if (possibleDuplicates.isNotEmpty) {
      await _review(
        kind: ReviewKind.lowConfidence,
        rawId: rawId,
        txnId: txnId,
        payload: {
          'reason': 'possibleDuplicate',
          'candidateTxnIds': possibleDuplicates,
        },
      );
    }
    if (r.needsReview) {
      await _review(
        kind: ReviewKind.lowConfidence,
        rawId: rawId,
        txnId: txnId,
        payload: {
          'reason': 'lowConfidence',
          'confidencePermille': r.confidencePermille,
          'reasons': [for (final x in r.reasons) x.name],
        },
      );
    }
    // (13) Hooks.
    await _runHooks(txnId, account.id, inserted: true);
    return IngestInserted(txnId);
  }

  // ---------------------------------------------------------------------
  // T-309 (D-97): purchases in another currency than their account.

  static const Set<TxnDirection> _fxDirections = {
    TxnDirection.expense,
    TxnDirection.refund,
  };

  /// T-376 (D-101 2, FU-464): the directions stored in the account's
  /// currency at ingest ([_fxPlan]) and merged with a later message that
  /// states the bank's amount (step 5b): purchases and refunds (T-309),
  /// income and transfer legs. A new account's currency still follows
  /// [_fxDirections] only (an account first seen through a USD income is a
  /// USD account).
  static const Set<TxnDirection> _fxStoredDirections = {
    ..._fxDirections,
    TxnDirection.income,
    TxnDirection.transferIn,
    TxnDirection.transferOut,
  };

  /// The daily rate is used only when it is at most this old (a weekend
  /// gap in the feed); older counts as no rate.
  static const int _fxRateMaxAgeMs = 72 * 60 * 60 * 1000;

  /// The foreign amount of a purchase message (T-376: or an income or
  /// transfer message, [_fxStoredDirections]): its original when it states
  /// one in another currency (the bank's billed amount is [amount]), else
  /// [amount] itself when it is not in the institution's home currency.
  Money? _foreignAmountOf(
    String inst,
    ParsedFields f,
    Money amount,
    TxnDirection direction,
  ) {
    if (!_fxStoredDirections.contains(direction)) return null;
    final o = f.originalAmount;
    if (o != null && o.currency != amount.currency) {
      return o.isPositive ? o : null;
    }
    final home = _homeOf(inst);
    if (home != null && amount.currency != home && amount.isPositive) {
      return amount;
    }
    return null;
  }

  /// The institution's home currency (EGP for an Egyptian bank), if known.
  Currency? _homeOf(String inst) =>
      _pipeline.registry.byCode(inst)?.defaultCurrency;

  /// The currency an account first seen through this message is created in
  /// (T-309 assumption 3, Lead 2026-11-30): a purchase or refund stated
  /// only in a currency foreign to the institution does not say the card's
  /// currency, so the card is created in the institution's [home] currency
  /// (and the purchase converted, ≈), unless the message states a balance
  /// or limit, whose currency is the account's. Otherwise the message
  /// amount's currency (today's rule).
  Currency _newAccountCurrency(
    Currency? home,
    ParsedFields f,
    Money amount,
    TxnDirection direction,
  ) {
    if (home == null ||
        !_fxDirections.contains(direction) ||
        f.originalAmount != null ||
        amount.currency == home) {
      return amount.currency;
    }
    return f.balance?.currency ?? f.available?.currency ?? home;
  }

  // ---------------------------------------------------------------------
  // T-372 (D-100 1): an account's currency from evidence.

  /// What the run's other messages of card [last4] at [inst] say about its
  /// currency (balances, limits, billed amounts, plain amounts). [self] is
  /// left out (its own amount is the ambiguous one).
  List<CurrencyEvidence> _runEvidence(
    _BatchScope b,
    _Prepared self,
    String inst,
    String? last4,
  ) {
    final home = _homeOf(inst);
    final want = _last4Key(last4);
    final out = <CurrencyEvidence>[];
    for (final o in b.prepared) {
      if (identical(o, self)) continue;
      final r = o.result;
      if (r is! ParseParsed || r.institutionCode != inst) continue;
      final f = r.fields;
      if (_last4Key(f.last4) != want) continue;
      final TxnDirection? direction;
      switch (dispositionOf(r.event, r.direction)) {
        case CreateTxn(direction: final d):
          direction = d;
        case BalanceOnlyEvent():
          direction = null;
        default:
          continue;
      }
      final e = currencyEvidenceOf(
        home: home,
        direction: direction,
        amount: f.amount,
        original: f.originalAmount,
        balance: f.balance,
        available: f.available,
        atMs: _occurred(f.occurredAt).$1,
      );
      if (e != null) out.add(e);
    }
    return out;
  }

  static String? _last4Key(String? last4) {
    if (last4 == null) return null;
    final t = normalizeDigits(last4.trim());
    return t.isEmpty ? null : t;
  }

  /// Records that [accountId] was created in an assumed [currency]. A full
  /// map (count or size, T-378) leaves it out (never corrected later: the
  /// safe side), so the write never fails on the codec.
  Future<void> _assume(String accountId, Currency currency) async {
    final map = Map<String, String>.of(await _store.assumedCurrencies());
    if (map.length >= AccountCurrencyAssumedCodec.maxEntries) return;
    map[accountId] = currency.code;
    if (!AccountCurrencyAssumedCodec.fits(map)) return;
    await _store.writeAssumedCurrencies(map, atMs: _nowMs());
  }

  /// D-100 (1): when strong [evidence] contradicts the currency the app
  /// assumed for [accountId] and the user has not set it, the account's
  /// currency is corrected and its purchases re-stored (in this message's
  /// savepoint). Agreeing strong evidence confirms it (the flag is
  /// dropped). True when the currency changed.
  Future<bool> _maybeCorrect(
    _Changes local,
    String accountId,
    CurrencyEvidence? evidence,
  ) async {
    if (evidence == null || !evidence.isStrong) return false;
    final assumed = await _store.assumedCurrencies();
    final code = assumed[accountId];
    if (code == null) return false;
    final now = _nowMs();
    final map = Map<String, String>.of(assumed)..remove(accountId);
    final facts = await _store.accountCurrencyFacts(accountId);
    final to = evidence.currency;
    if (facts == null ||
        facts.userOwned ||
        facts.currency != code ||
        to.code == code) {
      // The user owns it, it changed since, or the evidence agrees.
      await _store.writeAssumedCurrencies(map, atMs: now);
      return false;
    }
    await _store.setAccountCurrency(accountId, to.code, atMs: now);
    await _store.writeAssumedCurrencies(map, atMs: now);
    await _store.insertResolvedReview(
      id: _newId(),
      kind: ReviewKind.lowConfidence,
      resolution: ReviewReason.accountCurrencyCorrectedResolution,
      atMs: now,
      payload: {
        'reason': ReviewReason.accountCurrencyCorrected,
        'accountId': accountId,
        'from': code,
        'to': to.code,
      },
    );
    final inst = facts.institutionCode;
    await _restoreRows(
      local,
      accountId,
      to: to,
      home: inst == null ? null : _homeOf(inst),
    );
    local.accounts.add(accountId);
    return true;
  }

  /// The T-309 rules applied again to the stored purchases and refunds of
  /// [accountId], and its income and transfer legs (T-375, D-101 2), whose
  /// currency is now [to] (see [restorePlanOf]). Every
  /// changed row gets a resolved `fxRestored` audit item with its old
  /// values; nothing is deleted.
  Future<void> _restoreRows(
    _Changes local,
    String accountId, {
    required Currency to,
    required Currency? home,
  }) async {
    final now = _nowMs();
    final rates = <String, int?>{};
    Future<int?> rateOf(Currency from) async {
      if (rates.containsKey(from.code)) return rates[from.code];
      final rate = await _store.dailyRateE9(
        base: from.code,
        quote: to.code,
        notBeforeMs: now - _fxRateMaxAgeMs,
      );
      return rates[from.code] = rate;
    }

    for (final row in await _store.restoreCandidates(accountId)) {
      final pair = row.pair;
      // T-375 (D-101 2): an exchange inside the card itself (both legs on
      // it) is kept; any other pair's leg on this card may change, the
      // other leg never does.
      // T-376 (FU-465): so is a leg of an exchange the user recorded
      // between two accounts («غيّرت عملة»: a complete cross-currency pair
      // the user typed); both amounts are the user's, the rate is implied.
      final exchangeLeg =
          pair != null &&
          (pair.kind == RestorePairKind.fxConversion ||
              pair.otherAccountId == accountId ||
              (pair.kind == RestorePairKind.crossCurrency &&
                  row.userTyped &&
                  pair.otherId != null));
      final plan = restorePlanOf(
        RestoreRow(
          amount: row.amount,
          original: row.original,
          estimated: row.estimated,
          rateSource: row.rateSource,
          locked: row.locked,
          userTyped: row.userTyped,
          exchangeLeg: exchangeLeg,
        ),
        to: to,
        home: home,
      );
      Money amount;
      Money? original;
      var estimated = false;
      int? rateE9;
      FxRateSource? source;
      var ask = false;
      switch (plan) {
        case RestoreKeep(:final askRate, :final resolveAsk):
          if (askRate && !row.hasOpenRateItem) {
            await _askRate(row.id, to);
          } else if (resolveAsk && row.hasOpenRateItem) {
            await _answerRate(row.id, now);
          }
          continue;
        case RestoreNative(amount: final native):
          amount = native;
        case RestoreConvert(:final foreign):
          final rate = await rateOf(foreign.currency);
          final converted = rate == null
              ? null
              : convertAtRate(foreign, to, rate);
          if (rate == null || converted == null) {
            amount = foreign;
            ask = true;
          } else {
            amount = converted;
            original = foreign;
            estimated = true;
            rateE9 = rate;
            source = FxRateSource.daily;
          }
      }
      final same =
          amount == row.amount &&
          original == row.original &&
          estimated == row.estimated &&
          rateE9 == row.rateE9 &&
          source == row.rateSource;
      if (!same) {
        await _store.restoreFx(
          row.id,
          amount: amount,
          original: original,
          estimated: estimated,
          rateE9: rateE9,
          rateSource: source,
          atMs: now,
        );
        // T-375: the pair stays linked; its kind follows the legs'
        // currencies (D-28/D-29). The other leg is never written.
        final newKind = pair == null || amount.currency == row.amount.currency
            ? null
            : pairKindAfterRestore(
                pair.kind,
                leg: amount.currency,
                other: pair.otherCurrency,
              );
        if (pair != null && newKind != null) {
          await _store.setTransferPairKind(pair.id, newKind);
        }
        await _store.insertResolvedReview(
          id: _newId(),
          kind: ReviewKind.lowConfidence,
          resolution: ReviewReason.fxRestoredResolution,
          atMs: now,
          txnId: row.id,
          payload: {
            'reason': ReviewReason.fxRestored,
            'previousAmount': row.amount.toJson(),
            'previousOriginal': ?row.original?.toJson(),
            'rateE9': ?row.rateE9,
            'rateSource': ?row.rateSource?.code,
            if (newKind != null) 'previousPairKind': pair?.kind,
          },
        );
        local.txn(row.id, accountId, row.occurredAtMs, row.tzOffsetMin);
        final otherId = pair?.otherId;
        final otherAccount = pair?.otherAccountId;
        final otherAt = pair?.otherOccurredAtMs;
        final otherTz = pair?.otherTzOffsetMin;
        if (otherId != null &&
            otherAccount != null &&
            otherAt != null &&
            otherTz != null) {
          // The other leg's cycle reads this pair (exchange or transfer).
          local.txn(otherId, otherAccount, otherAt, otherTz);
        }
      }
      if (ask && !row.hasOpenRateItem) {
        await _askRate(row.id, to);
      } else if (!ask && row.hasOpenRateItem && amount.currency == to) {
        await _answerRate(row.id, now);
      }
      if (!same) await _runHooks(row.id, accountId, inserted: false);
    }
  }

  /// The «ما عرفناش السعر» item of [txnId] (the account is in [currency]).
  Future<void> _askRate(String txnId, Currency currency) => _review(
    kind: ReviewKind.lowConfidence,
    txnId: txnId,
    payload: {'reason': ReviewReason.fxRateMissing, 'currency': currency.code},
  );

  Future<void> _answerRate(String txnId, int now) =>
      _store.resolveOpenReviewsOf(
        txnId: txnId,
        reason: ReviewReason.fxRateMissing,
        resolution: ReviewReason.fxRateMissingAccountResolution,
        atMs: now,
      );

  /// How a purchase (T-376: or an income or transfer leg) is stored on
  /// [account]: in the account's currency, the
  /// bank's amount when the message has it (exact, rate implied), else
  /// converted at the daily rate (estimated). No usable rate: as the
  /// message says, flagged [_FxPlan.rateMissing] (never silent).
  ///
  /// Only a message amount foreign to the institution ([home]) is
  /// converted (the same test as [_foreignAmountOf], M1): a home-currency
  /// purchase on an account in another currency (EGP on a USD card) is the
  /// bank's own amount and is kept as stated, exact, never turned into an
  /// estimate in the account's currency (documented exception to "stored in
  /// the account's currency"; it counts in the EGP totals).
  Future<_FxPlan> _fxPlan(
    Account account,
    Money amount,
    Money? original,
    TxnDirection direction, {
    required Currency? home,
  }) async {
    final plain = _FxPlan(amount, original);
    if (!_fxStoredDirections.contains(direction)) return plain;
    final acct = account.defaultCurrency;
    if (amount.currency == acct) {
      if (original == null || original.currency == acct) return plain;
      final rate = impliedRateE9(original, amount);
      return _FxPlan(
        amount,
        original,
        rateE9: rate,
        source: rate == null ? null : FxRateSource.bank,
      );
    }
    // The message is in another currency than the account. An original in a
    // third currency is not ours to guess: keep the message as it is.
    if (original != null || !amount.isPositive) return plain;
    if (home != null && amount.currency == home) return plain;
    final rate = await _store.dailyRateE9(
      base: amount.currency.code,
      quote: acct.code,
      notBeforeMs: _nowMs() - _fxRateMaxAgeMs,
    );
    final converted = rate == null ? null : convertAtRate(amount, acct, rate);
    if (rate == null || converted == null) {
      return _FxPlan(amount, null, rateMissing: true);
    }
    return _FxPlan(
      converted,
      amount,
      estimated: true,
      rateE9: rate,
      source: FxRateSource.daily,
    );
  }

  /// Step 5b: the stored purchase this message is another copy of, by its
  /// [foreign] amount: same institution and direction, last-4 and merchant
  /// compatible, and either another source within the cross-channel window
  /// (same status class) or pending → posted within the pending window.
  /// Exactly one → merged (and an estimate replaced by the bank's amount);
  /// none → null; several → null plus their ids, for the `possibleDuplicate`
  /// item of the row the normal path then stores (never merged).
  Future<(IngestOutcome?, List<String>)> _foreignTwin(
    _Prepared p,
    _BatchScope b,
    _Changes local,
    ParseParsed r, {
    required Money foreign,
    required TxnDirection direction,
    required TxnStatus status,
    required int occurredMs,
    required String? merchantNorm,
  }) async {
    final f = r.fields;
    final inst = r.institutionCode;
    // The message states the bank's billed amount for [foreign].
    final billed =
        f.originalAmount == foreign && f.amount?.currency != foreign.currency;
    final found = await _store.foreignTwinCandidates(
      institution: inst,
      direction: direction.code,
      originalCurrency: foreign.currency.code,
      originalMinor: foreign.minor,
      fromMs: occurredMs - kPendingWindowMs,
      toMs: occurredMs + kPendingWindowMs,
      // FU-416: only a message with the bank's billed amount can convert a
      // row kept in the purchase's currency.
      includeRateMissing: billed,
    );
    final source = p.txnSource!.code;
    // T-372: a copy of a message already merged into the row (e.g. the
    // notification of the bank's confirming SMS) is the same purchase.
    bool nearCopy(TxnCandidate c) {
      final rx = c.copyRxMs;
      return rx != null &&
          (p.m.receivedAtMs - rx).abs() <= kCrossChannelWindowMinutes * 60000;
    }

    bool crossChannel(TxnCandidate c) =>
        c.source != source &&
        statusClassOf(c.status) == statusClassOf(status) &&
        (withinCrossChannelWindow(
              occurredA: occurredMs,
              occurredB: c.occurredAtMs,
              receivedA: p.m.receivedAtMs,
              receivedB: c.rawReceivedAtMs,
            ) ||
            nearCopy(c));
    bool settles(TxnCandidate c) {
      if (c.isDeleted) return false;
      if (c.status == TxnStatus.pending && status == TxnStatus.posted) {
        return occurredMs >= c.occurredAtMs - kPendingSlackMs &&
            occurredMs <= c.occurredAtMs + kPendingWindowMs;
      }
      if (c.status == TxnStatus.posted && status == TxnStatus.pending) {
        return c.occurredAtMs >= occurredMs - kPendingSlackMs &&
            c.occurredAtMs <= occurredMs + kPendingWindowMs;
      }
      return false;
    }

    // T-372 (D-100 4, FU-417): the same sender later confirms a posted
    // estimate (or a row kept with no rate) with the bank's amount: same
    // card exactly, both posted, the estimate at most 7 days older. A
    // deleted row counts (the message folds into it; it is never changed).
    // T-377 (FU-470): a credit rarely names a merchant, so a reference or
    // counterparty both sides carry must agree.
    final ref = _matchKey(f.ref);
    final party = _counterpartyOf(f.counterparty);
    bool sameParty(TxnCandidate c) {
      final mine = ref;
      final theirs = _matchKey(c.referenceNo);
      if (mine != null && theirs != null && mine != theirs) return false;
      final value = _matchKey(c.counterpartyValue);
      if (party != null &&
          value != null &&
          c.counterpartyKind == party.$1 &&
          _matchKey(party.$2) != value) {
        return false;
      }
      return true;
    }

    bool confirms(TxnCandidate c) =>
        billed &&
        sameParty(c) &&
        c.source == source &&
        c.status == TxnStatus.posted &&
        status == TxnStatus.posted &&
        ((c.amountEstimated && c.fxRateSource == FxRateSource.daily) ||
            c.fxRateMissing) &&
        _last4Key(f.last4) == _last4Key(c.accountLast4) &&
        c.occurredAtMs <= occurredMs + kPendingSlackMs &&
        c.occurredAtMs >= occurredMs - kPendingWindowMs;

    bool sameCard(TxnCandidate c) =>
        last4Compatible(f.last4, c.accountLast4) &&
        merchantCompatible(merchantNorm, c.merchantNorm);
    var matches = [
      for (final c in found)
        if (sameCard(c) && (crossChannel(c) || settles(c))) c,
    ];
    // A copy or a settle is the stronger tie: the confirmation rule is
    // tried only when neither matched.
    var confirmation = false;
    if (matches.isEmpty) {
      matches = [
        for (final c in found)
          if (sameCard(c) && confirms(c)) c,
      ];
      confirmation = matches.length == 1;
    }
    if (matches.length != 1) {
      return (null, [for (final c in matches) c.id]);
    }
    final target = matches.single;
    final isCopy = !confirmation && crossChannel(target);
    if (isCopy &&
        await _store.hasCrossChannelCopy(
          target.id,
          source,
          statusClass: _markClass(status),
        )) {
      // T-286: that purchase already took a copy from this source: this
      // message is another real purchase.
      return (null, const <String>[]);
    }
    final rawId = await _insertRaw(
      p,
      status: RawStatus.parsed,
      institution: inst,
      templateId: r.templateId,
      templateVersion: r.templateVersion,
    );
    if (p.m.origin != MessageOrigin.reparse && !target.isDeleted) {
      await _reconcile(
        p,
        local,
        r,
        target,
        rawId: rawId,
        foreign: foreign,
        settle:
            target.status == TxnStatus.pending && status == TxnStatus.posted,
      );
    }
    await _attach(local, b, target, r, occurredMs);
    if (isCopy) {
      await _markCopy(p, rawId, target.id, statusClass: _markClass(status));
      local.diag(IngestDiag.mergeCrossChannel);
      return (IngestMergedCrossChannel(target.id), const <String>[]);
    }
    if (confirmation) {
      // The mark links this message to the row, so its copy on another
      // channel merges here too (`copyRxMs`).
      await _markCopy(p, rawId, target.id, statusClass: _markClass(status));
    }
    local.diag(IngestDiag.mergePending);
    return (IngestMergedPending(target.id), const <String>[]);
  }

  /// The FX side of a merge into [target]: the status when it settles, and
  /// the bank's billed amount when this message has it and [target] is an
  /// estimate (estimate cleared, source bank, implied rate, audit item). An
  /// exact amount (bank or user) is never overwritten; a different one goes
  /// to review. A user-verified row only changes status.
  Future<void> _reconcile(
    _Prepared p,
    _Changes local,
    ParseParsed r,
    TxnCandidate target, {
    required String rawId,
    required Money foreign,
    required bool settle,
  }) async {
    final f = r.fields;
    final amount = f.amount!;
    final now = _nowMs();
    // The bank's amount: this message names [foreign] as the original and
    // charges in the stored row's currency.
    // FU-416: a row kept in [foreign] (no rate was known) takes the bank's
    // amount in its account's currency; [foreign] becomes its original.
    final kept = target.fxRateMissing && target.amount == foreign;
    final billedCurrency = kept
        ? target.accountCurrency
        : target.amount.currency.code;
    final billed =
        f.originalAmount == foreign &&
            amount.currency != foreign.currency &&
            amount.currency.code == billedCurrency
        ? amount
        : null;
    final rate = billed == null ? null : impliedRateE9(foreign, billed);
    // T-372 (FU-417): an estimate's amount is never the user's (the user's
    // own amount or rate clears the flag), nor is a kept amount whose
    // «ما عرفناش السعر» item is still open: the bank's amount replaces it
    // even when the user edited the row (category, note, splits stay).
    // Offset links cap it: never below what they hold, never a currency
    // change under them (`trg_txn_offset_bu`). Split shares likewise.
    var replace =
        ((target.amountEstimated &&
                target.fxRateSource == FxRateSource.daily) ||
            kept) &&
        billed != null &&
        rate != null;
    if (replace && billed != target.amount) {
      final linked = await _store.offsetLinkedMinor(target.id);
      if (linked > 0 && (kept || linked > billed.minor)) replace = false;
      // Split shares are in the row's currency too: never change it under
      // them, nor cut the amount below them.
      final shares = await _store.splitSharesMinor(target.id);
      if (shares != null && (kept || shares > billed.minor)) replace = false;
    }
    // T-376/T-377 (FU-471): a kept transfer leg with no pair is switched
    // like an income. In a pair it is switched too and the pair re-kinded
    // (T-375 `pairKindAfterRestore`: two currencies → cross_currency); the
    // other leg is never written. A leg of an exchange inside one account
    // is never switched (one currency on both legs of one account is not
    // an exchange): it gets the settledAmountDiffers item.
    RestorePair? pair;
    if (replace &&
        kept &&
        (target.direction == TxnDirection.transferIn ||
            target.direction == TxnDirection.transferOut)) {
      pair = await _store.transferPairOf(target.id);
      if (pair != null &&
          (pair.kind == RestorePairKind.fxConversion ||
              pair.otherAccountId == target.accountId)) {
        replace = false;
      }
    }
    final patch = TxnPatch(
      status: settle ? TxnStatus.posted : null,
      amount: replace && billed != target.amount ? billed : null,
      originalAmount: replace && kept ? foreign : null,
      confirmFx: replace ? rate : null,
    );
    if (!patch.isEmpty) {
      await _store.updateTxn(target.id, patch, atMs: now);
      local.txn(
        target.id,
        target.accountId,
        target.occurredAtMs,
        target.tzOffsetMin,
      );
    }
    if (replace && pair != null && billed != null) {
      final newKind = pairKindAfterRestore(
        pair.kind,
        leg: billed.currency,
        other: pair.otherCurrency,
      );
      if (newKind != null) {
        await _store.setTransferPairKind(pair.id, newKind);
      }
      final otherId = pair.otherId;
      final otherAccount = pair.otherAccountId;
      final otherAt = pair.otherOccurredAtMs;
      final otherTz = pair.otherTzOffsetMin;
      if (otherId != null &&
          otherAccount != null &&
          otherAt != null &&
          otherTz != null) {
        // The other leg's cycle reads this pair (exchange or transfer).
        local.txn(otherId, otherAccount, otherAt, otherTz);
      }
    }
    if (replace && kept) {
      // The open «ما عرفناش السعر» item is answered by the bank.
      await _store.resolveOpenReviewsOf(
        txnId: target.id,
        reason: ReviewReason.fxRateMissing,
        resolution: ReviewReason.fxRateMissingBankResolution,
        atMs: now,
      );
    } else if (replace) {
      await _store.insertResolvedReview(
        id: _newId(),
        kind: ReviewKind.lowConfidence,
        resolution: ReviewReason.fxEstimateConfirmedResolution,
        atMs: now,
        rawMessageId: rawId,
        txnId: target.id,
        payload: {
          'reason': ReviewReason.fxEstimateConfirmed,
          'estimatedAmount': target.amount.toJson(),
          'rateE9': ?target.fxRateE9,
          'rateSource': ?target.fxRateSource?.code,
        },
      );
    } else if (billed != null && billed != target.amount) {
      await _review(
        kind: ReviewKind.lowConfidence,
        rawId: rawId,
        txnId: target.id,
        payload: {
          'reason': 'settledAmountDiffers',
          'settledAmount': billed.toJson(),
        },
      );
    }
    if (!target.isUserVerified || replace) {
      await _insertFee(
        p,
        local,
        r,
        rawId: rawId,
        purchaseId: target.id,
        accountId: target.accountId,
        occurredMs: target.occurredAtMs,
        offsetMin: target.tzOffsetMin,
        userConfirmed: false,
      );
    }
  }

  /// The fee row of purchase [purchaseId]: `dedupe_key` = [fxFeeKeyOf]
  /// (the link; also why a second copy of the message adds no second fee),
  /// category `sys:fees` when the catalog has it.
  Future<void> _insertFee(
    _Prepared p,
    _Changes local,
    ParseParsed r, {
    required String rawId,
    required String purchaseId,
    required String accountId,
    required int occurredMs,
    required int offsetMin,
    required bool userConfirmed,
  }) async {
    final fee = r.fields.fee;
    if (fee == null || !fee.isPositive) return;
    // Included fee: already inside the amount (BR-FEE-02, T-390). It is a
    // note on the parent, never a second transaction: no spend query reads
    // `fee_notes`, and writing it again replaces it (a replayed or merged
    // copy leaves one note).
    if (r.fields.feeIncluded) {
      await _store.upsertFeeNote(
        txnId: purchaseId,
        fee: fee,
        feeType: _feeTypeCode(r),
      );
      return;
    }
    final key = fxFeeKeyOf(purchaseId);
    final existing = await _store.crossChannelCandidates(
      dedupeKey: key,
      fromMs: occurredMs - kPendingWindowMs,
      toMs: occurredMs + kPendingWindowMs,
    );
    if (existing.isNotEmpty) return;
    final categoryId = await _store.categoryExists(kFxFeeCategoryId)
        ? kFxFeeCategoryId
        : null;
    final id = _newId();
    await _store.insertTxn(
      TxnInsert(
        id: id,
        accountId: accountId,
        rawMessageId: rawId,
        source: p.txnSource!,
        direction: TxnDirection.fee,
        status: TxnStatus.posted,
        amount: fee,
        occurredAtMs: occurredMs,
        tzOffsetMin: offsetMin,
        categoryId: categoryId,
        categorySource: categoryId == null
            ? CategorySource.none
            : CategorySource.heuristic,
        isUserVerified: userConfirmed,
        templateId: r.templateId,
        parseConfidencePermille: r.confidencePermille,
        dedupeKey: key,
        createdAtMs: _nowMs(),
        feeType: _feeTypeCode(r),
      ),
    );
    local.txn(id, accountId, occurredMs, offsetMin);
    await _runHooks(id, accountId, inserted: true);
  }

  /// The `FeeTypeCode` of a parsed fee (`other` when the parser named none).
  static String _feeTypeCode(ParseParsed r) =>
      (r.fields.feeType ?? FeeType.other).wire;

  /// T-390, re-parse of a `parsed` row: a fee stated inside the amount gets
  /// its note (written again it is replaced, so exactly one), and the fee
  /// rows of the message still typed `other` take the type the current
  /// registry names. Never adds a transaction, never touches a verified or
  /// deleted row. True when something was written.
  Future<bool> _reparseFees(StoredRaw row, ParseParsed r, CreateTxn d) async {
    var wrote = false;
    final fee = r.fields.fee;
    if (d.direction != TxnDirection.fee &&
        fee != null &&
        fee.isPositive &&
        r.fields.feeIncluded) {
      final parent = await _store.parentTxnIdOfRaw(row.id);
      if (parent != null) {
        // T-391 (FU-506): never over a note the user changed or removed.
        wrote = await _store.upsertFeeNoteUnlessUserOwned(
          txnId: parent,
          fee: fee,
          feeType: _feeTypeCode(r),
        );
      }
    }
    final type = _feeTypeCode(r);
    if (type != FeeType.other.wire &&
        (d.direction == TxnDirection.fee ||
            (fee != null && !r.fields.feeIncluded))) {
      wrote |= await _store.retypeFeeRows(row.id, type, atMs: _nowMs()) > 0;
    }
    return wrote;
  }

  /// T-272 (FR-PAR-12, D-86): one conversion message → two legs in one
  /// account (`transfer_out` of the money sent, `transfer_in` of the money
  /// received) and one `fx_conversion` pair, all in this message's
  /// savepoint. Amounts stay exact in their own currencies; the bank's rate
  /// is the ratio of the two legs. Nothing is merged: a possible duplicate
  /// is stored with a review item so no leg is ever lost.
  Future<IngestOutcome> _exchange(
    _Prepared p,
    _BatchScope b,
    _Changes local,
    ParseParsed r,
  ) async {
    final f = r.fields;
    final sent = f.amount;
    final received = f.originalAmount;
    if (sent == null || received == null || !isValidExchange(f)) {
      return _unrecognized(
        p,
        ParseUnrecognized(
          UnrecognizedReason.invalidAmount,
          institutionCode: r.institutionCode,
          templateId: r.templateId,
        ),
      );
    }
    final userConfirmed = p.m.origin == MessageOrigin.userConfirmed;
    final inst = r.institutionCode;
    final (occurredMs, offsetMin) = _occurred(f.occurredAt);
    final outKey = dedupeKeyOf(inst, TxnDirection.transferOut, sent);
    final inKey = dedupeKeyOf(inst, TxnDirection.transferIn, received);

    // Dedupe 2 on the sent leg. Merged only when both legs match one stored
    // exchange (T-281); otherwise a second pair plus a review item.
    final matches = crossChannelMatches(
      NewTxnKeys(
        source: p.txnSource!.code,
        status: TxnStatus.posted,
        occurredAtMs: occurredMs,
        receivedAtMs: p.m.receivedAtMs,
        last4: f.last4,
      ),
      await _store.crossChannelCandidates(
        dedupeKey: outKey,
        fromMs: occurredMs - kCrossChannelFetchMs,
        toMs: occurredMs + kCrossChannelFetchMs,
      ),
    );
    if (userConfirmed && matches.isNotEmpty) {
      return IngestPossibleDuplicate([for (final c in matches) c.id]);
    }

    // T-281 (FU-364): the same conversion seen on another channel. When the
    // sent leg matches exactly one out leg of a live exchange pair and the
    // received leg matches that pair's in leg (same keys, window and last-4
    // rules as dedupe 2), the message joins the stored exchange: no second
    // pair, the stored legs stay exactly as they are (no field fill: a
    // patch could move one leg to another account or give the out leg the
    // received amount as its original amount). T-286 (FU-383): an exchange
    // that already took a copy from this message's source is not merged
    // again; the message is a second, real conversion.
    if (matches.length == 1 &&
        !matches.single.isDeleted &&
        !await _store.hasCrossChannelCopy(
          matches.single.id,
          p.txnSource!.code,
        )) {
      final target = matches.single;
      final inLeg = await _store.exchangeInLegOf(target.id);
      if (inLeg != null) {
        final inMatches = crossChannelMatches(
          NewTxnKeys(
            source: p.txnSource!.code,
            status: TxnStatus.posted,
            occurredAtMs: occurredMs,
            receivedAtMs: p.m.receivedAtMs,
            last4: f.last4,
          ),
          await _store.crossChannelCandidates(
            dedupeKey: inKey,
            fromMs: occurredMs - kCrossChannelFetchMs,
            toMs: occurredMs + kCrossChannelFetchMs,
          ),
        );
        if (inMatches.length == 1 &&
            inMatches.single.id == inLeg &&
            inMatches.single.accountId == target.accountId) {
          final rawId = await _insertRaw(
            p,
            status: RawStatus.parsed,
            institution: inst,
            templateId: r.templateId,
            templateVersion: r.templateVersion,
          );
          await _markCopy(p, rawId, target.id);
          final balance = f.balance;
          await _recordBalance(
            local,
            accountId: target.accountId,
            occurredAtMs: occurredMs,
            balance: balance,
            available: f.available,
            sourceTxnId:
                balance != null && balance.currency == received.currency
                ? inLeg
                : target.id,
          );
          local.diag(IngestDiag.mergeCrossChannel);
          return IngestMergedCrossChannel(target.id);
        }
      }
    }

    final account = await _resolve(
      local,
      institution: inst,
      last4: f.last4,
      currency: sent.currency,
      label: b.labels.institutionLabel(_pipeline.registry, inst),
      kind: inferAccountKind(
        event: r.event.wire,
        balanceIsAvailableLimit: f.balanceIsAvailableLimit,
        hasLast4: f.last4 != null,
      ),
    );
    final rawId = await _insertRaw(
      p,
      status: RawStatus.parsed,
      institution: inst,
      templateId: r.templateId,
      templateVersion: r.templateVersion,
    );
    final outId = _newId();
    final inId = _newId();
    final now = _nowMs();
    final balance = f.balance;
    for (final (id, direction, amount, key) in [
      (outId, TxnDirection.transferOut, sent, outKey),
      (inId, TxnDirection.transferIn, received, inKey),
    ]) {
      await _store.insertTxn(
        TxnInsert(
          id: id,
          accountId: account.id,
          rawMessageId: rawId,
          source: p.txnSource!,
          direction: direction,
          status: TxnStatus.posted,
          amount: amount,
          occurredAtMs: occurredMs,
          tzOffsetMin: offsetMin,
          categorySource: CategorySource.none,
          isUserVerified: userConfirmed,
          referenceNo: _nonEmpty(f.ref),
          balanceAfterMinor:
              balance != null && balance.currency == amount.currency
              ? balance.minor
              : null,
          templateId: r.templateId,
          parseConfidencePermille: r.confidencePermille,
          dedupeKey: key,
          createdAtMs: now,
        ),
      );
      local.txn(id, account.id, occurredMs, offsetMin);
    }
    await _store.insertExchangePair(
      id: _newId(),
      outTxnId: outId,
      inTxnId: inId,
      createdAtMs: now,
    );
    await _recordBalance(
      local,
      accountId: account.id,
      occurredAtMs: occurredMs,
      balance: f.balance,
      available: f.available,
      sourceTxnId: balance != null && balance.currency == received.currency
          ? inId
          : outId,
    );
    if (matches.isNotEmpty) {
      await _review(
        kind: ReviewKind.lowConfidence,
        rawId: rawId,
        txnId: outId,
        payload: {
          'reason': 'possibleDuplicate',
          'candidateTxnIds': [for (final c in matches) c.id],
        },
      );
    }
    if (r.needsReview) {
      await _review(
        kind: ReviewKind.lowConfidence,
        rawId: rawId,
        txnId: outId,
        payload: {
          'reason': 'lowConfidence',
          'confidencePermille': r.confidencePermille,
          'reasons': [for (final x in r.reasons) x.name],
        },
      );
    }
    await _runHooks(outId, account.id, inserted: true);
    await _runHooks(inId, account.id, inserted: true);
    return IngestInserted(outId);
  }

  /// Cross-channel attach (§5) and the symmetric late-pending attach: only
  /// NULL fields of [target] are filled; a user-verified or soft-deleted
  /// target is never modified (a deleted payment stays exactly as the user
  /// left it). The new message's balance is recorded either way.
  Future<void> _attach(
    _Changes local,
    _BatchScope b,
    TxnCandidate target,
    ParseParsed r,
    int occurredMs,
  ) async {
    final f = r.fields;
    var accountId = target.accountId;
    if (!target.isUserVerified && !target.isDeleted) {
      String? moveTo;
      if (target.accountLast4 == null && f.last4 != null) {
        final card = await _resolve(
          local,
          institution: r.institutionCode,
          last4: f.last4,
          currency: target.amount.currency,
          label: b.labels.institutionLabel(
            _pipeline.registry,
            r.institutionCode,
          ),
          kind: inferAccountKind(
            event: r.event.wire,
            balanceIsAvailableLimit: f.balanceIsAvailableLimit,
            hasLast4: true,
          ),
        );
        if (card.id != target.accountId) moveTo = card.id;
      }
      final merchantNorm = _nonEmpty(f.merchant?.key);
      final merchantRaw = _nonEmpty(f.merchant?.display);
      final gainsMerchant = target.merchantNorm == null && merchantNorm != null;
      final counterparty = target.counterpartyValue == null
          ? _counterpartyOf(f.counterparty)
          : null;
      _Category? category;
      if (target.categorySource == CategorySource.none &&
          (gainsMerchant || counterparty != null)) {
        final c = await _categorize(
          b.categorizer,
          merchantRaw: target.merchantRaw ?? merchantRaw,
          merchantNorm: target.merchantNorm ?? merchantNorm,
          counterpartyKind: target.counterpartyValue != null
              ? target.counterpartyKind
              : counterparty?.$1,
          counterpartyValue: target.counterpartyValue ?? counterparty?.$2,
          eventCategoryId: ingestEventCategoryOf(r.event),
        );
        if (c.source != CategorySource.none) category = c;
      }
      final balance = f.balance;
      final confidence = target.parseConfidencePermille;
      final patch = TxnPatch(
        accountId: moveTo,
        originalAmount: target.originalAmount == null ? f.originalAmount : null,
        merchantRaw: target.merchantRaw == null ? merchantRaw : null,
        merchantNorm: gainsMerchant ? merchantNorm : null,
        counterpartyKind: counterparty?.$1,
        counterpartyValue: counterparty?.$2,
        referenceNo: target.referenceNo == null ? _nonEmpty(f.ref) : null,
        balanceAfterMinor:
            target.balanceAfterMinor == null &&
                balance != null &&
                balance.currency == target.amount.currency
            ? balance.minor
            : null,
        parseConfidencePermille:
            confidence == null || r.confidencePermille > confidence
            ? r.confidencePermille
            : null,
        categoryId: category?.categoryId,
        categorySource: category?.source,
        catalogMerchantId: category?.catalogMerchantId,
      );
      if (!patch.isEmpty) {
        await _store.updateTxn(target.id, patch, atMs: _nowMs());
        local.txn(
          target.id,
          target.accountId,
          target.occurredAtMs,
          target.tzOffsetMin,
        );
        if (moveTo != null) {
          accountId = moveTo;
          local.txn(target.id, moveTo, target.occurredAtMs, target.tzOffsetMin);
        }
      }
    }
    await _recordBalance(
      local,
      accountId: accountId,
      occurredAtMs: occurredMs,
      balance: f.balance,
      available: f.available,
      sourceTxnId: target.id,
    );
    await _runHooks(target.id, accountId, inserted: false);
  }

  /// A settled (or posted) message for pending [p] (A-63): P gets the
  /// settled amount, the original amount if given, status `posted`, and its
  /// NULL fields filled. A user-verified P only changes status (plus a
  /// review item when the amounts differ).
  Future<void> _settle(
    _Changes local,
    TxnCandidate p,
    ParseParsed r,
    Money amount,
    int occurredMs,
  ) async {
    final f = r.fields;
    final now = _nowMs();
    final amountDiffers = amount != p.amount;
    if (p.isUserVerified) {
      await _store.updateTxn(
        p.id,
        const TxnPatch(status: TxnStatus.posted),
        atMs: now,
      );
      if (amountDiffers) {
        await _review(
          kind: ReviewKind.lowConfidence,
          txnId: p.id,
          payload: {
            'reason': 'settledAmountDiffers',
            'settledAmount': amount.toJson(),
          },
        );
      }
    } else {
      final merchantNorm = _nonEmpty(f.merchant?.key);
      final counterparty = p.counterpartyValue == null
          ? _counterpartyOf(f.counterparty)
          : null;
      final balance = f.balance;
      final institution = p.accountInstitution ?? r.institutionCode;
      await _store.updateTxn(
        p.id,
        TxnPatch(
          status: TxnStatus.posted,
          amount: amountDiffers ? amount : null,
          dedupeKey: amountDiffers
              ? dedupeKeyOf(institution, p.direction, amount)
              : null,
          originalAmount: f.originalAmount,
          merchantRaw: p.merchantRaw == null
              ? _nonEmpty(f.merchant?.display)
              : null,
          merchantNorm: p.merchantNorm == null ? merchantNorm : null,
          counterpartyKind: counterparty?.$1,
          counterpartyValue: counterparty?.$2,
          referenceNo: p.referenceNo == null ? _nonEmpty(f.ref) : null,
          balanceAfterMinor:
              p.balanceAfterMinor == null &&
                  balance != null &&
                  balance.currency == amount.currency
              ? balance.minor
              : null,
        ),
        atMs: now,
      );
    }
    local.txn(p.id, p.accountId, p.occurredAtMs, p.tzOffsetMin);
    await _recordBalance(
      local,
      accountId: p.accountId,
      occurredAtMs: occurredMs,
      balance: f.balance,
      available: f.available,
      sourceTxnId: p.id,
    );
    await _runHooks(p.id, p.accountId, inserted: false);
  }

  // ---------------------------------------------------------------------
  // Generic results (FU-080, A-66).

  Future<IngestOutcome> _generic(
    _Prepared p,
    _BatchScope b,
    _Changes local,
    ParseGeneric g,
  ) async {
    CaptureSenderState? row;
    for (final s in b.ctx.captureSenders) {
      if (senderKeyOf(s.channel, s.sender) == p.senderKey &&
          s.channel == _senderChannelOf(p.m.channel)) {
        row = s;
        break;
      }
    }
    final disposition = genericDisposition(
      confirmedCount: row?.confirmedCount ?? 0,
      alwaysCapture: row?.alwaysCapture ?? false,
    );
    final direction = genericTxnDirection(g);
    // SMS-AUTO: a known bank's clear, unambiguous message is saved without
    // review (no review item); the A-66 path (3 confirmations + "always
    // capture") still saves other senders' messages, flagged low-confidence.
    final backgroundOrigin =
        p.m.origin.isBackground || p.m.origin == MessageOrigin.reparse;
    var confident =
        direction != null &&
        backgroundOrigin &&
        genericAutoSaveEligible(g) &&
        kGenericAutoSaveAccount == GenericAutoSaveAccount.senderAccount;
    if (confident) {
      // Never a second copy of a payment already stored (another channel,
      // an earlier copy of the same text): a likely duplicate goes to review.
      final (atMs, _) = _occurred(g.occurredAt);
      final found = await _store.crossChannelCandidates(
        dedupeKey: dedupeKeyOf(g.institutionCode!, direction, g.amount),
        fromMs: atMs - kCrossChannelFetchMs,
        toMs: atMs + kCrossChannelFetchMs,
      );
      confident = !found.any(
        (c) =>
            !c.isDeleted &&
            last4Compatible(g.last4, c.accountLast4) &&
            withinCrossChannelWindow(
              occurredA: atMs,
              occurredB: c.occurredAtMs,
              receivedA: p.m.receivedAtMs,
              receivedB: c.rawReceivedAtMs,
            ),
      );
    }
    final autoSave =
        confident ||
        (disposition == GenericDisposition.autoSaveLowConfidence &&
            direction != null &&
            p.m.origin.isBackground &&
            kGenericAutoSaveAccount == GenericAutoSaveAccount.senderAccount);
    if (!autoSave) {
      final rawId = await _insertRaw(
        p,
        status: RawStatus.review,
        institution: g.institutionCode,
      );
      // FU-243: a generic result from a known bank is filed under that
      // bank (an unrecognized message of the bank), not as a new sender.
      final known = g.institutionCode != null;
      final kind = known ? ReviewKind.unrecognized : ReviewKind.newSender;
      // SMS-fuzzy: every field the generic reader found goes into the item
      // so the card is prefilled and, when complete, one tap confirms it
      // (FR-PAR-13: still a review item, never saved without the user).
      // Fields only, never message text.
      final (occurredMs, offsetMin) = _occurred(g.occurredAt);
      await _review(
        kind: kind,
        rawId: rawId,
        payload: {
          'generic': true,
          'institutionCode': ?g.institutionCode,
          'institutionLabel': ?(g.institutionCode == null
              ? null
              : b.labels.institutionLabel(
                  _pipeline.registry,
                  g.institutionCode!,
                )),
          'amount': g.amount.toJson(),
          'originalAmount': ?g.originalAmount?.toJson(),
          'direction': ?direction?.code,
          'hasLast4': g.last4 != null,
          'last4': ?g.last4,
          'merchant': ?_nonEmpty(g.merchant?.display),
          'merchantKey': ?_nonEmpty(g.merchant?.key),
          // T-243: the other party of a transfer, stored like InstaPay's.
          'counterpartyKind': ?_counterpartyOf(g.counterparty)?.$1,
          'counterpartyValue': ?_counterpartyOf(g.counterparty)?.$2,
          'event': ?g.event?.name,
          'eventCategory': ?genericEventCategoryOf(
            g.event,
            instapay: hasInstapayCue(p.m.body),
          ),
          'occurredAtMs': occurredMs,
          'tzOffsetMin': offsetMin,
          'dateRead': g.dateRead,
          'source': ?p.txnSource?.code,
          'prefillComplete': g.prefillComplete,
          'fieldConfidence': {
            for (final e in g.fieldConfidence.entries) e.key.name: e.value,
          },
          'confidencePermille': g.confidencePermille,
          'reasons': [for (final x in g.reasons) x.name],
        },
      );
      return IngestReview(rawId, kind);
    }
    final (occurredMs, offsetMin) = _occurred(g.occurredAt);
    final account = await _resolve(
      local,
      // FU-243: a known bank's generic result uses that bank's account
      // (last-4 matched within the institution), never a generic one.
      institution: g.institutionCode ?? _genericInstitution(p.senderKey),
      last4: g.last4,
      currency: g.amount.currency,
      label: g.institutionCode != null
          ? b.labels.institutionLabel(_pipeline.registry, g.institutionCode!)
          : p.m.source.trim().isEmpty
          ? p.senderKey
          : p.m.source.trim(),
      kind: inferAccountKind(hasLast4: g.last4 != null),
    );
    final merchantNorm = _nonEmpty(g.merchant?.key);
    final merchantRaw = _nonEmpty(g.merchant?.display);
    final counterparty = _counterpartyOf(g.counterparty);
    final category = await _categorize(
      b.categorizer,
      merchantRaw: merchantRaw,
      merchantNorm: merchantNorm,
      counterpartyKind: counterparty?.$1,
      counterpartyValue: counterparty?.$2,
      eventCategoryId: genericEventCategoryOf(
        g.event,
        instapay: hasInstapayCue(p.m.body),
      ),
    );
    final rawId = await _insertRaw(p, status: RawStatus.parsed);
    final txnId = _newId();
    await _store.insertTxn(
      TxnInsert(
        id: txnId,
        accountId: account.id,
        rawMessageId: rawId,
        source: p.txnSource!,
        direction: direction!,
        status: TxnStatus.posted,
        amount: g.amount,
        originalAmount: g.originalAmount,
        occurredAtMs: occurredMs,
        tzOffsetMin: offsetMin,
        merchantRaw: merchantRaw,
        merchantNorm: merchantNorm,
        counterpartyKind: counterparty?.$1,
        counterpartyValue: counterparty?.$2,
        catalogMerchantId: category.catalogMerchantId,
        categoryId: category.categoryId,
        categorySource: category.source,
        isUserVerified: false,
        parseConfidencePermille: g.confidencePermille,
        dedupeKey: g.institutionCode == null
            ? null
            : dedupeKeyOf(g.institutionCode!, direction, g.amount),
        createdAtMs: _nowMs(),
      ),
    );
    local.txn(txnId, account.id, occurredMs, offsetMin);
    if (!confident) {
      await _review(
        kind: ReviewKind.lowConfidence,
        rawId: rawId,
        txnId: txnId,
        payload: {
          'reason': 'generic',
          'generic': true,
          'confidencePermille': g.confidencePermille,
          'reasons': [for (final x in g.reasons) x.name],
        },
      );
    }
    await _runHooks(txnId, account.id, inserted: true);
    return IngestInserted(txnId);
  }

  /// `capture_senders.channel` for a raw channel.
  static String _senderChannelOf(String channel) =>
      channel == 'shortcut_message' || channel == 'notification'
      ? channel
      : 'sms';

  /// The `accounts.institution_code` of a generic sender's account: a hash
  /// of the sender key, so no sender text lands in a code column.
  static String _genericInstitution(String senderKey) {
    final digest = sha256.convert(utf8.encode('zg.gen.v1\u0000$senderKey'));
    return 'g_${digest.toString().substring(0, 16)}';
  }

  // ---------------------------------------------------------------------
  // Helpers.

  /// UTC epoch ms and offset of a parser wall clock (EC-10).
  (int, int) _occurred(DateTime wall) {
    final w = DateTime.utc(
      wall.year,
      wall.month,
      wall.day,
      wall.hour,
      wall.minute,
      wall.second,
    );
    final offset = clampTzOffset(_zone.offsetAtWallClock(w));
    return (w.millisecondsSinceEpoch - offset * 60000, offset);
  }

  /// Inserts the raw row (`ON CONFLICT(body_hash) DO NOTHING`); a conflict
  /// throws [_RaceLost], which rolls the message's savepoint back.
  ///
  /// CR-6: in every branch this MUST run before any transaction insert or
  /// update (attach, settle, insert). It is the `ux_raw_body_hash` backstop
  /// behind dedupe 1: a copy that a concurrent writer committed first must
  /// fail here, before it changes a transaction.
  Future<String> _insertRaw(
    _Prepared p, {
    required String status,
    String? institution,
    String? templateId,
    int? templateVersion,
  }) async {
    final old = p.existing;
    if (old != null) {
      // T-076: the row already exists (and keeps its body_hash). Promote it
      // only while it is still in the state this re-parse started from.
      final done = await _store.promoteRaw(
        PromoteRaw(
          id: old.id,
          fromStatus: old.parseStatus,
          toStatus: status,
          registryVersion: _pipeline.registry.registryVersion,
          atMs: _nowMs(),
          institutionCode: institution,
          templateId: templateId,
          templateVersion: templateVersion,
        ),
      );
      if (!done) throw const _RaceLost();
      return old.id;
    }
    final id = _newId();
    final inserted = await _store.insertRaw(
      RawInsert(
        id: id,
        channel: p.m.channel,
        sender: p.m.source,
        institutionCode: institution,
        body: p.m.body,
        bodyHash: p.bodyHash,
        receivedAtMs: p.m.receivedAtMs,
        simSlot: p.m.simSlot,
        parseStatus: status,
        templateId: templateId,
        templateVersion: templateVersion,
        registryVersion: _pipeline.registry.registryVersion,
        createdAtMs: _nowMs(),
      ),
    );
    if (!inserted) throw const _RaceLost();
    return id;
  }

  /// T-286 (FU-383): remembers that [rawId] was merged into [txnId], in
  /// the message's savepoint, so the same source never merges into it again.
  /// FU-389: a mark blocks a merge only for the same status class, so a
  /// pending→posted settle in place does not turn a true copy into a
  /// second expense.
  static String _markClass(TxnStatus s) =>
      s == TxnStatus.pending ? 'pending' : 'posted';

  Future<void> _markCopy(
    _Prepared p,
    String rawId,
    String txnId, {
    String? statusClass,
  }) => _store.recordCrossChannelCopy(
    id: _newId(),
    rawMessageId: rawId,
    txnId: txnId,
    source: p.txnSource!.code,
    atMs: _nowMs(),
    statusClass: statusClass,
  );

  Future<void> _review({
    required String kind,
    String? rawId,
    String? txnId,
    Map<String, Object?>? payload,
  }) => _store.insertReview(
    id: _newId(),
    kind: kind,
    rawMessageId: rawId,
    txnId: txnId,
    payload: payload,
    createdAtMs: _nowMs(),
  );

  Future<Account> _resolve(
    _Changes local, {
    required String institution,
    required String? last4,
    required Currency currency,
    required String label,
    required AccountKind kind,
  }) async => (await _resolveWithCreated(
    local,
    institution: institution,
    last4: last4,
    currency: currency,
    label: label,
    kind: kind,
  )).$1;

  /// [_resolve], also saying whether the account was created.
  Future<(Account, bool)> _resolveWithCreated(
    _Changes local, {
    required String institution,
    required String? last4,
    required Currency currency,
    required String label,
    required AccountKind kind,
  }) async {
    final resolved = await _accounts.resolve(
      AccountHint(
        institutionCode: institution,
        last4: last4,
        currency: currency,
        label: label,
        kind: kind,
      ),
    );
    if (resolved.created) local.created.add(resolved.account.id);
    return (resolved.account, resolved.created);
  }

  Future<void> _recordBalance(
    _Changes local, {
    required String accountId,
    required int occurredAtMs,
    Money? balance,
    Money? available,
    String? sourceTxnId,
  }) async {
    if (balance == null && available == null) return;
    // T-372: a balance or limit states the account's currency.
    await _maybeCorrect(
      local,
      accountId,
      currencyEvidenceOf(
        home: null,
        direction: null,
        amount: null,
        original: null,
        balance: balance,
        available: available,
        atMs: occurredAtMs,
      ),
    );
    // Two figures in different currencies: keep the balance only (never
    // converted, never mixed).
    final avail =
        balance != null &&
            available != null &&
            balance.currency != available.currency
        ? null
        : available;
    if (balance != null) {
      await _checkBalanceJump(accountId, occurredAtMs, balance);
    }
    final changed = await _accounts.recordBalance(
      accountId: accountId,
      asOf: DateTime.fromMillisecondsSinceEpoch(occurredAtMs, isUtc: true),
      balance: balance,
      available: avail,
      sourceTxnId: sourceTxnId,
    );
    if (changed) local.accounts.add(accountId);
  }

  /// T-272 (PO 2026-11-26): a bank-counter exchange sends no SMS, so the
  /// next balance shows more money than the ledger explains. When that rise
  /// is large ([unexplainedBalanceRise]) and another currency had income
  /// lately, ONE review item asks "Did you exchange money?". It is asked per
  /// jump: the next balance compares with this one, so a "no" is never asked
  /// again. Nothing is created here.
  Future<void> _checkBalanceJump(
    String accountId,
    int asOfMs,
    Money balance,
  ) async {
    // FU-366: a jump older than 14 days (inbox catch-up) is not asked about.
    if (asOfMs < _nowMs() - balanceJumpMaxAge.inMilliseconds) return;
    final facts = await _store.balanceJumpFacts(
      accountId: accountId,
      currency: balance.currency.code,
      asOfMs: asOfMs,
      lookbackMs: balanceJumpForeignCreditLookback.inMilliseconds,
    );
    if (facts == null || !facts.foreignCredit) return;
    final rise = unexplainedBalanceRise(
      previous: Money(balance.currency, facts.previousMinor),
      countedEffectMinor: facts.countedEffectMinor,
      reported: balance,
      egpPerUnitE9: facts.egpPerUnitE9,
    );
    if (rise == null) return;
    await _review(
      kind: ReviewKind.lowConfidence,
      payload: {
        'reason': ReviewReason.exchangeBalanceJump,
        'accountId': accountId,
        'amount': rise.toJson(),
        'asOfMs': asOfMs,
      },
    );
  }

  /// Categorize (§8) with T-075's categorizer. A port failure propagates
  /// (never read as "no category"); the stored source is mapped by code.
  static Future<_Category> _categorize(
    Categorizer categorizer, {
    String? merchantRaw,
    String? merchantNorm,
    String? counterpartyKind,
    String? counterpartyValue,
    String? eventCategoryId,
  }) async {
    final d = await categorizer.categorize(
      categorizeInputFor(
        merchantRaw: merchantRaw,
        merchantNorm: merchantNorm,
        counterpartyKind: counterpartyKind,
        counterpartyValue: counterpartyValue,
        eventCategoryId: eventCategoryId,
      ),
    );
    return _Category(
      categoryId: d.categoryId,
      catalogMerchantId: d.catalogMerchantId,
      // `none` when the decision has no category (needs classification).
      source: d.categoryId == null
          ? CategorySource.none
          : CategorySource.fromCode(d.source.code),
    );
  }

  Future<void> _runHooks(
    String txnId,
    String accountId, {
    required bool inserted,
  }) async {
    for (final h in _hooks) {
      await h.afterPersist(
        PersistedTxn(txnId: txnId, accountId: accountId, inserted: inserted),
      );
    }
  }

  static (String, String)? _counterpartyOf(Counterparty? c) {
    if (c == null) return null;
    return switch (c.kind) {
      CounterpartyKind.ipaAddress when _nonEmpty(c.ipa) != null => (
        'ipa',
        c.ipa!.trim(),
      ),
      CounterpartyKind.phone when _nonEmpty(c.phone) != null => (
        'phone',
        c.phone!.trim(),
      ),
      _ when _nonEmpty(c.name) != null => (
        c.ownAccount ? 'own_account' : 'person',
        c.name!.trim(),
      ),
      _ => null,
    };
  }

  /// T-377 (FU-470): [s] trimmed, lower-case, inner spaces collapsed;
  /// null when empty.
  static String? _matchKey(String? s) {
    final t = _nonEmpty(s);
    return t?.toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  static String? _nonEmpty(String? s) {
    if (s == null) return null;
    final t = s.trim();
    return t.isEmpty ? null : t;
  }

  // ---------------------------------------------------------------------
  // After the commit.

  IngestBatchResult _finish(
    List<IncomingMessage> batch,
    _BatchState state, {
    List<String> kept = const [],
  }) {
    final changes = state.changes;
    for (final e in changes.diagCounts.entries) {
      _diag.count(e.key, e.value);
    }
    final accountIds = <String>{
      ...changes.accounts,
      for (final t in changes.txns.values) ...t.accountIds,
    };
    TransactionsChanged? event;
    if (changes.txns.isNotEmpty || accountIds.isNotEmpty) {
      final cycleOf =
          _cycleKeyOf ??
          (int ms, int off) => cycleKeyFor(
            occurredAtMs: ms,
            tzOffsetMin: off,
            schedule: state.schedule,
          );
      event = TransactionsChanged(
        accountIds: accountIds,
        cycleKeys: {
          for (final t in changes.txns.values)
            cycleOf(t.occurredAtMs, t.tzOffsetMin),
        },
      );
      _events?.publish(event);
    }
    final ackable = <String>[];
    final seen = <String>{};
    for (final m in batch) {
      if (kept.contains(m.deliveryId)) continue;
      if (seen.add(m.deliveryId)) ackable.add(m.deliveryId);
    }
    return IngestBatchResult(
      outcomes: state.outcomes,
      ackable: ackable,
      changedTxnIds: changes.txns.keys.toSet(),
      changedAccountIds: accountIds,
      createdAccountIds: changes.created,
      event: event,
      kept: kept,
    );
  }
}

final class _Prepared {
  const _Prepared({
    required this.m,
    required this.result,
    required this.senderKey,
    required this.bodyHash,
    required this.txnSource,
    this.existing,
  });

  /// T-076: the stored row a re-parse works on; its raw row is updated, not
  /// inserted.
  final StoredRaw? existing;
  final IncomingMessage m;
  final ParseResult result;
  final String senderKey;
  final String bodyHash;
  final TxnSource? txnSource;
}

/// What one batch shares: step-0 context, label language, categorizer.
final class _BatchScope {
  const _BatchScope(this.ctx, this.labels, this.categorizer, this.prepared);
  final BatchContext ctx;
  final _LabelLanguage labels;
  final Categorizer categorizer;

  /// T-372: every message of this run (evidence of a new card's currency).
  final List<_Prepared> prepared;
}

/// A categorize decision in stored terms.
final class _Category {
  const _Category({
    required this.source,
    this.categoryId,
    this.catalogMerchantId,
  });
  final String? categoryId;
  final CategorySource source;
  final int? catalogMerchantId;
}

final class _Guard {
  const _Guard(
    this.guard, {
    this.dbIgnoreCheck = false,
    this.userSenders = const {},
  });
  final CaptureGuard guard;

  /// Some ignore rules are not in [guard]: check registry keeps against
  /// the database too.
  final bool dbIgnoreCheck;

  /// `(channel wire, sender key)` the user asked to capture that are not in
  /// [guard]'s user part (it could not hold them).
  final Set<(String, String)> userSenders;

  bool isUserSender(String channelWire, String source) {
    if (userSenders.isEmpty) return false;
    final ch = GuardChannel.fromWire(channelWire);
    if (ch == null) return false;
    return userSenders.contains((ch.wire, guardSourceKey(ch, source)));
  }
}

/// Rolls back a savepoint whose raw insert lost the `body_hash` race.
final class _RaceLost implements Exception {
  const _RaceLost();
}

final class _TxnChange {
  _TxnChange(this.occurredAtMs, this.tzOffsetMin);
  final int occurredAtMs;
  final int tzOffsetMin;
  final Set<String> accountIds = {};
}

/// What one message changed; merged into the batch only when its savepoint
/// committed.
final class _Changes {
  final Map<String, _TxnChange> txns = {};
  final Set<String> accounts = {};
  final Set<String> created = {};
  final Map<String, int> diagCounts = {};

  void txn(String id, String accountId, int occurredAtMs, int tzOffsetMin) {
    txns
        .putIfAbsent(id, () => _TxnChange(occurredAtMs, tzOffsetMin))
        .accountIds
        .add(accountId);
  }

  void diag(String code) => diagCounts[code] = (diagCounts[code] ?? 0) + 1;

  void clear() {
    txns.clear();
    accounts.clear();
    created.clear();
    diagCounts.clear();
  }

  void addAll(_Changes o) {
    for (final e in o.txns.entries) {
      final t = txns.putIfAbsent(
        e.key,
        () => _TxnChange(e.value.occurredAtMs, e.value.tzOffsetMin),
      );
      t.accountIds.addAll(e.value.accountIds);
    }
    accounts.addAll(o.accounts);
    created.addAll(o.created);
    for (final e in o.diagCounts.entries) {
      diagCounts[e.key] = (diagCounts[e.key] ?? 0) + e.value;
    }
  }
}

final class _BatchState {
  final Map<String, IngestOutcome> outcomes = {};
  final _Changes changes = _Changes();
  PaydaySchedule schedule = PaydaySchedule.single(1);

  void addAll(_BatchState o) {
    outcomes.addAll(o.outcomes);
    changes.addAll(o.changes);
    schedule = o.schedule;
  }
}

/// The language of new account labels: `settings.language` (`en…` is
/// English; anything else, or unset, Arabic: the app is RTL-first).
final class _LabelLanguage {
  const _LabelLanguage(this.english);

  factory _LabelLanguage.of(String? stored) =>
      _LabelLanguage(stored != null && stored.trim().startsWith('en'));

  final bool english;

  String institutionLabel(Registry registry, String code) {
    final inst = registry.byCode(code);
    if (inst == null) return code;
    final name = english ? inst.nameEn : inst.nameAr;
    return name.trim().isEmpty ? code : name;
  }
}

/// UTC (tests and callers that pass no zone).
final class _UtcZone implements LocalZone {
  const _UtcZone();
  @override
  int offsetAtInstant(int utcMs) => 0;
  @override
  int offsetAtWallClock(DateTime wallClock) => 0;
}

/// The stored direction of a generic suggestion: its keyword direction,
/// refined by the event hint (a refund, a transfer out or in). Null when the
/// message names no direction (never guessed).
TxnDirection? genericTxnDirection(ParseGeneric g) => switch (g.direction) {
  TemplateDirection.expense =>
    g.event == GenericEvent.transfer || g.event == GenericEvent.ccPayment
        ? TxnDirection.transferOut
        : TxnDirection.expense,
  TemplateDirection.income => switch (g.event) {
    GenericEvent.refund => TxnDirection.refund,
    GenericEvent.transfer || GenericEvent.ccPayment => TxnDirection.transferIn,
    _ => TxnDirection.income,
  },
  _ => null,
};

/// T-309: how one purchase is stored (see `_fxPlan`).
final class _FxPlan {
  const _FxPlan(
    this.amount,
    this.original, {
    this.estimated = false,
    this.rateE9,
    this.source,
    this.rateMissing = false,
  });

  final Money amount;
  final Money? original;
  final bool estimated;
  final int? rateE9;
  final FxRateSource? source;

  /// Another currency than the account's and no usable rate.
  final bool rateMissing;
}
