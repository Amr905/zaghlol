// T-154: CSV and Excel export (FR-EXP-01/02/05, BR-EXP-01). Pure Dart.
//
// Export is user-initiated and is the only way financial data leaves the
// phone besides encrypted backup. Rules enforced here:
//  * Free gets a preview table only (GoldGate.exportPreviewOnly); no file
//    bytes are produced for Free.
//  * Files are written only through [ExportDestination], which the UI binds
//    to a location the user picked, and only after the user acknowledged
//    the "not encrypted" warning. No temp file is created here.
//  * Amounts are exact decimal strings from minor units, never double,
//    never converted; each row carries its own currency.
//  * Free text is neutralised against CSV/formula injection.
//  * T-399: goals and their counted entries go into two more sheets (xlsx)
//    or two more files (csv), amounts in the goal's own unit (currency
//    minor units, or gold milligrams written as grams).
// Nothing here logs; errors never echo cell content.

import 'dart:convert';
import 'dart:typed_data';

import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../categorization/domain/ai_suggestion.dart';
import '../../gold/application/gating.dart';
import '../../transactions/domain/transaction.dart';
import '../../transactions/domain/transaction_repository.dart';

enum ExportFormat { csv, xlsx }

/// Rows shown in the Free preview table.
const int exportPreviewRows = 20;

/// Hard cap on exported rows (keeps memory bounded).
const int exportMaxRows = 200000;

const List<String> exportHeader = [
  'id',
  'date_utc',
  'tz_offset_min',
  'account_id',
  'type',
  'status',
  'amount',
  'currency',
  'original_amount',
  'original_currency',
  'merchant',
  'category_id',
  'source',
  'note',
  'pair',
  'kind',
  // T-356 (FR-LCAT-25): appended last so the columns before keep their
  // positions. See [exportCategorySource].
  'category_source',
  // T-309 (D-97): appended last too. `amount_estimated` 1 = the amount is a
  // daily-rate estimate (≈); `fx_rate`: 1 original = fx_rate of `currency`.
  'amount_estimated',
  'fx_rate',
  'fx_rate_source',
];

/// Every header an export has ever been written with, which the importer
/// reads: the original 14 columns, T-285's 16 (`pair`, `kind`), T-356's 17
/// (`category_source`) and the current 20 (T-309's FX columns last).
List<List<String>> get knownExportHeaders => [
  exportHeader.sublist(0, 14),
  exportHeader.sublist(0, 16),
  exportHeader.sublist(0, 17),
  exportHeader,
];

/// Header of exports written before T-285 (14 columns).
List<String> get legacyExportHeader => exportHeader.sublist(0, 14);

/// `category_source` of an export row whose stored category was not yet
/// confirmed by the user (FR-LCAT-25).
const String exportAiUnconfirmed = 'ai_unconfirmed';

/// T-285: kind values for rows that are one leg of a pair.
const String exportKindExchange = 'exchange';
const String exportKindTransfer = 'transfer';

/// Short stable id shared by both legs of a pair: FNV-1a (64-bit) of the
/// pair id, 10 hex digits. Not the stored id, so the file reveals no
/// internal ids.
String exportPairLabel(String pairId) {
  var h = 0xcbf29ce484222325;
  for (final u in utf8.encode(pairId)) {
    h = ((h ^ u) * 0x100000001b3) & 0xFFFFFFFFFFFFFFFF;
  }
  return (h & 0xFFFFFFFFFF).toRadixString(16).padLeft(10, '0');
}

/// Positions in [exportHeader] the preview table reads.
const int exportColDate = 1;
const int exportColAmount = 6;
const int exportColCurrency = 7;
const int exportColMerchant = 10;

/// Neutralises a cell that a spreadsheet could read as a formula: a leading
/// `=`, `+`, `-`, `@`, tab or CR gets a leading apostrophe. Applied only to
/// free text, never to amounts (which are generated from [Money]).
String neutralizeFormula(String s) {
  if (s.isEmpty) return s;
  const risky = {0x3D, 0x2B, 0x2D, 0x40, 0x09, 0x0D};
  return risky.contains(s.codeUnitAt(0)) ? "'$s" : s;
}

