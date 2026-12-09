import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_flow/data/app_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// An entry as build 5 left it: read off a statement, filed under the one
/// grey "Imported" heap because the rules of the day named nothing.
Map<String, Object?> _row(
  String id,
  String title, {
  String category = 'Imported',
  String notes = '',
  String source = 'NIC Asia',
  String? transferId,
  bool valueUpdate = false,
}) => {
  'id': id,
  'bookId': 'NIC',
  'title': title,
  'amount': 500.0,
  'type': 'cashOut',
  'occurredAt': '2026-10-12T10:00:00.000',
  'createdAt': '2026-10-12T10:00:00.000',
  'updatedAt': '2026-10-12T10:00:00.000',
  'category': category,
  'paymentMode': 'QR',
  'notes': notes,
  'importSource': source,
  'transferId': transferId,
  'valueUpdate': valueUpdate,
};

Future<AppStore> _store(List<Map<String, Object?>> rows) async {
  SharedPreferences.setMockInitialValues({
    'hissabkitab_data_v1': jsonEncode({
      'onboarded': true,
      'defaultCurrency': 'NPR',
      'books': [
        {
          'id': 'NIC',
          'name': 'NIC',
          'createdAt': '2026-01-01T00:00:00.000',
          'updatedAt': '2026-01-01T00:00:00.000',
          'currency': 'NPR',
          'type': 'bank',
        },
      ],
      'transactions': rows,
    }),
  });
  final store = AppStore();
  await store.load();
  return store;
}

String? _categoryOf(AppStore store, String id) =>
    store.transactionById(id)?.category;

void main() {
  test(
    'entries imported before the rules knew the names are read again',
    () async {
      final store = await _store([
        _row('a', 'QR · Baithak'),
        _row('b', 'NTC top up 9841'),
        // A mart is groceries by rule, before its name is even read.
        _row('c', 'QR · Mega Mart Nagaun'),
        // Only the other side is named, so how it moved is all there is.
        _row('d', 'IPS · Raymond Maharjan'),
        // A reference and nothing else: no rule can make anything of it.
        _row('e', 'QR · 9843692200'),
      ]);
      expect(store.unnamedImports, 5);

      final plan = store.planRecategorise();
      expect(plan.changes.length, 4);
      expect(plan.unnamed, 1);
      expect(
        {for (final change in plan.changes) change.entry.id: change.category},
        {
          'a': 'Baithak',
          'b': 'Cellular topup',
          'c': 'Groceries',
          'd': 'Transfer',
        },
      );

      expect(await store.applyRecategorise(plan), 4);
      expect(_categoryOf(store, 'a'), 'Baithak');
      expect(_categoryOf(store, 'b'), 'Cellular topup');
      expect(_categoryOf(store, 'e'), 'Imported');
      expect(store.unnamedImports, 1);

      // A second run has nothing left to do.
      expect(store.planRecategorise().isEmpty, isTrue);
    },
  );

  test('the bank wording kept in the notes is read too', () async {
    // The title was cleaned on the way in and the raw line moved to the
    // notes; the keyword only survives there.
    final store = await _store([
      _row('a', 'Fund transfer', notes: 'FT,174787537,chiya,'),
    ]);
    expect(store.planRecategorise().changes.single.category, 'Chiya');
  });

  test('a category the user set is never touched', () async {
    final store = await _store([
      // The user corrected this one by hand.
      _row('a', 'QR · Baithak', category: 'Food'),
      // Not from an import at all.
      _row('b', 'QR · Baithak', source: ''),
      // Money moved, not spent.
      _row('c', 'QR · Baithak', transferId: 'xfer_1'),
      _row('d', 'QR · Baithak', valueUpdate: true),
    ]);
    expect(store.unnamedImports, 0);
    expect(store.planRecategorise().isEmpty, isTrue);
    expect(_categoryOf(store, 'a'), 'Food');
  });

  test('a title the user taught beats the rules', () async {
    final store = await _store([_row('a', 'QR · Baithak')]);
    final entry = store.transactionById('a')!;
    await store.saveTransaction(entry.copyWith(category: 'Chiya'));
    // Another row with the same title, still sitting in the heap.
    final second = await _store([
      _row('a', 'QR · Baithak', category: 'Chiya'),
      _row('b', 'QR · Baithak'),
    ]);
    second.learnedCategories['qr · baithak'] = 'Chiya';
    expect(second.planRecategorise().changes.single.category, 'Chiya');
  });

  test('categories join the picker on an import\'s terms', () async {
    final store = await _store([
      _row('a', 'QR · Baithak'),
      _row('b', 'QR · Baithak'),
      _row('c', 'QR · Baithak'),
      // One visit only: the entry keeps the name, the picker doesn't.
      _row('d', 'QR · Gyanu Nepal'),
      // A rule's own word is the app's, so it is kept however few rows.
      _row('e', 'NTC top up 9841'),
    ]);
    await store.applyRecategorise(store.planRecategorise());
    expect(store.categories, containsAll(['Baithak', 'Cellular topup']));
    expect(store.categories, isNot(contains('Gyanu Nepal')));
    expect(_categoryOf(store, 'd'), 'Gyanu Nepal');
  });

  test('the run is one line in each entry\'s history', () async {
    final store = await _store([_row('a', 'QR · Baithak')]);
    await store.applyRecategorise(store.planRecategorise());
    final line = store.logs.where((log) => log.transactionId == 'a').last;
    expect(line.code, 'category');
    expect(line.args, ['Imported', 'Baithak']);
  });

  group('undo', () {
    test('puts the entries back and takes its categories out', () async {
      final store = await _store([
        _row('a', 'QR · Baithak'),
        _row('b', 'QR · Baithak'),
        _row('c', 'QR · Baithak'),
      ]);
      await store.applyRecategorise(store.planRecategorise());
      expect(store.categories, contains('Baithak'));

      expect(await store.undoRecategorise(), 3);
      expect(_categoryOf(store, 'a'), 'Imported');
      expect(store.categories, isNot(contains('Baithak')));
      expect(store.lastRecategorise, isNull);
      expect(store.unnamedImports, 3);
      // Nothing left to undo.
      expect(await store.undoRecategorise(), 0);
    });

    test('leaves alone an entry the user has changed since', () async {
      final store = await _store([
        _row('a', 'QR · Baithak'),
        _row('b', 'NTC top up 9841'),
      ]);
      await store.applyRecategorise(store.planRecategorise());
      await store.saveTransaction(
        store.transactionById('a')!.copyWith(category: 'Chiya'),
      );

      expect(await store.undoRecategorise(), 1);
      expect(_categoryOf(store, 'a'), 'Chiya');
      expect(_categoryOf(store, 'b'), 'Imported');
      // Baithak stays: the entry the user kept still uses it.
      expect(store.categories, isNot(contains('Cellular topup')));
    });

    test('the run survives a restart', () async {
      final store = await _store([_row('a', 'QR · Baithak')]);
      await store.applyRecategorise(store.planRecategorise());
      final again = AppStore();
      await again.load();
      expect(again.lastRecategorise?.moved, {'a': 'Baithak'});
      expect(await again.undoRecategorise(), 1);
    });
  });
}
