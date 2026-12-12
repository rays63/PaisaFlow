import 'dart:convert';
import 'dart:ui' show Rect;

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:intl/intl.dart';
import 'package:spreadsheet_decoder/spreadsheet_decoder.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' as sfpdf;

import '../core/amount_input.dart' show maxAmount;
import 'app_store.dart';
import 'category_rules.dart';
import 'column_map.dart';
import 'csv.dart';
import 'description_cleaner.dart';
import 'legacy_xls_reader.dart';
import 'models.dart';
import 'paisa_report_reader.dart';
import 'split.dart' show roundMoney;

typedef _TableHeader = ({
  int row,
  int date,
  int? description,
  int debit,
  int credit,
  int? balance,
  int? reference,
  int? status,

  /// A ledger kept by hand often labels its own rows; those labels beat
  /// anything guessed from the description.
  int? category,
});

/// The statement PDF is password protected.
class PdfPasswordException implements Exception {
  const PdfPasswordException({required this.wrongPassword});

  /// A password was given but didn't open the file.
  final bool wrongPassword;
}

/// A Paisa Flow day-, category- or mode-wise report: it holds totals only,
/// no entries to import.
class SummaryReportException implements Exception {
  const SummaryReportException();
}

class ImportParser {
  /// Throws [PdfPasswordException] when the PDF is locked and [password]
  /// is missing or wrong.
  static ImportPreview parsePdfBytes({
    required AppStore store,
    required String bookId,
    required List<int> bytes,
    String? password,
  }) => store.previewStatement(
    bookId,
    readPdf(fileName: '', bookId: bookId, bytes: bytes, password: password),
  );

  static ImportPreview parseXlsBytes({
    required AppStore store,
    required String bookId,
    required List<int> bytes,
  }) => store.previewStatement(
    bookId,
    readXls(fileName: '', bookId: bookId, bytes: bytes),
  );

  /// Reads a PDF statement without comparing it to a book. Throws
  /// [PdfPasswordException] when it is locked and [password] is missing or
  /// wrong.
  static ParsedStatement readPdf({
    required String fileName,
    required String bookId,
    required List<int> bytes,
    String? password,
  }) {
    sfpdf.PdfDocument? document;
    final String text;
    final String? keywords;
    var words = <({String text, Rect box, int page})>[];
    try {
      document = sfpdf.PdfDocument(inputBytes: bytes, password: password);
      text = sfpdf.PdfTextExtractor(document).extractText();
      keywords = document.documentInformation.keywords;
      if (!keywords.startsWith(PaisaReportReader.pdfMarker) &&
          PaisaReportReader.isPaisaPdf(text)) {
        words = [
          for (final line in sfpdf.PdfTextExtractor(
            document,
          ).extractTextLines())
            for (final word in line.wordCollection)
              (text: word.text, box: word.bounds, page: line.pageIndex),
        ];
      }
    } on ArgumentError catch (error) {
      if (error.name != 'password') rethrow;
      throw PdfPasswordException(wrongPassword: password != null);
    } finally {
      document?.dispose();
    }
    final own =
        PaisaReportReader.fromPdfKeywords(keywords, bookId) ??
        (PaisaReportReader.isPaisaPdf(text)
            ? PaisaReportReader.fromPdfWords(words, bookId)
            : null);
    if (own != null) {
      if (own.isEmpty && PaisaReportReader.isSummaryReport(text)) {
        throw const SummaryReportException();
      }
      return ParsedStatement(
        fileName: fileName,
        format: 'PDF',
        rows: own,
        ignored: const [],
        source: PaisaReportReader.source,
      );
    }
    // Nabil names itself in a footer; the others sharing that template
    // only differ by their logo.
    final detected = detectSource(text);
    final source = detected == sanima
        ? bankByLogo(bytes) ?? detected
        : detected;
    final (records, ignored) = source == nmb
        ? _nmbRecords(text, bookId)
        : _statementRecords(text, bookId, 'PDF');
    if (records.isEmpty) {
      final (rows, lines) = _parseText(
        bookId: bookId,
        source: 'PDF',
        text: text,
      );
      return ParsedStatement(
        fileName: fileName,
        format: 'PDF',
        rows: _withSource(rows, null),
        ignored: lines,
      );
    }
    final rows = _withSource(records, source);
    final (opening, closing) = statementBalances(rows, text: text);
    return ParsedStatement(
      fileName: fileName,
      format: 'PDF',
      rows: rows,
      ignored: ignored,
      source: source,
      account: accountNumber(text),
      openingBalance: opening,
      closingBalance: closing,
    );
  }

  /// Reads an XLS/XLSX/CSV statement without comparing it to a book.
  /// The file as a plain grid of cells, however it was encoded. Null when
  /// it isn't a table at all. This is what the "map the columns yourself"
  /// screen shows.
  static List<List<String>>? readTable(List<int> bytes) {
    try {
      final rows = _grid(bytes);
      return rows.isEmpty ? null : rows;
    } catch (_) {
      try {
        final rows = _delimitedRows(utf8.decode(bytes, allowMalformed: true));
        return rows.isEmpty ? null : rows;
      } catch (_) {
        return null;
      }
    }
  }