/// The `category_source` column (FR-LCAT-25): the stored source code,
/// except an AI category. That one exports as `user_rule` once the user
/// confirmed the merchant's suggestion (Right made it a user rule), and as
/// [exportAiUnconfirmed] in every other case (unconfirmed, corrected but not
/// yet re-categorised, no suggestion row, unknown state): an AI category is
/// never shown as the user's choice without the user's Right.
String exportCategorySource(CategorySource source, AiSuggestionState? state) =>
    switch (source) {
      CategorySource.ai =>
        state == AiSuggestionState.confirmed
            ? CategorySource.userRule.code
            : exportAiUnconfirmed,
      _ => source.code,
    };

/// One export row as strings, in [exportHeader] order. [aiState] is the
/// state of the row's merchant's AI suggestion (read only for `ai` rows).
///
/// [pairKind] is the stored `transfer_pairs.kind` of the row's pair, when
/// known; exchanges are `fx_conversion` / `cross_currency`.
List<String> exportRow(
  TransactionRecord t, {
  AiSuggestionState? aiState,
  String? pairKind,
}) {
  final pairId = t.transferPairId;
  final orig = t.originalAmount;
  // FU-131: ids are free-form text in the database (a restored or imported
  // row may carry any id), so they are neutralised too.
  return [
    neutralizeFormula(t.id),
    t.occurredAt.toUtc().toIso8601String(),
    '${t.occurredTzOffsetMin}',
    neutralizeFormula(t.accountId),
    t.direction.code,
    t.status.code,
    // ignore: no_unmasked_amount - the exported file is user-initiated and exact; a screen that previews these rows must mask them (D-67)
    t.amount.toCanonicalString(),
    t.amount.currency.code,
    // ignore: no_unmasked_amount - same: exact value in the exported file
    orig?.toCanonicalString() ?? '',
    orig?.currency.code ?? '',
    neutralizeFormula(t.merchantRaw ?? ''),
    neutralizeFormula(t.categoryId ?? ''),
    t.source.code,
    neutralizeFormula(t.note ?? ''),
    pairId == null ? '' : exportPairLabel(pairId),
    pairId == null
        ? ''
        : (pairKind != null && _isExchange(pairKind)
              ? exportKindExchange
              : exportKindTransfer),
    exportCategorySource(t.categorySource, aiState),
    t.amountEstimated ? '1' : '0',
    t.fxRateE9 == null ? '' : rateE9Text(t.fxRateE9!),
    t.fxRateSource?.code ?? '',
  ];
}

bool _isExchange(String k) => k == 'fx_conversion' || k == 'cross_currency';

/// RFC 4180 CSV, UTF-8 with BOM, CRLF line ends (opens Arabic correctly in
/// Excel on Windows).
Uint8List encodeCsv(List<List<String>> rows) {
  final b = StringBuffer();
  for (final r in rows) {
    b.write(r.map(_csvCell).join(','));
    b.write('\r\n');
  }
  final body = utf8.encode(b.toString());
  return Uint8List.fromList([0xEF, 0xBB, 0xBF, ...body]);
}

String _csvCell(String s) {
  if (s.contains(RegExp(r'[",\r\n]'))) {
    return '"${s.replaceAll('"', '""')}"';
  }
  return s;
}

// ---- XLSX (minimal, uncompressed zip; no dependency) ----

/// One worksheet of an .xlsx workbook. [numericColumns]: see [encodeXlsx].
final class XlsxSheet {
  const XlsxSheet(this.name, this.rows, {this.numericColumns = const {}});

  /// The tab name (a fixed ASCII name, never user text).
  final String name;
  final List<List<String>> rows;
  final Set<int> numericColumns;
}

/// Builds a one-sheet .xlsx. Columns listed in [numericColumns] are written
/// as numbers when the value is a plain decimal of at most 15 digits;
/// otherwise as text so no precision is lost.
Uint8List encodeXlsx(
  List<List<String>> rows, {
  Set<int> numericColumns = const {6, 8},
}) => encodeXlsxSheets([
  XlsxSheet('Transactions', rows, numericColumns: numericColumns),
]);

