import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_flow/data/app_store.dart';
import 'package:paisa_flow/data/column_map.dart';
import 'package:paisa_flow/data/import_parser.dart';
import 'package:paisa_flow/data/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<List<String>> _table(String csv) =>
    ImportParser.readTable(utf8.encode(csv))!;

/// A bank nobody has written a parser for: one signed amount column and
/// headings the detector has never seen.
const _oneColumn = '''
Machhapuchchhre Bank Limited
Statement of Account

Txn Dt,Narration Text,Value,Running
2026-11-02,QR PAYMENT BHATBHATENI,-6200,54000
2026-11-03,SALARY CREDIT NOV,68000,122000
2026-11-05,ATM WDL NAXAL,-5000,117000
''';

/// No headings at all: a sheet somebody keeps by hand.
const _bare = '''
2026-11-02,Dal bhat,300
2026-11-03,Bus fare,60
2026-11-04,Momo,450
''';

Future<AppStore> _store() async {
  SharedPreferences.setMockInitialValues({
    'hissabkitab_data_v1': jsonEncode({
      'onboarded': true,
      'defaultCurrency': 'NPR',
      'books': [
        {
          'id': 'b1',
          'name': 'MBL',
          'createdAt': '2026-01-01T00:00:00.000',
          'updatedAt': '2026-01-01T00:00:00.000',
          'currency': 'NPR',
          'type': 'bank',
        },
      ],
      'transactions': <Object>[],
    }),
  });
  final store = AppStore();
  await store.load();
  return store;
}

