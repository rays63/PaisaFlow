/// Statements shared into the app from somewhere else.
///
/// The phone's own share sheet is the way in: a PDF or Excel statement in
/// an email, in Files, or in a bank's own app is handed to Paisa Flow,
/// which copies it somewhere only it can read and then asks which account
/// it belongs to. Nothing here parses or saves anything — it only carries
/// the file across from the platform and tells the shell it has arrived.
library;

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// One file the share sheet handed over, already copied into the app's
/// own storage: the other app can take its copy back at any moment.
@immutable
class SharedStatement {
  const SharedStatement({required this.name, required this.path});

  /// What to call it on screen, e.g. `nic_statement_nov.pdf`.
  final String name;

  /// Where the app's private copy sits.
  final String path;

  /// Lower-case, without the dot; empty when the name has none.
  String get extension {
    final dot = name.lastIndexOf('.');
    return dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
  }

  bool get isPdf => extension == 'pdf';

  /// Read once, when the account has been settled. Null when the copy has
  /// already gone — a share the user left sitting for a long while.
  Future<Uint8List?> read() async {
    try {
      final file = File(path);
      return await file.exists() ? await file.readAsBytes() : null;
    } catch (_) {
      return null;
    }
  }

  /// Throws away the app's copy. Called whether the import happened or
  /// not: a statement is nobody's business once it has been dealt with.
  Future<void> discard() async {
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } catch (_) {
      // A copy that is already gone needs no tidying.
    }
  }

  @override
  bool operator ==(Object other) =>
      other is SharedStatement && other.path == path && other.name == name;

  @override
  int get hashCode => Object.hash(name, path);
}

/// Files waiting for the shell to ask which account they belong to.
///
/// Parked here because the platform can hand them over before the app has
/// drawn a frame, exactly as a launcher shortcut can.
final pendingSharedStatements = ValueNotifier<List<SharedStatement>?>(null);

const _channel = MethodChannel('paisaflow/shared');

/// Picks up anything shared while the app wasn't running, and listens for
/// anything shared while it is. Safe to call again.
Future<void> watchSharedStatements() async {
  if (!_supported) return;
  // The platform never hands files over: it says there are some, and we
  // go and get them. A share can arrive before Dart is listening — on a
  // cold start it is what started the app — and anything pushed then
  // would be said to nobody.
  _channel.setMethodCallHandler((call) async {
    if (call.method == 'pull') await _pull();
  });
  await _pull();
}

Future<void> _pull() async {
  try {
    _park(await _channel.invokeMethod<List<Object?>>('take'));
  } on MissingPluginException {
    // An older build of the app shell, or a platform with no share-in.
  } catch (error) {
    debugPrint('Shared statements unavailable: $error');
  }
}

/// Clears the files the shell has taken on, so going back to the app
/// later doesn't open the same share again.
void clearSharedStatements() => pendingSharedStatements.value = null;

void _park(Object? arguments) {
  final files = _parse(arguments);
  if (files.isEmpty) return;
  // A second share while one is still waiting adds to it rather than
  // replacing it, so nothing the user sent is quietly dropped.
  final waiting = pendingSharedStatements.value ?? const <SharedStatement>[];
  pendingSharedStatements.value = [
    ...waiting,
    ...files.where((file) => !waiting.contains(file)),
  ];
}

List<SharedStatement> _parse(Object? arguments) {
  if (arguments is! List) return const [];
  final files = <SharedStatement>[];
  for (final entry in arguments) {
    if (entry is! Map) continue;
    final path = entry['path']?.toString();
    final name = entry['name']?.toString();
    if (path == null || path.isEmpty) continue;
    files.add(
      SharedStatement(
        name: name == null || name.isEmpty ? path.split('/').last : name,
        path: path,
      ),
    );
  }
  return files;
}

/// The real platform, not the target one: under `flutter test` the target
/// platform says Android while there is no Android to talk to.
bool get _supported => !kIsWeb && (Platform.isAndroid || Platform.isIOS);