/// T-399: an .xlsx with one worksheet per entry of [sheets], in order (the
/// first is the active one). One sheet gives the same bytes as before.
Uint8List encodeXlsxSheets(List<XlsxSheet> sheets) {
  final files = <String, String>{};
  for (var i = 0; i < sheets.length; i++) {
    files['xl/worksheets/sheet${i + 1}.xml'] = _sheetXml(sheets[i]);
  }
  final n = [for (var i = 1; i <= sheets.length; i++) i];
  return _zip({
    '[Content_Types].xml':
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'
        '${n.map((i) => '<Override PartName="/xl/worksheets/sheet$i.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>').join()}'
        '</Types>',
    '_rels/.rels':
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>'
        '</Relationships>',
    'xl/workbook.xml':
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
        'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
        '<sheets>${n.map((i) => '<sheet name="${_xml(sheets[i - 1].name)}" sheetId="$i" r:id="rId$i"/>').join()}</sheets></workbook>',
    'xl/_rels/workbook.xml.rels':
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '${n.map((i) => '<Relationship Id="rId$i" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet$i.xml"/>').join()}'
        '</Relationships>',
    ...files,
  });
}

String _sheetXml(XlsxSheet s) {
  final rows = s.rows;
  final numericColumns = s.numericColumns;
  final sheet = StringBuffer(
    '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
    '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetData>',
  );
  final numRe = RegExp(r'^-?[0-9]+(\.[0-9]+)?$');
  for (var r = 0; r < rows.length; r++) {
    sheet.write('<row r="${r + 1}">');
    for (var c = 0; c < rows[r].length; c++) {
      final v = rows[r][c];
      final ref = '${_col(c)}${r + 1}';
      final digits = v.replaceAll(RegExp(r'[-.]'), '').length;
      if (r > 0 &&
          numericColumns.contains(c) &&
          numRe.hasMatch(v) &&
          digits <= 15) {
        sheet.write('<c r="$ref"><v>$v</v></c>');
      } else {
        sheet.write(
          '<c r="$ref" t="inlineStr"><is><t xml:space="preserve">${_xml(v)}</t></is></c>',
        );
      }
    }
    sheet.write('</row>');
  }
  sheet.write('</sheetData></worksheet>');
  return sheet.toString();
}

String _col(int i) {
  var s = '';
  var n = i;
  do {
    s = String.fromCharCode(65 + n % 26) + s;
    n = n ~/ 26 - 1;
  } while (n >= 0);
  return s;
}

String _xml(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    final ok =
        r == 0x9 ||
        r == 0xA ||
        r == 0xD ||
        (r >= 0x20 && r <= 0xD7FF) ||
        (r >= 0xE000 && r <= 0xFFFD) ||
        (r >= 0x10000 && r <= 0x10FFFF);
    if (!ok) continue;
    switch (r) {
      case 0x26:
        b.write('&amp;');
      case 0x3C:
        b.write('&lt;');
      case 0x3E:
        b.write('&gt;');
      case 0x22:
        b.write('&quot;');
      default:
        b.writeCharCode(r);
    }
  }
  return b.toString();
}

final List<int> _crcTable = List.generate(256, (n) {
  var c = n;
  for (var k = 0; k < 8; k++) {
    c = (c & 1) != 0 ? (0xEDB88320 ^ (c >> 1)) : (c >> 1);
  }
  return c;
});

int _crc32(List<int> data) {
  var c = 0xFFFFFFFF;
  for (final b in data) {
    c = _crcTable[(c ^ b) & 0xFF] ^ (c >> 8);
  }
  return c ^ 0xFFFFFFFF;
}

/// Stored (method 0) zip writer.
Uint8List _zip(Map<String, String> files) {
  final out = BytesBuilder();
  final central = BytesBuilder();
  void u16(BytesBuilder b, int v) => b.add([v & 0xFF, (v >> 8) & 0xFF]);
  void u32(BytesBuilder b, int v) =>
      b.add([v & 0xFF, (v >> 8) & 0xFF, (v >> 16) & 0xFF, (v >> 24) & 0xFF]);
  var count = 0;
  for (final e in files.entries) {
    final name = utf8.encode(e.key);
    final data = utf8.encode(e.value);
    final crc = _crc32(data);
    final offset = out.length;
    u32(out, 0x04034b50);
    u16(out, 20);
    u16(out, 0x0800); // UTF-8 names
    u16(out, 0);
    u16(out, 0);
    u16(out, 0x21); // fixed date 1980-01-01
    u32(out, crc);
    u32(out, data.length);
    u32(out, data.length);
    u16(out, name.length);
    u16(out, 0);
    out
      ..add(name)
      ..add(data);
    u32(central, 0x02014b50);
    u16(central, 20);
    u16(central, 20);
    u16(central, 0x0800);
    u16(central, 0);
    u16(central, 0);
    u16(central, 0x21);
    u32(central, crc);
    u32(central, data.length);
    u32(central, data.length);
    u16(central, name.length);
    u16(central, 0);
    u16(central, 0);
    u16(central, 0);
    u16(central, 0);
    u32(central, 0);
    u32(central, offset);
    central.add(name);
    count++;
  }
  final cdOffset = out.length;
  final cd = central.toBytes();
  out.add(cd);
  u32(out, 0x06054b50);
  u16(out, 0);
  u16(out, 0);
  u16(out, count);
  u16(out, count);
  u32(out, cd.length);
  u32(out, cdOffset);
  u16(out, 0);
  return out.toBytes();
}