  static List<List<String>> _grid(List<int> bytes) {
    if (LegacyXlsReader.isLegacyXls(bytes)) {
      return LegacyXlsReader.read(bytes).expand((sheet) => sheet).toList();
    }
    final workbook = SpreadsheetDecoder.decodeBytes(bytes);
    return [
      for (final table in workbook.tables.values)
        for (final row in table.rows)
          row.map((cell) => cell?.toString().trim() ?? '').toList(),
    ];
  }

  static ParsedStatement readXls({
    required String fileName,
    required String bookId,
    required List<int> bytes,
  }) {
    final label = fileName.toLowerCase().endsWith('.csv') ? 'CSV' : 'XLS';
    List<List<String>> rows;
    try {
      rows = _grid(bytes);
    } catch (_) {
      final text = utf8.decode(bytes, allowMalformed: true);
      rows = _delimitedRows(text);
      // A table with no recognisable header is read line by line — unless
      // it is one of this app's own exports, handled just below.
      if (_findHeader(rows) == null &&
          PaisaReportReader.fromTable(rows, bookId) == null &&
          !PaisaReportReader.isSummaryTable(rows)) {
        final (parsed, lines) = _parseText(
          bookId: bookId,
          source: label,
          text: text,
        );
        return ParsedStatement(
          fileName: fileName,
          format: label,
          rows: _withSource(parsed, null),
          ignored: lines,
        );
      }
    }
    final own = PaisaReportReader.fromTable(rows, bookId);
    if (own != null) {
      return ParsedStatement(
        fileName: fileName,
        format: label,
        rows: own,
        ignored: const [],
        source: PaisaReportReader.source,
      );
    }
    if (PaisaReportReader.isSummaryTable(rows)) {
      throw const SummaryReportException();
    }
    final head = rows.take(12).map((row) => row.join('\n')).join('\n');
    final source = detectSource(head);
    final (records, ignored) = source == khalti
        ? _khaltiRecords(rows, bookId)
        : _tableRecords(rows, bookId, label);
    // A file with a category column has already said what each row is.
    final ownCategories = _findHeader(rows)?.category != null;
    final parsed = _withSource(records, source, ownCategories: ownCategories);
    final (opening, closing) = statementBalances(parsed);
    return ParsedStatement(
      fileName: fileName,
      format: label,
      rows: parsed,
      ignored: ignored,
      source: source,
      account: accountNumber(head),
      openingBalance: opening,
      closingBalance: closing,
      // Read before the rules run, so these are only the categories the
      // file named for itself.
      fileCategories: {
        for (final row in records)
          if (row.category != 'Imported') row.category,
      },
    );
  }