void main() {
  group('guessing the shape', () {
    test('finds the headings under the bank\'s letterhead', () {
      final map = ImportParser.suggestMap(_table(_oneColumn));
      expect(map.headerRow, 3);
      expect(map.date, 0);
      expect(map.description, 1);
      expect(map.amount, 2, reason: 'one signed column, not two');
      expect(map.debit, isNull);
      expect(map.credit, isNull);
      expect(map.usable, isTrue);
    });

    test('reads a sheet with no headings from its data', () {
      final map = ImportParser.suggestMap(_table(_bare));
      expect(map.headerRow, -1);
      expect(map.date, 0);
      expect(map.description, 1);
      expect(map.amount, 2);
    });

    test('a layout the old detector already knew is left to it', () {
      final map = ImportParser.suggestMap(
        _table(
          'Date,Description,Debit,Credit,Balance\n'
          '2026-11-02,Momo,450,,54000\n',
        ),
      );
      expect(map.debit, 2);
      expect(map.credit, 3);
      expect(map.balance, 4);
      expect(map.amount, isNull);
    });
  });

  group('reading with a mapping', () {
    test('the sign says which way the money went', () {
      final rows = _table(_oneColumn);
      final statement = ImportParser.readMapped(
        fileName: 'mbl.csv',
        bookId: 'b1',
        rows: rows,
        map: ImportParser.suggestMap(rows),
        source: 'Machhapuchchhre',
      );
      expect(statement.rows, hasLength(3));
      expect(statement.ignored, isEmpty);
      expect(statement.source, 'Machhapuchchhre');
      final [first, second, third] = statement.rows;
      expect(first.type, TransactionType.cashOut);
      expect(first.amount, 6200);
      expect(second.type, TransactionType.cashIn);
      expect(second.amount, 68000);
      expect(third.amount, 5000);
      expect(first.occurredAt, DateTime(2026, 11, 2));
      // The bank's name becomes the payment mode, as for every other bank.
      expect(first.paymentMode, isNotEmpty);
    });

    test('a bank that writes withdrawals as positive', () {
      final rows = _table(_oneColumn);
      final statement = ImportParser.readMapped(
        fileName: 'mbl.csv',
        bookId: 'b1',
        rows: rows,
        map: ImportParser.suggestMap(rows).copyWith(outIsNegative: false),
      );
      expect(statement.rows.first.type, TransactionType.cashIn);
      expect(statement.rows[1].type, TransactionType.cashOut);
    });

    test('two columns for the money work as well as one', () {
      final rows = _table(
        'When,What,Paid out,Paid in\n'
        '2026-11-02,Momo,450,\n'
        '2026-11-03,Salary,,68000\n',
      );
      var map = ImportParser.suggestMap(rows);
      map = map.assign(ColumnRole.date, 0);
      map = map.assign(ColumnRole.description, 1);
      map = map.assign(ColumnRole.debit, 2);
      map = map.assign(ColumnRole.credit, 3);
      final statement = ImportParser.readMapped(
        fileName: 'x.csv',
        bookId: 'b1',
        rows: rows,
        map: map,
      );
      expect(statement.rows.map((r) => r.type), [
        TransactionType.cashOut,
        TransactionType.cashIn,
      ]);
    });

    test('rows without a date or an amount are skipped, not guessed', () {
      final rows = _table(
        'Date,What,Amount\n'
        '2026-11-02,Momo,-450\n'
        'Subtotal,,-450\n'
        '2026-11-03,Nothing happened,\n',
      );
      final statement = ImportParser.readMapped(
        fileName: 'x.csv',
        bookId: 'b1',
        rows: rows,
        map: ImportParser.suggestMap(rows),
      );
      expect(statement.rows, hasLength(1));
      expect(statement.ignored, hasLength(2));
    });

    test('a mapping that says nothing reads nothing', () {
      final rows = _table(_bare);
      const empty = ColumnMap(
        id: '',
        name: '',
        signature: '',
        headerRow: -1,
        date: -1,
      );
      expect(empty.usable, isFalse);
      final statement = ImportParser.readMapped(
        fileName: 'x.csv',
        bookId: 'b1',
        rows: rows,
        map: empty,
      );
      expect(statement.rows, isEmpty);
    });
  });

  group('pointing a column at a role', () {
    test('a column only ever does one job', () {
      var map = ImportParser.suggestMap(_table(_oneColumn));
      // Point the description column at the date instead.
      map = map.assign(ColumnRole.date, 1);
      expect(map.date, 1);
      expect(map.description, isNull, reason: 'it cannot be both');
    });

    test('choosing one amount column drops the two-column pair', () {
      var map = ImportParser.suggestMap(
        _table('Date,Description,Debit,Credit\n2026-11-02,Momo,450,\n'),
      );
      expect(map.debit, 2);
      map = map.assign(ColumnRole.amount, 2);
      expect(map.amount, 2);
      expect(map.debit, isNull);
      expect(map.credit, isNull);
    });

    test('choosing a debit column drops the single amount column', () {
      var map = ImportParser.suggestMap(_table(_oneColumn));
      expect(map.amount, 2);
      map = map.assign(ColumnRole.debit, 2);
      expect(map.debit, 2);
      expect(map.amount, isNull);
    });

    test('a role can be cleared', () {
      var map = ImportParser.suggestMap(_table(_oneColumn));
      map = map.assign(ColumnRole.description, null);
      expect(map.description, isNull);
      expect(map.roleOf(1), ColumnRole.ignore);
    });
  });

  group('remembering a layout', () {
    test('the same headings are recognised next time', () async {
      final store = await _store();
      final rows = _table(_oneColumn);
      await store.saveColumnMap(
        ImportParser.suggestMap(rows).copyWith(name: 'Machhapuchchhre'),
      );
      // Next month's statement: same headings, different rows.
      final next = _table(
        'Machhapuchchhre Bank Limited\n'
        'Statement of Account\n'
        '\n'
        'Txn Dt,Narration Text,Value,Running\n'
        '2026-12-02,SHOP,-1200,52800\n',
      );
      final known = store.columnMapFit(next);
      expect(known, isNotNull);
      expect(known!.name, 'Machhapuchchhre');
      final statement = ImportParser.readMapped(
        fileName: 'dec.csv',
        bookId: 'b1',
        rows: next,
        map: known,
      );
      expect(statement.rows.single.amount, 1200);
    });

    test('a different bank is not mistaken for it', () async {
      final store = await _store();
      final rows = _table(_oneColumn);
      await store.saveColumnMap(
        ImportParser.suggestMap(rows).copyWith(name: 'Machhapuchchhre'),
      );
      final other = _table(
        'Some Other Bank\n'
        'Statement\n'
        '\n'
        'Posting Date,Details,Withdrawn,Deposited\n'
        '2026-12-02,SHOP,1200,\n',
      );
      expect(store.columnMapFit(other), isNull);
    });

    test('teaching the same bank twice keeps one layout', () async {
      final store = await _store();
      final rows = _table(_oneColumn);
      await store.saveColumnMap(
        ImportParser.suggestMap(rows).copyWith(name: 'MBL'),
      );
      await store.saveColumnMap(
        ImportParser.suggestMap(rows).copyWith(name: 'Machhapuchchhre'),
      );
      expect(store.columnMaps, hasLength(1));
      expect(store.columnMaps.single.name, 'Machhapuchchhre');
    });

    test('a layout with no name still has one', () async {
      final store = await _store();
      final saved = await store.saveColumnMap(
        ImportParser.suggestMap(_table(_oneColumn)),
      );
      expect(saved.name, isNotEmpty);
    });

    test('layouts survive a restart and can be forgotten', () async {
      final store = await _store();
      final saved = await store.saveColumnMap(
        ImportParser.suggestMap(_table(_oneColumn)).copyWith(name: 'MBL'),
      );
      final again = AppStore();
      await again.load();
      expect(again.columnMaps.single.name, 'MBL');
      expect(again.columnMaps.single.amount, 2);
      await again.deleteColumnMap(saved.id);
      expect(again.columnMaps, isEmpty);
    });
  });

  test('a file that is not a table reads as nothing', () {
    expect(ImportParser.readTable(utf8.encode('')), isNull);
  });
}