// ---- Goals (T-399, FR-GOAL-09) ----

/// One goal as the export reads it (plain values; the data layer maps the
/// row). Amounts are in the goal's unit: minor units of [currency] for a
/// money goal, milligrams for a gold goal.
final class GoalExportRow {
  const GoalExportRow({
    required this.id,
    required this.name,
    required this.icon,
    required this.gold,
    required this.currency,
    required this.karat,
    required this.targetMinor,
    required this.plannedMinor,
    required this.savedMinor,
    required this.targetDate,
    required this.reserve,
    required this.linkedAccountId,
    required this.status,
    required this.sortOrder,
    required this.reachedAtMs,
    required this.createdAtMs,
  });

  final String id;
  final String name;
  final String icon;

  /// True for a gold goal (milligrams of [karat]); false for money.
  final bool gold;

  /// ISO code of a money goal; null for gold.
  final String? currency;
  final int? karat;
  final int? targetMinor;
  final int plannedMinor;

  /// Saved so far, or null when it does not count (a hidden linked account).
  final int? savedMinor;

  /// Civil `YYYY-MM-DD`, or null.
  final String? targetDate;
  final bool reserve;
  final String? linkedAccountId;
  final String status;
  final int sortOrder;
  final int? reachedAtMs;
  final int createdAtMs;
}

/// One goal entry that counts (the T-404 live view: a `txn` entry carries
/// its live transaction's amount and date).
final class GoalEntryExportRow {
  const GoalEntryExportRow({
    required this.id,
    required this.goalId,
    required this.date,
    required this.kind,
    required this.minor,
    required this.txnId,
    required this.note,
  });

  final String id;
  final String goalId;

  /// Civil `YYYY-MM-DD`.
  final String date;

  /// The stored code: `manual`, `txn` or `withdraw` (the sign).
  final String kind;

  /// Positive, in the goal's unit.
  final int minor;
  final String? txnId;
  final String? note;
}

/// The goals and their counted entries, read in one go.
final class GoalsExport {
  const GoalsExport(this.goals, this.entries);
  final List<GoalExportRow> goals;
  final List<GoalEntryExportRow> entries;
}

/// Reads every goal (all statuses) and its counted entries.
typedef GoalsExportSource = Future<GoalsExport> Function();

const List<String> goalsExportHeader = [
  'id',
  'name',
  'icon',
  'unit',
  'currency',
  'karat',
  'target',
  'planned_per_month',
  'saved',
  'target_date',
  'reserve',
  'linked_account_id',
  'status',
  'sort_order',
  'reached_at_utc',
  'created_at_utc',
];

const List<String> goalEntriesExportHeader = [
  'id',
  'goal_id',
  'date',
  'kind',
  'amount',
  'unit',
  'currency',
  'transaction_id',
  'note',
];

/// Grams with three decimals from integer milligrams (`12345` → `12.345`).
/// Integer arithmetic only.
String goldGramsText(int milligrams) {
  final neg = milligrams < 0;
  final abs = neg ? -milligrams : milligrams;
  final text = '${abs ~/ 1000}.${(abs % 1000).toString().padLeft(3, '0')}';
  return neg ? '-$text' : text;
}

/// An amount in [g]'s own unit: an exact decimal in the goal's currency for
/// money (throws [CorruptMoney] for an unknown code: the export fails
/// rather than write a wrong figure), grams for gold.
String _goalAmount(GoalExportRow g, int minor) => g.gold
    ? goldGramsText(minor)
    // ignore: no_unmasked_amount - the exported file is user-initiated and exact (as exportRow)
    : Money.fromStorage(minor, g.currency ?? '').toCanonicalString();

String _utc(int ms) =>
    DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true).toIso8601String();

