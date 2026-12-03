import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// The photos attached to entries: a bill, a slip, a receipt.
///
/// They live in a folder of the app's own, so no other app can read them
/// and uninstalling takes them with it. An entry stores only the file
/// name, never a path, so the folder can move between installs and
/// platforms without breaking anything.
class Receipts {
  Receipts._();

  static const folder = 'receipts';

  /// Set in tests, where there is no app documents folder.
  @visibleForTesting
  static Directory? testFolder;

  static Directory? _cached;

  /// The folder, made if it isn't there yet.
  static Future<Directory> dir() async {
    final override = testFolder;
    if (override != null) {
      if (!override.existsSync()) await override.create(recursive: true);
      return override;
    }
    final cached = _cached;
    if (cached != null) return cached;
    final base = await getApplicationDocumentsDirectory();
    final made = Directory('${base.path}/$folder');
    if (!made.existsSync()) await made.create(recursive: true);
    return _cached = made;
  }

  /// Forgets the cached folder; for tests that change [testFolder].
  @visibleForTesting
  static void reset() => _cached = null;

  /// The folder, or null when the phone won't say where it is.
  ///
  /// Photos are the one part of the app that can be missing without the
  /// money being wrong, so nothing here throws: a phone that won't say
  /// where its documents live simply has no photos, and the entries keep
  /// their names for next time. Every caller checks for null, and the
  /// ones with nothing to do never ask, so a run without a folder (a
  /// widget test, say) costs nothing.
  static Future<Directory?> _folder() async {
    try {
      return await dir();
    } catch (error) {
      debugPrint('Receipts folder unavailable: $error');
      return null;
    }
  }

  static Future<File> fileOf(String name) async =>
      File('${(await dir()).path}/$name');

  /// Copies [bytes] in under a name of our own and returns it. The name
  /// carries no meaning beyond being unique: the entry it belongs to is
  /// what gives it one.
  static Future<String> add(Uint8List bytes, {String extension = 'jpg'}) async {
    final folder = await _folder();
    if (folder == null) throw const FileSystemException('No receipts folder');
    final name =
        'rcpt_${DateTime.now().microsecondsSinceEpoch}_'
        '${bytes.length % 100000}.$extension';
    await File('${folder.path}/$name').writeAsBytes(bytes, flush: true);
    return name;
  }

  /// Removes [names] from the folder. A photo that isn't there is not an
  /// error: the file may already be gone.
  static Future<void> remove(Iterable<String> names) async {
    if (names.isEmpty) return;
    final folder = await _folder();
    if (folder == null) return;
    for (final name in names) {
      try {
        final file = File('${folder.path}/$name');
        if (file.existsSync()) await file.delete();
      } catch (error) {
        debugPrint('Receipt $name could not be removed: $error');
      }
    }
  }

  /// Every photo still on the phone, as name → bytes, for a backup.
  static Future<Map<String, String>> readAll(Iterable<String> names) async {
    final out = <String, String>{};
    if (names.isEmpty) return out;
    final folder = await _folder();
    if (folder == null) return out;
    for (final name in names.toSet()) {
      try {
        final file = File('${folder.path}/$name');
        if (file.existsSync()) {
          out[name] = base64Encode(await file.readAsBytes());
        }
      } catch (error) {
        debugPrint('Receipt $name could not be read: $error');
      }
    }
    return out;
  }

  /// Writes photos from a backup back into the folder, skipping any that
  /// are already there. Returns how many were written.
  static Future<int> writeAll(Map<String, String> photos) async {
    var written = 0;
    if (photos.isEmpty) return written;
    final folder = await _folder();
    if (folder == null) return written;
    for (final MapEntry(key: name, value: data) in photos.entries) {
      try {
        final file = File('${folder.path}/$name');
        if (file.existsSync()) continue;
        await file.writeAsBytes(base64Decode(data), flush: true);
        written++;
      } catch (error) {
        debugPrint('Receipt $name could not be written: $error');
      }
    }
    return written;
  }

  /// What the photos take up on the phone, in bytes.
  static Future<int> bytesUsed(Iterable<String> names) async {
    var total = 0;
    if (names.isEmpty) return total;
    final folder = await _folder();
    if (folder == null) return total;
    for (final name in names.toSet()) {
      try {
        final file = File('${folder.path}/$name');
        if (file.existsSync()) total += await file.length();
      } catch (_) {
        // A photo we can't measure just doesn't count.
      }
    }
    return total;
  }

  /// Deletes photos in the folder that no entry claims any more — the
  /// leftovers of an edit that removed one, or of a restore that replaced
  /// everything.
  static Future<int> sweep(Set<String> keep) async {
    var removed = 0;
    final folder = await _folder();
    if (folder == null) return removed;
    try {
      for (final item in folder.listSync()) {
        final name = item.path.split(Platform.pathSeparator).last;
        if (item is! File || keep.contains(name)) continue;
        await item.delete();
        removed++;
      }
    } catch (error) {
      debugPrint('Receipts could not be swept: $error');
    }
    return removed;
  }
}
