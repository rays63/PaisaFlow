import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_flow/core/shared_statements.dart';
import 'package:paisa_flow/data/app_store.dart';
import 'package:paisa_flow/data/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _key = 'hissabkitab_data_v1';

Map<String, Object?> _book(String id, String name, {String type = 'bank'}) => {
  'id': id,
  'name': name,
  'createdAt': '2026-01-01T00:00:00.000',
  'updatedAt': '2026-01-01T00:00:00.000',
  'currency': 'NPR',
  'type': type,
};

Future<AppStore> _store(Map<String, Object?> data) async {
  SharedPreferences.setMockInitialValues({
    _key: jsonEncode({'transactions': <Object?>[], ...data}),
  });
  final store = AppStore();
  await store.load();
  return store;
}

LedgerTransaction _row(String id, {String bookId = ''}) => LedgerTransaction(
  id: id,
  bookId: bookId,
  title: id,
  amount: 520,
  type: TransactionType.cashOut,
  occurredAt: DateTime(2026, 11, 20),
  createdAt: DateTime(2026, 11, 20),
  updatedAt: DateTime(2026, 11, 20),
  category: 'Food',
  paymentMode: 'Bank',
  notes: '',
  goalId: null,
  runningBalance: 0,
  externalReference: '',
  statementBalance: null,
  sequence: 1,
  importSource: 'NIC Asia',
);

ParsedStatement _statement({String? source, String? account, int rows = 2}) =>
    ParsedStatement(
      fileName: 'statement.pdf',
      format: 'PDF',
      rows: [for (var i = 0; i < rows; i++) _row('row$i')],
      ignored: const [],
      source: source,
      account: account,
    );

void main() {
  group('what a shared file is', () {
    test('its kind comes from the name, however it was shared', () {
      const pdf = SharedStatement(name: 'nic_nov.PDF', path: '/tmp/a');
      const xls = SharedStatement(name: 'esewa.xlsx', path: '/tmp/b');
      const bare = SharedStatement(name: 'statement', path: '/tmp/c');

      expect(pdf.extension, 'pdf');
      expect(pdf.isPdf, isTrue);
      expect(xls.extension, 'xlsx');
      expect(xls.isPdf, isFalse);
      expect(bare.extension, '');
    });

    test('reading a file that is already gone gives nothing, not a throw', () {
      const missing = SharedStatement(
        name: 'gone.pdf',
        path: '/no/such/file.pdf',
      );

      expect(missing.read(), completion(isNull));
      expect(missing.discard(), completes);
    });
  });

  group('which account a statement belongs to', () {
    test('what is remembered is the bank and the account number', () {
      expect(
        _statement(source: 'NIC Asia', account: '4521').accountKey,
        'nic asia|4521',
      );
      expect(_statement(source: 'eSewa').accountKey, 'esewa');
      // Nothing named is nothing worth remembering.
      expect(_statement().accountKey, isNull);
    });

    test('an account this very statement went to before wins', () async {
      final store = await _store({
        'onboarded': true,
        'books': [_book('nic', 'NIC Asia'), _book('second', 'NIC Asia Two')],
      });
      final statement = _statement(source: 'NIC Asia', account: '4521');

      await store.rememberStatementAccount(statement, 'second');

      expect(store.statementAccountFor(statement), 'second');
      // A different number at the same bank is a different account, and
      // isn't quietly sent to the one that was remembered.
      expect(
        store.statementAccountFor(
          _statement(source: 'NIC Asia', account: '9000'),
        ),
        'nic',
      );
    });

    test('failing that, an account named after the bank', () async {
      final store = await _store({
        'onboarded': true,
        'books': [_book('nic', 'NIC Asia'), _book('esewa', 'eSewa')],
      });

      expect(
        store.statementAccountFor(_statement(source: 'eSewa', account: '210')),
        'esewa',
      );
    });

    test('a name match is a guess, not something remembered', () async {
      final store = await _store({
        'onboarded': true,
        'books': [_book('esewa', 'eSewa')],
      });
      final statement = _statement(source: 'eSewa', account: '210');

      // The account is found by its name, but nothing has been sent to it
      // yet: the screen says "looks like", not "remembered".
      expect(store.statementAccountFor(statement), 'esewa');
      expect(store.remembersStatement(statement), isFalse);

      await store.rememberStatementAccount(statement, 'esewa');

      expect(store.remembersStatement(statement), isTrue);
    });

    test('a bank with no account of its own matches nothing', () async {
      final store = await _store({
        'onboarded': true,
        'books': [_book('cash', 'Cash wallet', type: 'cash')],
      });

      expect(
        store.statementAccountFor(_statement(source: 'Nabil', account: '77')),
        isNull,
      );
      // Nor does a file nothing could be read from.
      expect(store.statementAccountFor(_statement()), isNull);
    });

    test('it survives being put away and read back', () async {
      final store = await _store({
        'onboarded': true,
        'books': [_book('nic', 'NIC Asia'), _book('esewa', 'eSewa')],
      });
      final statement = _statement(source: 'eSewa', account: '210');

      await store.rememberStatementAccount(statement, 'nic');
      final again = AppStore();
      await again.load();

      expect(again.statementAccountFor(statement), 'nic');
    });

    test('an account that is gone is forgotten with it', () async {
      final store = await _store({
        'onboarded': true,
        'books': [_book('nic', 'NIC Asia'), _book('kirana', 'Kirana shop')],
      });
      final statement = _statement(source: 'Nabil', account: '4521');
      await store.rememberStatementAccount(statement, 'kirana');

      await store.deleteBook('kirana');

      expect(store.statementAccountFor(statement), isNull);
      expect(store.statementAccounts, isEmpty);
    });

    test(
      'nothing is remembered against an account that never existed',
      () async {
        final store = await _store({
          'onboarded': true,
          'books': [_book('nic', 'NIC Asia')],
        });

        await store.rememberStatementAccount(
          _statement(source: 'eSewa'),
          'ghost',
        );

        expect(store.statementAccounts, isEmpty);
      },
    );
  });

  group('settling which account the rows go to', () {
    test('a statement read before the account was picked is re-stamped', () {
      final statement = _statement(source: 'NIC Asia', account: '4521');
      expect(statement.rows.every((row) => row.bookId.isEmpty), isTrue);

      final placed = statement.inBook('nic');

      expect(placed.rows.every((row) => row.bookId == 'nic'), isTrue);
      expect(placed.rows.length, statement.rows.length);
      // Everything else about the file is unchanged.
      expect(placed.source, 'NIC Asia');
      expect(placed.account, '4521');
      expect(placed.fileName, statement.fileName);
      // And the file it was read from is left as it was.
      expect(statement.rows.every((row) => row.bookId.isEmpty), isTrue);
    });

    test('rows only count as duplicates within their own account', () async {
      final store = await _store({
        'onboarded': true,
        'books': [_book('nic', 'NIC Asia'), _book('esewa', 'eSewa')],
      });
      final statement = _statement(source: 'NIC Asia', account: '4521');

      final into = store.previewBatch('nic', [statement.inBook('nic')]);
      expect(into.combined.importable.length, 2);
      expect(into.combined.duplicates, isEmpty);

      await store.commitImport(into.combined);

      // The same file again, into the same account: nothing new.
      expect(
        store
            .previewBatch('nic', [statement.inBook('nic')])
            .combined
            .importable,
        isEmpty,
      );
      // But into a different account it is two fresh entries, because it
      // is a different account's money.
      expect(
        store
            .previewBatch('esewa', [statement.inBook('esewa')])
            .combined
            .importable
            .length,
        2,
      );
    });
  });
}