/// One goals-sheet row, in [goalsExportHeader] order.
List<String> goalExportRow(GoalExportRow g) => [
  neutralizeFormula(g.id),
  neutralizeFormula(g.name),
  neutralizeFormula(g.icon),
  g.gold ? 'gold' : 'money',
  g.gold ? '' : (g.currency ?? ''),
  g.karat == null ? '' : '${g.karat}',
  g.targetMinor == null ? '' : _goalAmount(g, g.targetMinor!),
  _goalAmount(g, g.plannedMinor),
  g.savedMinor == null ? '' : _goalAmount(g, g.savedMinor!),
  g.targetDate ?? '',
  g.reserve ? '1' : '0',
  neutralizeFormula(g.linkedAccountId ?? ''),
  g.status,
  '${g.sortOrder}',
  g.reachedAtMs == null ? '' : _utc(g.reachedAtMs!),
  _utc(g.createdAtMs),
];

/// One goal-entries-sheet row of [e] (of goal [g]), in
/// [goalEntriesExportHeader] order.
List<String> goalEntryExportRow(GoalEntryExportRow e, GoalExportRow g) => [
  neutralizeFormula(e.id),
  neutralizeFormula(e.goalId),
  e.date,
  e.kind,
  _goalAmount(g, e.minor),
  g.gold ? 'gold' : 'money',
  g.gold ? '' : (g.currency ?? ''),
  neutralizeFormula(e.txnId ?? ''),
  neutralizeFormula(e.note ?? ''),
];

/// The goals and goal-entries tables (header first). Entries of a goal that
/// is not in [x] are left out.
(List<List<String>>, List<List<String>>) goalsExportTables(GoalsExport x) {
  final byId = {for (final g in x.goals) g.id: g};
  return (
    [goalsExportHeader, for (final g in x.goals) goalExportRow(g)],
    [
      goalEntriesExportHeader,
      for (final e in x.entries)
        if (byId[e.goalId] case final g?) goalEntryExportRow(e, g),
    ],
  );
}

/// Numeric columns of the goal sheets (target, planned, saved; amount).
const Set<int> _goalsNumeric = {6, 7, 8};
const Set<int> _entriesNumeric = {4};

// ---- Service ----

/// Where bytes go: bound by the UI to the location the user picked.
abstract interface class ExportDestination {
  Future<void> write(String suggestedName, Uint8List bytes);
}

/// T-399: a destination that knows whether the user saved the last file (a
/// system save dialog can be backed out of). After a backed-out file the
/// service offers no further file.
abstract interface class ConfirmingExportDestination
    implements ExportDestination {
  bool get lastSaved;
}

sealed class ExportOutcome {
  const ExportOutcome();
}

/// Free tier: preview only (header + up to [exportPreviewRows] rows).
final class ExportPreview extends ExportOutcome {
  const ExportPreview(this.header, this.rows, this.totalRows);
  final List<String> header;
  final List<List<String>> rows;
  final int totalRows;
}

final class ExportWritten extends ExportOutcome {
  const ExportWritten(
    this.fileName,
    this.rowCount, {
    this.extraFiles = const [],
  });

  /// The transactions file (the workbook for xlsx).
  final String fileName;
  final int rowCount;

  /// T-399: further CSV files offered after [fileName] (goals, goal entries).
  final List<String> extraFiles;
}

/// The user has not acknowledged the unencrypted-file warning (FR-EXP-05).
final class ExportNeedsWarningAck extends ExportOutcome {
  const ExportNeedsWarningAck();
}

final class ExportTooLarge extends ExportOutcome {
  const ExportTooLarge();
}

class ExportService {
  /// [aiStates] reads the AI suggestion states for `category_source`; when
  /// null every `ai` row exports as [exportAiUnconfirmed]. [pairKinds]
  /// resolves pair ids to `transfer_pairs.kind`; without it every pair
  /// exports as `transfer`.
  ///
  /// [goals] (T-399) reads the goals for the Goals and Goal entries sheets;
  /// when null, or when there is no goal, the export holds transactions only.
  ExportService(
    this._repo, {
    AiSuggestionStates? aiStates,
    this.pairKinds,
    this.goals,
  }) : _aiStates = aiStates; // ignore: prefer_initializing_formals - a private named parameter can't be an initializing formal
  final TransactionRepository _repo;
  final AiSuggestionStates? _aiStates;
  final GoalsExportSource? goals;