  /// The account number printed on the statement, when it can be read
  /// reliably (8+ digits on or right after its label); null otherwise, e.g.
  /// when the PDF's text order puts a date there.
  static String? accountNumber(String text) {
    final match = RegExp(
      r'account (?:number|no\.?)\s*:?\s*([0-9][0-9 -]*[0-9])',
      caseSensitive: false,
    ).firstMatch(text);
    if (match == null) return null;
    final value = match.group(1)!;
    if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) return null;
    final digits = value.replaceAll(RegExp(r'\D'), '');
    return digits.length >= 8 ? digits : null;
  }

  /// Payment modes for the statement layouts the parser knows.
  static const esewa = 'eSewa';
  static const nicAsia = 'NIC Asia';
  static const nabil = 'Nabil Bank';
  static const standardChartered = 'Standard Chartered';
  static const globalIme = 'Global IME Bank';
  static const nmb = 'NMB Bank';
  static const khalti = 'Khalti';
  static const sanima = 'Sanima Bank';
  static const siddhartha = 'Siddhartha Bank';

  /// Nepal Investment Mega Bank, by the name on its logo.
  static const nimb = 'NIMB';

  /// Banks printing the very same statement template as Sanima's, told
  /// apart by the logo on the page: the text names no bank at all, so
  /// [detectSource] cannot. Keyed by the hash of the logo image.
  static const _logos = {0x7fffd1c7: nimb, 0x5a34b277: nimb};

  /// The bank whose logo is in [bytes], or null when none is recognised.
  static String? bankByLogo(List<int> bytes) {
    for (final hash in imageHashes(bytes)) {
      final bank = _logos[hash];
      if (bank != null) return bank;
    }
    return null;
  }

  /// The hash of every image embedded in a PDF. Reading the file as
  /// Latin-1 keeps every byte: only the ASCII markers around a stream
  /// are being looked for.
  @visibleForTesting
  static Set<int> imageHashes(List<int> bytes) {
    final data = latin1.decode(bytes, allowInvalid: true);
    final hashes = <int>{};
    for (final match in RegExp(
      r'/Subtype\s*/Image[\s\S]{0,400}?stream\r?\n',
    ).allMatches(data)) {
      final end = data.indexOf('endstream', match.end);
      if (end > match.end) hashes.add(_hash(data, match.end, end));
    }
    return hashes;
  }

  /// FNV-1a, kept to 32 bits so it is the same number everywhere.
  static int _hash(String data, int from, int to) {
    var hash = 0x811c9dc5;
    for (var i = from; i < to; i++) {
      hash = ((hash ^ data.codeUnitAt(i)) * 0x01000193) & 0xffffffff;
    }
    return hash;
  }

  /// Which bank or wallet a statement came from, recognised by its layout
  /// (the bank's name is rarely in the text, and transaction remarks often
  /// mention other banks). Null for formats the parser doesn't know.
  static String? detectSource(String text) {
    final lower = text.toLowerCase();
    bool has(String label) => lower.contains(label);
    if (has('statement report') && has('channel') && has('dr/cr')) {
      return esewa;
    }
    if (has('electronic account statement')) {
      if (has("account holder's") && has('withdraw') && has('s.n')) {
        // Nabil and Sanima use the same template; only Nabil adds a footer
        // pointing at its branches.
        return has('nabil') ? nabil : sanima;
      }
      if (has('account name:') && has('debit') && has('credit')) {
        return nicAsia;
      }
      if (has('txn date') && has('remarks') && has('accrued interest')) {
        return globalIme;
      }
    }
    if (has("nmb bank") || (has('a/c type') && has('credit int. rate'))) {
      return nmb;
    }
    if (has('transaction id') && has('amount(-) rs') && has('amount(+) rs')) {
      return khalti;
    }
    // Siddhartha's PDF is laid out sideways, so every letter comes out
    // spaced; match on the squeezed text.
    final squeezed = lower.replaceAll(' ', '');
    if (squeezed.contains('accountstatement') &&
        squeezed.contains('transactiondate') &&
        squeezed.contains('withdraw') &&
        squeezed.contains('accruedinterest') &&
        squeezed.contains('s.n')) {
      return siddhartha;
    }
    if (has('account type') && has('ledger balance') && has('withdrawal')) {
      return standardChartered;
    }
    return null;
  }

  /// The balance before the statement's first transaction and after its
  /// last. An explicit "Opening Balance" line in [text] wins; otherwise both
  /// come from the balance chain, which also handles newest-first statements:
  /// the first row is the one whose previous balance (balance minus its
  /// signed amount) isn't another row's balance. Null without a balance
  /// column.
  static (double?, double?) statementBalances(
    List<LedgerTransaction> rows, {
    String text = '',
  }) {
    final chained = rows.where((row) => row.statementBalance != null).toList();
    if (chained.isEmpty) return (null, null);
    String key(double value) => value.toStringAsFixed(2);
    double previous(LedgerTransaction row) =>
        row.statementBalance! - row.signedAmount;
    final balances = {for (final row in chained) key(row.statementBalance!)};
    final previousBalances = {for (final row in chained) key(previous(row))};
    final starts = chained.where(
      (row) => !balances.contains(key(previous(row))),
    );
    final ends = chained.where(
      (row) => !previousBalances.contains(key(row.statementBalance!)),
    );
    // A repeated balance makes the chain ambiguous; fall back to the
    // statement's own order, newest-first when its dates run backwards.
    final newestFirst = chained.first.occurredAt.isAfter(
      chained.last.occurredAt,
    );
    final first = starts.length == 1
        ? starts.single
        : (newestFirst ? chained.last : chained.first);
    final last = ends.length == 1
        ? ends.single
        : (newestFirst ? chained.first : chained.last);
    final explicit = RegExp(
      r'opening balance\s*:?\s*(?:npr\.?\s*)?(-?[\d,]+\.\d{2})',
      caseSensitive: false,
    ).firstMatch(text);
    final opening = explicit != null
        ? double.parse(explicit.group(1)!.replaceAll(',', ''))
        : previous(first);
    return (roundMoney(opening), roundMoney(last.statementBalance!));
  }

  /// Tags rows with the statement's bank or wallet as payment mode, a
  /// keyword-based category ("Imported" when no rule matches) and a readable
  /// title. The bank's own description moves to the notes when the title
  /// changes, so nothing is lost.
  /// [ownCategories] when the file has a category column of its own: the
  /// rows are then left as that column says, blanks included, instead of
  /// being guessed at from the description.
  static List<LedgerTransaction> _withSource(
    List<LedgerTransaction> rows,
    String? source, {
    bool ownCategories = false,
  }) => [for (final row in rows) _tidyRow(row, source, ownCategories)];

  static LedgerTransaction _tidyRow(
    LedgerTransaction row,
    String? source,
    bool ownCategories,
  ) {
    final raw = row.title.replaceAll(RegExp(r'\s+'), ' ').trim();
    final title = cleanDescription(raw, type: row.type);
    return row.copyWith(
      title: title,
      notes: title == raw ? row.notes : raw,
      // How the money moved; the account already says which bank it is,
      // so the bank's name is only the fallback.
      paymentMode: channelOf(raw) ?? source ?? row.paymentMode,
      // The cleaned title too: some banks run a remark into a reference
      // ("Utilities2WDGLS66QR9"), hiding the keyword in the raw text.
      // A category the file itself carried (a ledger kept by hand has a
      // column for it) is the user's own word and stands. Otherwise:
      // what the money was for, then who it was paid to, then how it
      // moved. The raw text and the cleaned title are read together so
      // the rule order decides rather than which was looked at first: a
      // dividend credit reads "IPS/NMB/12.5%CBBLDIV…", and what it was
      // for beats the channel it came through.
      category: ownCategories || row.category != 'Imported'
          ? row.category
          : suggestCategory('$raw $title', row.type) ??
                merchantCategory(title) ??
                suggestCategory('$raw $title', row.type, rules: channelRules) ??
                row.category,
    );
  }

  /// Parses bank statement text where every table cell is extracted on its
  /// own line (NIC Asia, Nabil, Standard Chartered, ...). Each record is a
  /// date line, one or more description lines, then debit, credit and
  /// balance lines ("-" for an empty column).
  static (List<LedgerTransaction>, List<String>) _statementRecords(
    String text,
    String bookId,
    String source,
  ) {
    final parsed = <LedgerTransaction>[];
    final ignored = <String>[];
    var inTable = false;
    var creditFirst = false;
    final headerColumns = <String>[];
    var inHeader = false;
    DateTime? date;
    final description = StringBuffer();
    final run = <String>[];
    final values = <double>[];
    var sequence = 0;

    for (final raw in text.split(RegExp(r'\r?\n'))) {
      final token = raw.trim();
      if (token.isEmpty) continue;
      final lower = token.toLowerCase();

      // The column header ("Description ... Balance") marks the table body.
      // It repeats on every page, sometimes after the account summary, so a
      // record still open at that point is page furniture, not a transaction.
      if (lower == 'description') {
        date = null;
        inHeader = true;
        headerColumns.clear();
        continue;
      }
      if (inHeader) {
        if (lower == 'balance') {
          inHeader = false;
          inTable = true;
          final first = headerColumns.firstOrNull ?? '';
          creditFirst = first.contains('credit') || first.contains('deposit');
        } else {
          headerColumns.add(lower);
        }
        continue;
      }
      if (!inTable) continue;

      if (date == null) {
        date = _statementDate(token);
        description.clear();
        run.clear();
        values.clear();
        continue;
      }

      // Global IME and others print a value date right after the date.
      if (description.isEmpty && run.isEmpty && _statementDate(token) != null) {
        continue;
      }
      final amount = token == '-' ? 0.0 : _statementAmount(token);
      if (amount == null) {
        run.forEach(description.write);
        run.clear();
        values.clear();
        description.write(raw);
        continue;
      }
      run.add(raw);
      values.add(amount);
      if (values.length < 3) continue;

      final title = description
          .toString()
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      final debit = creditFirst ? values[1] : values[0];
      final credit = creditFirst ? values[0] : values[1];
      final balance = values[2];
      final titleLower = title.toLowerCase();
      if ((debit == 0 && credit == 0) ||
          titleLower == 'opening balance' ||
          titleLower == 'closing balance') {
        ignored.add('$title | ${run.join(' | ')}');
      } else {
        parsed.add(
          _transaction(
            bookId: bookId,
            title: title.isEmpty ? 'Imported transaction' : title,
            amount: debit > 0 ? debit : credit,
            type: debit > 0 ? TransactionType.cashOut : TransactionType.cashIn,
            date: date,
            source: source,
            sequence: ++sequence,
            balance: balance,
          ),
        );
      }
      date = null;
    }
    return (parsed, ignored);
  }

  /// NMB Bank PDFs: a date, a value date, description lines, then the
  /// amount and the balance. The empty Debit or Credit cell is left out of
  /// the text, so which one the amount was is read from the balance chain,
  /// starting at the summary's "Opening Balance". Rows are newest first.
  @visibleForTesting
  static (List<LedgerTransaction>, List<String>) nmbRecords(
    String text,
    String bookId,
  ) => _nmbRecords(text, bookId);

  static (List<LedgerTransaction>, List<String>) _nmbRecords(
    String text,
    String bookId,
  ) {
    final records =
        <({DateTime date, String title, double amount, double balance})>[];
    final ignored = <String>[];
    final date = RegExp(r'^\d{1,2}-[A-Za-z]{3}-\d{4}$');
    final number = RegExp(r'^[\d,]+\.\d{2}$');
    DateTime? day;
    var valueDate = false;
    final description = StringBuffer();
    final values = <double>[];
    var inTable = false;
    for (final raw in text.split(RegExp(r'\r?\n'))) {
      final token = raw.trim();
      if (token.isEmpty) continue;
      if (token == 'Balance') {
        inTable = true;
        continue;
      }
      if (!inTable) continue;
      if (token.startsWith('Transaction Summary')) break;
      if (date.hasMatch(token)) {
        if (day != null && !valueDate) {
          valueDate = true;
          continue;
        }
        day = _parseDate(token);
        valueDate = false;
        description.clear();
        values.clear();
        continue;
      }
      if (day == null) continue;
      valueDate = true;
      if (number.hasMatch(token)) {
        values.add(_parseAmount(token) ?? double.nan);
        if (values.length == 2) {
          records.add((
            date: day,
            title: description
                .toString()
                .replaceAll(RegExp(r'\s+'), ' ')
                .trim(),
            amount: values[0],
            balance: values[1],
          ));
          day = null;
        }
        continue;
      }
      description.write(raw);
    }
    final opening = RegExp(
      r'Opening Balance\s*:\s*([\d,]+\.\d{2})',
    ).firstMatch(text);
    var previous = opening == null ? null : _parseAmount(opening.group(1)!);
    // Oldest first, so each row's balance follows the one before it.
    final chronological = records.reversed.toList();
    final parsed = <LedgerTransaction>[];
    for (final r in chronological) {
      if (r.amount.isNaN || r.balance.isNaN) {
        ignored.add('${r.title} | ${r.amount} | ${r.balance}');
        continue;
      }
      // Without an opening balance the first row's direction is unknown;
      // the balance minus the amount then decides (a balance that equals the
      // amount means the account started empty, so money came in).
      final cashIn = previous != null
          ? r.balance > previous
          : (r.balance - r.amount).abs() < .005;
      parsed.add(
        _transaction(
          bookId: bookId,
          title: r.title.isEmpty ? 'Imported transaction' : r.title,
          amount: r.amount,
          type: cashIn ? TransactionType.cashIn : TransactionType.cashOut,
          date: r.date,
          source: 'PDF',
          sequence: parsed.length + 1,
          balance: r.balance,
        ),
      );
      previous = r.balance;
    }
    return (parsed, ignored);
  }

  /// Khalti's Excel export: one row per transaction, with separate
  /// Amount(-) and Amount(+) columns. Only completed transactions count.
  static (List<LedgerTransaction>, List<String>) _khaltiRecords(
    List<List<String>> rows,
    String bookId,
  ) {
    final parsed = <LedgerTransaction>[];
    final ignored = <String>[];
    final headerRow = rows.indexWhere(
      (row) => row.any((c) => c.trim().toLowerCase() == 'transaction id'),
    );
    if (headerRow == -1) return (parsed, ignored);
    final header = [for (final c in rows[headerRow]) c.trim().toLowerCase()];
    String cell(List<String> row, String name) {
      final i = header.indexOf(name);
      return i >= 0 && i < row.length ? row[i].trim() : '';
    }

    // "Eventique Nepal (ellaevents711@gmail.com)" → "Eventique Nepal".
    String party(String value) =>
        value.replaceAll(RegExp(r'\s*\([^)]*\)\s*$'), '').trim();

    for (final row in rows.skip(headerRow + 1)) {
      if (row.every((c) => c.trim().isEmpty)) continue;
      final out = _parseAmount(cell(row, 'amount(-) rs'));
      final into = _parseAmount(cell(row, 'amount(+) rs'));
      final date = _parseDate(
        '${cell(row, 'transaction date')} ${cell(row, 'transaction time')}'
            .trim(),
      );
      final state = cell(row, 'transaction state').toLowerCase();
      final amount = (out ?? 0) > 0 ? out! : (into ?? 0);
      if (date == null ||
          amount <= 0 ||
          (state.isNotEmpty && state != 'completed')) {
        ignored.add(row.join(' | '));
        continue;
      }
      final cashIn = !((out ?? 0) > 0);
      final kind = cell(row, 'transaction type');
      final other = party(cell(row, cashIn ? 'from' : 'to'));
      final entry = _transaction(
        bookId: bookId,
        title: [kind, other].where((p) => p.isNotEmpty).join(' · '),
        reference: cell(row, 'transaction id'),
        amount: amount,
        type: cashIn ? TransactionType.cashIn : TransactionType.cashOut,
        date: date,
        source: 'XLS',
        sequence: parsed.length + 1,
        balance: _parseAmount(cell(row, 'balance')),
      );
      parsed.add(entry.copyWith(notes: cell(row, 'description')));
    }
    return (parsed, ignored);
  }

  static DateTime? _statementDate(String token) {
    final match = RegExp(
      r'^(\d{4}-\d{2}-\d{2}|\d{2}[-/]\d{2}[-/]\d{4})'
      r'(?: \d{1,2}:\d{2}(?::\d{0,2}(?:\.\d+)?)?)?$',
    ).firstMatch(token);
    return match == null ? null : _parseDate(token);
  }

  /// A date a spreadsheet stored as a number: days since 1899-12-30, the
  /// epoch Excel counts from. Bounded to dates a statement could carry,
  /// so an ordinary number in the date column isn't read as one.
  static DateTime? _excelDate(String text) {
    final value = double.tryParse(text.trim());
    if (value == null || value < 20000 || value > 60000) return null;
    final days = value.floor();
    final time = ((value - days) * Duration.millisecondsPerDay).round();
    // Counted as calendar days, not as 24-hour blocks: adding a duration
    // across a daylight-saving change would land an hour either side of
    // midnight, and a statement row would be filed on the wrong day.
    return DateTime(1899, 12, 30 + days, 0, 0, 0, time);
  }

  static double? _statementAmount(String token) {
    final match = RegExp(
      r'^(?:NPR\.?\s*)?(-?[\d,]+\.\d{1,2})$',
    ).firstMatch(token);
    return match == null ? null : _parseAmount(match.group(1)!);
  }

  /// Parses spreadsheet rows using the header row to locate the date,
  /// description, debit, credit, balance, reference and status columns.
  static (List<LedgerTransaction>, List<String>) _tableRecords(
    List<List<String>> rows,
    String bookId,
    String source,
  ) {
    final parsed = <LedgerTransaction>[];
    final ignored = <String>[];
    final header = _findHeader(rows);
    if (header == null) {
      var sequence = 0;
      for (final cells in rows.skip(1)) {
        if (cells.every((cell) => cell.isEmpty)) continue;
        final transaction = _fromCells(cells, bookId, source, ++sequence);
        if (transaction == null) {
          ignored.add(cells.join(' | '));
        } else {
          parsed.add(transaction);
        }
      }
      return (parsed, ignored);
    }

    String cell(List<String> cells, int? index) =>
        index == null || index >= cells.length ? '' : cells[index].trim();

    var sequence = 0;
    for (final cells in rows.skip(header.row + 1)) {
      if (cells.every((value) => value.trim().isEmpty)) continue;
      final raw = cell(cells, header.date);
      final date = _parseDate(raw) ?? _excelDate(raw);
      final status = cell(cells, header.status).toLowerCase();
      final debit = _parseAmount(cell(cells, header.debit))?.abs() ?? 0;
      final credit = _parseAmount(cell(cells, header.credit))?.abs() ?? 0;
      final skipped =
          date == null ||
          (debit == 0 && credit == 0) ||
          (status.isNotEmpty &&
              !const {
                'complete',
                'completed',
                'success',
                'successful',
              }.contains(status));
      if (skipped) {
        ignored.add(cells.join(' | '));
        continue;
      }
      final title = cell(cells, header.description);
      parsed.add(
        _transaction(
          bookId: bookId,
          title: title.isEmpty ? 'Imported transaction' : title,
          amount: debit > 0 ? debit : credit,
          type: debit > 0 ? TransactionType.cashOut : TransactionType.cashIn,
          date: date,
          source: source,
          sequence: ++sequence,
          reference: cell(cells, header.reference),
          balance: _parseAmount(cell(cells, header.balance)),
          category: cell(cells, header.category),
        ),
      );
    }
    return (parsed, ignored);
  }

  /// A first guess at what the columns of [rows] hold, for the mapping
  /// screen to open on. The user confirms or corrects it.
  ///
  /// Most of the work is already done by the heading detector; this adds
  /// the case it deliberately refuses — a single signed amount column —
  /// and falls back to looking at the data when there are no headings.
  static ColumnMap suggestMap(List<List<String>> rows, {String name = ''}) {
    final found = _findHeader(rows);
    if (found != null) {
      return ColumnMap(
        id: '',
        name: name,
        signature: signatureOf(rows, found.row),
        headerRow: found.row,
        date: found.date,
        description: found.description,
        debit: found.debit,
        credit: found.credit,
        balance: found.balance,
        reference: found.reference,
      );
    }
    final headingRow = _guessHeadingRow(rows);
    var map = ColumnMap(
      id: '',
      name: name,
      signature: signatureOf(rows, headingRow),
      headerRow: headingRow,
      date: -1,
    );
    // Headings first, where there are any.
    if (headingRow >= 0) {
      final cells = rows[headingRow];
      for (var column = 0; column < cells.length; column++) {
        final word = cells[column].toLowerCase().replaceAll(
          RegExp(r'[^a-z]'),
          '',
        );
        if (word.isEmpty) continue;
        final role = word.contains('date')
            ? ColumnRole.date
            : RegExp(
                'description|particular|narration|remark|detail|purpose',
              ).hasMatch(word)
            ? ColumnRole.description
            : word.startsWith('amount') || word.startsWith('amt')
            ? ColumnRole.amount
            : word.startsWith('balance')
            ? ColumnRole.balance
            : word.startsWith('ref') || word.contains('cheque')
            ? ColumnRole.reference
            : ColumnRole.ignore;
        if (role != ColumnRole.ignore && map.columnFor(role) == null) {
          map = map.assign(role, column);
        }
      }
    }
    // Then the data, for whatever is still unclaimed.
    final data = rows.skip(map.firstDataRow).take(25).toList();
    final width = data.fold<int>(
      0,
      (w, row) => row.length > w ? row.length : w,
    );
    if (map.date < 0) {
      for (var column = 0; column < width; column++) {
        if (_looksLike(data, column, (cell) => _parseDate(cell) != null)) {
          map = map.assign(ColumnRole.date, column);
          break;
        }
      }
    }
    if (map.amount == null && map.debit == null && map.credit == null) {
      for (var column = 0; column < width; column++) {
        if (column == map.date) continue;
        if (_looksLike(data, column, (cell) => _parseAmount(cell) != null)) {
          map = map.assign(ColumnRole.amount, column);
          break;
        }
      }
    }
    if (map.description == null) {
      for (var column = 0; column < width; column++) {
        if (map.roleOf(column) != ColumnRole.ignore) continue;
        if (_looksLike(
          data,
          column,
          (cell) => cell.length > 3 && _parseAmount(cell) == null,
        )) {
          map = map.assign(ColumnRole.description, column);
          break;
        }
      }
    }
    return map;
  }

  /// Most of a column's filled cells pass [test].
  static bool _looksLike(
    List<List<String>> data,
    int column,
    bool Function(String cell) test,
  ) {
    var filled = 0, passed = 0;
    for (final row in data) {
      if (column >= row.length) continue;
      final cell = row[column].trim();
      if (cell.isEmpty) continue;
      filled++;
      if (test(cell)) passed++;
    }
    return filled >= 2 && passed >= (filled * 0.6).ceil();
  }

  /// The row the headings are on when the usual detector found nothing:
  /// the last row before the data starts that has no amounts in it, or -1
  /// when the file dives straight into data.
  static int _guessHeadingRow(List<List<String>> rows) {
    for (var index = 0; index < rows.length && index < 10; index++) {
      final cells = rows[index].where((c) => c.trim().isNotEmpty).toList();
      if (cells.length < 2) continue;
      final numbers = cells.where((c) => _parseAmount(c) != null).length;
      final dates = cells.where((c) => _parseDate(c) != null).length;
      if (numbers == 0 && dates == 0) return index;
      return -1;
    }
    return -1;
  }

  /// Reads a table the user has told us the shape of.
  static ParsedStatement readMapped({
    required String fileName,
    required String bookId,
    required List<List<String>> rows,
    required ColumnMap map,
    String? source,
  }) {
    final label = fileName.toLowerCase().endsWith('.csv') ? 'CSV' : 'XLS';
    final name = (source ?? map.name).trim();
    final from = name.isEmpty ? label : name;
    final parsed = <LedgerTransaction>[];
    final ignored = <String>[];

    String cell(List<String> cells, int? index) =>
        index == null || index < 0 || index >= cells.length
        ? ''
        : cells[index].trim();

    var sequence = 0;
    for (final cells in rows.skip(map.firstDataRow)) {
      if (cells.every((value) => value.trim().isEmpty)) continue;
      final raw = cell(cells, map.date);
      final date = _parseDate(raw) ?? _excelDate(raw);
      double out = 0, into = 0;
      if (map.amount != null) {
        final value = _parseAmount(cell(cells, map.amount));
        if (value != null && value != 0) {
          // One column, told apart by the sign — whichever way round this
          // bank writes it.
          final isOut = map.outIsNegative ? value < 0 : value > 0;
          if (isOut) {
            out = value.abs();
          } else {
            into = value.abs();
          }
        }
      } else {
        out = _parseAmount(cell(cells, map.debit))?.abs() ?? 0;
        into = _parseAmount(cell(cells, map.credit))?.abs() ?? 0;
      }
      if (date == null || (out == 0 && into == 0)) {
        ignored.add(cells.join(' | '));
        continue;
      }
      final title = cell(cells, map.description);
      parsed.add(
        _transaction(
          bookId: bookId,
          title: title.isEmpty ? 'Imported transaction' : title,
          amount: out > 0 ? out : into,
          type: out > 0 ? TransactionType.cashOut : TransactionType.cashIn,
          date: date,
          source: from,
          sequence: ++sequence,
          reference: cell(cells, map.reference),
          balance: _parseAmount(cell(cells, map.balance)),
        ),
      );
    }
    final withSource = _withSource(parsed, name.isEmpty ? null : name);
    final (opening, closing) = statementBalances(withSource);
    return ParsedStatement(
      fileName: fileName,
      format: label,
      rows: withSource,
      ignored: ignored,
      source: name.isEmpty ? null : name,
      openingBalance: opening,
      closingBalance: closing,
    );
  }

  static _TableHeader? _findHeader(List<List<String>> rows) {
    for (var index = 0; index < rows.length; index++) {
      int? date, description, debit, credit, balance, reference, status;
      int? category;
      final cells = rows[index];
      for (var column = 0; column < cells.length; column++) {
        final name = cells[column].toLowerCase().replaceAll(
          RegExp(r'[^a-z]'),
          '',
        );
        if (name.isEmpty) continue;
        if (date == null && name.contains('date')) {
          date = column;
        } else if (description == null &&
            RegExp(
              'description|particular|narration|remark|detail',
            ).hasMatch(name)) {
          description = column;
        } else if (debit == null &&
            (name == 'dr' ||
                name == 'out' ||
                name.startsWith('debit') ||
                name.startsWith('withdraw') ||
                name.startsWith('cashout') ||
                name.startsWith('moneyout') ||
                name.startsWith('spent') ||
                name.startsWith('paid') ||
                name.startsWith('expense'))) {
          debit = column;
        } else if (credit == null &&
            (name == 'cr' ||
                name == 'in' ||
                name.startsWith('credit') ||
                name.startsWith('deposit') ||
                name.startsWith('cashin') ||
                name.startsWith('moneyin') ||
                name.startsWith('received') ||
                name.startsWith('income'))) {
          credit = column;
        } else if (category == null && name.startsWith('categor')) {
          category = column;
        } else if (balance == null && name.startsWith('balance')) {
          balance = column;
        } else if (reference == null &&
            (name.startsWith('ref') || name.contains('cheque'))) {
          reference = column;
        } else if (status == null && name == 'status') {
          status = column;
        }
      }
      if (date != null && debit != null && credit != null) {
        return (
          row: index,
          date: date,
          description: description,
          debit: debit,
          credit: credit,
          balance: balance,
          reference: reference,
          status: status,
          category: category,
        );
      }
    }
    return null;
  }

  static List<List<String>> _delimitedRows(String text) => readCsv(text);

  static (List<LedgerTransaction>, List<String>) _parseText({
    required String bookId,
    required String source,
    required String text,
  }) {
    final parsed = <LedgerTransaction>[];
    final ignored = <String>[];
    var sequence = 0;
    for (final line in text.split(RegExp(r'\r?\n'))) {
      final clean = line.trim().replaceAll(RegExp(r'\s+'), ' ');
      if (clean.isEmpty || _isHeader(clean)) continue;
      sequence++;
      final transaction = _fromLine(clean, bookId, source, sequence);
      if (transaction == null) {
        ignored.add(clean);
      } else {
        parsed.add(transaction);
      }
    }
    return (parsed, ignored);
  }

  static LedgerTransaction? _fromCells(
    List<String> cells,
    String bookId,
    String source,
    int sequence,
  ) {
    final date = cells.map(_parseDate).whereType<DateTime>().firstOrNull;
    final amounts = cells.map(_parseAmount).whereType<double>().toList();
    if (date == null || amounts.isEmpty) return null;
    final joined = cells.join(' ');
    final title = cells.firstWhere(
      (cell) =>
          cell.length > 2 &&
          _parseDate(cell) == null &&
          _parseAmount(cell) == null,
      orElse: () => 'Imported transaction',
    );
    final reference = cells.firstWhere(
      (cell) => RegExp(r'[A-Za-z]{2,}\d{2,}|\d{6,}').hasMatch(cell),
      orElse: () => '',
    );
    final amount = amounts.firstWhere((value) => value != 0, orElse: () => 0);
    final lower = joined.toLowerCase();
    final type =
        amount < 0 ||
            lower.contains('debit') ||
            lower.contains('withdrawal') ||
            lower.contains(' dr ')
        ? TransactionType.cashOut
        : TransactionType.cashIn;
    return _transaction(
      bookId: bookId,
      title: title,
      amount: amount.abs(),
      type: type,
      date: date,
      source: source,
      sequence: sequence,
      reference: reference,
    );
  }

  static LedgerTransaction? _fromLine(
    String line,
    String bookId,
    String source,
    int sequence,
  ) {
    final date = _firstDate(line);
    final amounts = RegExp(r'[-+]?\d[\d,]*(\.\d+)?')
        .allMatches(line)
        .map((match) => _parseAmount(match.group(0)!))
        .whereType<double>()
        .toList();
    if (date == null || amounts.isEmpty) return null;
    final amount = amounts.last;
    final balance = amounts.length > 1 ? amounts[amounts.length - 2] : null;
    final lower = line.toLowerCase();
    final type =
        amount < 0 ||
            lower.contains('debit') ||
            lower.contains('withdrawal') ||
            lower.contains(' cash out ') ||
            lower.contains(' dr ')
        ? TransactionType.cashOut
        : TransactionType.cashIn;
    final title = line
        .replaceAll(RegExp(r'\d{1,4}[-/]\d{1,2}[-/]\d{1,4}'), '')
        .replaceAll(RegExp(r'[-+]?\d[\d,]*(\.\d+)?'), '')
        .replaceAll(
          RegExp(r'\b(debit|credit|dr|cr)\b', caseSensitive: false),
          '',
        )
        .trim();
    return _transaction(
      bookId: bookId,
      title: title.isEmpty ? 'Imported transaction' : title,
      amount: amount.abs(),
      type: type,
      date: date,
      source: source,
      sequence: sequence,
      balance: balance,
    );
  }

  static LedgerTransaction _transaction({
    required String bookId,
    required String title,
    required double amount,
    required TransactionType type,
    required DateTime date,
    required String source,
    required int sequence,
    String reference = '',
    double? balance,
    String category = '',
  }) {
    final now = DateTime.now();
    return LedgerTransaction(
      id: AppStore.newId('txn'),
      bookId: bookId,
      title: title,
      amount: amount,
      type: type,
      occurredAt: date,
      createdAt: now,
      updatedAt: now,
      category: category.trim().isEmpty ? 'Imported' : category.trim(),
      paymentMode: '',
      notes: '',
      goalId: null,
      runningBalance: 0,
      externalReference: reference,
      statementBalance: balance,
      sequence: sequence,
      importSource: source,
    );
  }

  static bool _isHeader(String line) {
    final lower = line.toLowerCase();
    return lower.contains('date') &&
        (lower.contains('description') ||
            lower.contains('particular') ||
            lower.contains('amount'));
  }

  static DateTime? _firstDate(String input) {
    final match = RegExp(
      r'\b(\d{4}[-/]\d{1,2}[-/]\d{1,2}|\d{1,2}[-/]\d{1,2}[-/]\d{2,4})\b',
    ).firstMatch(input);
    return match == null ? null : _parseDate(match.group(1)!);
  }

  static DateTime? _parseDate(String input) {
    final match = RegExp(
      r'^(\S+?)(?:[ T](\d{1,2}):(\d{2})(?::(\d{0,2}))?(?:\.\d+)?)?$',
    ).firstMatch(input.trim());
    if (match == null) return null;
    for (final pattern in const [
      'yyyy-MM-dd',
      'yyyy/MM/dd',
      'dd-MM-yyyy',
      'dd/MM/yyyy',
      'dd-MMM-yyyy',
      'MM-dd-yyyy',
      'MM/dd/yyyy',
    ]) {
      try {
        final date = DateFormat(pattern).parseStrict(match.group(1)!);
        return DateTime(
          date.year,
          date.month,
          date.day,
          int.tryParse(match.group(2) ?? '') ?? 0,
          int.tryParse(match.group(3) ?? '') ?? 0,
          int.tryParse(match.group(4) ?? '') ?? 0,
        );
      } on FormatException {
        continue;
      }
    }
    return null;
  }

  /// Null for anything that isn't a number or is beyond [maxAmount], so a
  /// stray account number in an amount column can't become an entry.
  static double? _parseAmount(String input) {
    final value = double.tryParse(
      input.replaceAll(',', '').replaceAll(RegExp(r'[^0-9.+-]'), ''),
    );
    return value == null || value.abs() > maxAmount ? null : value;
  }
}
