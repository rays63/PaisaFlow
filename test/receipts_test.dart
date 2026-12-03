import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_flow/data/app_store.dart';
import 'package:paisa_flow/data/backup.dart';
import 'package:paisa_flow/data/models.dart';
import 'package:paisa_flow/data/receipts.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A tiny but real file; the folder only ever stores bytes.
Uint8List _photo(int seed) =>
    Uint8List.fromList(List.generate(64, (i) => (i * seed) % 256));

late Directory _folder;

LedgerTransaction _entry(String id, {List<String> photos = const []}) =>
    LedgerTransaction.fromJson({
      'id': id,
      'bookId': 'nic',
      'title': 'Lunch',
      'amount': 450.0,
      'type': 'cashOut',
      'occurredAt': '2026-12-01T12:00:00.000',
      'createdAt': '2026-12-01T12:00:00.000',
      'updatedAt': '2026-12-01T12:00:00.000',
      'category': 'Food',
      'paymentMode': '',
      'notes': '',
      'importSource': '',
      if (photos.isNotEmpty) 'photos': photos,
    });

Future<AppStore> _store(List<LedgerTransaction> entries) async {
  SharedPreferences.setMockInitialValues({
    'hissabkitab_data_v1': jsonEncode({
      'onboarded': true,
      'defaultCurrency': 'NPR',
      'books': [
        {
          'id': 'nic',
          'name': 'NIC Asia',
          'createdAt': '2026-01-01T00:00:00.000',
          'updatedAt': '2026-01-01T00:00:00.000',
          'currency': 'NPR',
          'type': 'bank',
        },
      ],
      'transactions': [for (final e in entries) e.toJson()],
    }),
  });
  final store = AppStore();
  await store.load();
  return store;
}

void main() {
  setUp(() {
    _folder = Directory.systemTemp.createTempSync('pf_receipts');
    Receipts.testFolder = _folder;
    Receipts.reset();
  });

  tearDown(() {
    Receipts.testFolder = null;
    if (_folder.existsSync()) _folder.deleteSync(recursive: true);
  });

  test('a photo is written under a name of our own', () async {
    final name = await Receipts.add(_photo(3));
    expect(name, startsWith('rcpt_'));
    expect(name, endsWith('.jpg'));
    expect((await Receipts.fileOf(name)).existsSync(), isTrue);
    expect(await Receipts.bytesUsed([name]), 64);
  });

  test('an entry carries its photos through JSON', () {
    final entry = _entry('a', photos: ['one.jpg', 'two.jpg']);
    final again = LedgerTransaction.fromJson(entry.toJson());
    expect(again.photos, ['one.jpg', 'two.jpg']);
    // An entry without any says nothing about them.
    expect(_entry('b').toJson().containsKey('photos'), isFalse);
  });

  test('removing a photo takes the file with it', () async {
    final name = await Receipts.add(_photo(5));
    await Receipts.remove([name]);
    expect((await Receipts.fileOf(name)).existsSync(), isFalse);
    // One that is already gone is not an error.
    await Receipts.remove([name, 'never_existed.jpg']);
  });

  test('deleting an entry clears the photos nobody else claims', () async {
    final kept = await Receipts.add(_photo(7));
    final going = await Receipts.add(_photo(9));
    final store = await _store([
      _entry('a', photos: [kept]),
      _entry('b', photos: [going]),
    ]);
    await store.deleteTransaction('b');
    expect((await Receipts.fileOf(kept)).existsSync(), isTrue);
    expect((await Receipts.fileOf(going)).existsSync(), isFalse);
  });

  test('a sweep clears what no entry claims', () async {
    final claimed = await Receipts.add(_photo(11));
    final orphan = await Receipts.add(_photo(13));
    final store = await _store([
      _entry('a', photos: [claimed]),
    ]);
    expect(store.claimedPhotos, {claimed});
    expect(await store.sweepPhotos(), 1);
    expect((await Receipts.fileOf(claimed)).existsSync(), isTrue);
    expect((await Receipts.fileOf(orphan)).existsSync(), isFalse);
  });

  group('backup', () {
    test('photos travel in the file and come back', () async {
      final name = await Receipts.add(_photo(17));
      final store = await _store([
        _entry('a', photos: [name]),
      ]);
      final bytes = await BackupCodec.encode({
        ...store.snapshot(),
        'receipts': await Receipts.readAll(store.claimedPhotos),
      }, appVersion: '1.1.0');

      // The phone loses everything, including the folder.
      await Receipts.remove([name]);
      expect((await Receipts.fileOf(name)).existsSync(), isFalse);

      final read = AppStore.readBackupData(await BackupCodec.decode(bytes));
      expect(read.restoredPhotos.keys, [name]);
      final fresh = await _store([]);
      await fresh.restoreReplace(read);
      expect(fresh.transactions.single.photos, [name]);
      final back = await Receipts.fileOf(name);
      expect(back.existsSync(), isTrue);
      expect(await back.readAsBytes(), _photo(17));
    });

    test('an older backup without photos restores as it always did', () async {
      final store = await _store([_entry('a')]);
      final bytes = await BackupCodec.encode(
        store.snapshot(),
        appVersion: '1.0.0',
      );
      final read = AppStore.readBackupData(await BackupCodec.decode(bytes));
      expect(read.restoredPhotos, isEmpty);
      final fresh = await _store([]);
      await fresh.restoreReplace(read);
      expect(fresh.transactions.single.photos, isEmpty);
    });

    test('a merge adds the file\'s photos and keeps this phone\'s', () async {
      final mine = await Receipts.add(_photo(19));
      final theirs = 'rcpt_from_the_file.jpg';
      final store = await _store([
        _entry('a', photos: [mine]),
      ]);
      final other = AppStore.readBackupData({
        'books': [
          {
            'id': 'nic',
            'name': 'NIC Asia',
            'createdAt': '2026-01-01T00:00:00.000',
            'updatedAt': '2026-01-01T00:00:00.000',
            'currency': 'NPR',
            'type': 'bank',
          },
        ],
        'transactions': [
          _entry('b', photos: [theirs]).toJson(),
        ],
        'receipts': {theirs: base64Encode(_photo(23))},
      });
      await store.restoreMerge(other);
      expect((await Receipts.fileOf(mine)).existsSync(), isTrue);
      expect((await Receipts.fileOf(theirs)).existsSync(), isTrue);
      expect(store.claimedPhotos, {mine, theirs});
    });
  });
}