  final Future<Map<String, String>> Function(Set<String> pairIds)? pairKinds;

  /// The rows as strings, with the AI suggestion states and pair kinds read
  /// in one go each.
  Future<List<List<String>>> _rows(List<TransactionRecord> rows) async {
    final merchants = {
      for (final r in rows)
        if (r.categorySource == CategorySource.ai && r.merchantNorm != null)
          r.merchantNorm!,
    };
    final states = merchants.isEmpty || _aiStates == null
        ? const <String, AiSuggestionState>{}
        : await _aiStates.statesOf(merchants);
    final ids = {for (final r in rows) ?r.transferPairId};
    final kinds = ids.isEmpty || pairKinds == null
        ? const <String, String>{}
        : await pairKinds!(ids);
    return [
      for (final r in rows)
        exportRow(
          r,
          aiState: r.categorySource == CategorySource.ai
              ? states[r.merchantNorm]
              : null,
          pairKind: kinds[r.transferPairId],
        ),
    ];
  }

  Future<List<TransactionRecord>> _load(
    TransactionFilter filter,
    int max,
  ) async {
    final all = <TransactionRecord>[];
    final seen = <String>{};
    PageCursor? after;
    while (all.length < max) {
      // FU-131: keyset paging. A row added or deleted while paging does not
      // shift later pages, so no row is skipped; [seen] still guards
      // against an edited row (new date) showing up twice.
      final page = await _repo.query(
        filter: filter,
        page: PageRequest(limit: 500, after: after),
      );
      all.addAll(page.where((r) => seen.add(r.id)));
      if (page.length < 500) break;
      after = PageCursor.of(page.last);
    }
    return all;
  }

  /// Free: preview only. Gold: writes the file to [destination] after
  /// [warningAcknowledged]. [filter] carries date, category and card
  /// (account) filters; soft-deleted rows are never included.
  Future<ExportOutcome> export({
    required EntitlementState entitlement,
    required TransactionFilter filter,
    required ExportFormat format,
    required ExportDestination destination,
    required bool warningAcknowledged,
    DateTime? now,
  }) async {
    if (GoldGate.exportPreviewOnly(entitlement)) {
      final rows = await _load(filter, exportPreviewRows);
      final total = await _repo.count(filter: filter);
      return ExportPreview(
        exportHeader,
        await _rows(rows.take(exportPreviewRows).toList()),
        total,
      );
    }
    if (!warningAcknowledged) return const ExportNeedsWarningAck();
    final rows = await _load(filter, exportMaxRows + 1);
    if (rows.length > exportMaxRows) return const ExportTooLarge();
    final table = [exportHeader, ...await _rows(rows)];
    // Goals are not transactions: the filter does not apply to them.
    final g = goals == null ? null : await goals!();
    if (g != null && g.entries.length > exportMaxRows) {
      return const ExportTooLarge();
    }
    final goalTables = g == null || g.goals.isEmpty
        ? null
        : goalsExportTables(g);
    final d = (now ?? DateTime.now()).toUtc();
    final stamp =
        '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';
    if (format == ExportFormat.xlsx) {
      final name = 'zaghlol-export-$stamp.xlsx';
      await destination.write(
        name,
        encodeXlsxSheets([
          XlsxSheet('Transactions', table, numericColumns: const {6, 8}),
          if (goalTables != null) ...[
            XlsxSheet('Goals', goalTables.$1, numericColumns: _goalsNumeric),
            XlsxSheet(
              'Goal entries',
              goalTables.$2,
              numericColumns: _entriesNumeric,
            ),
          ],
        ]),
      );
      return ExportWritten(name, rows.length);
    }
    final name = 'zaghlol-export-$stamp.csv';
    await destination.write(name, encodeCsv(table));
    final extra = <String>[];
    if (goalTables != null) {
      for (final (file, t) in [
        ('zaghlol-goals-$stamp.csv', goalTables.$1),
        ('zaghlol-goal-entries-$stamp.csv', goalTables.$2),
      ]) {
        // A backed-out save dialog: offer nothing more.
        if (destination is ConfirmingExportDestination &&
            !destination.lastSaved) {
          break;
        }
        await destination.write(file, encodeCsv(t));
        extra.add(file);
      }
    }
    return ExportWritten(name, rows.length, extraFiles: extra);
  }
}
