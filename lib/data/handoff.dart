/// Moving everything to a new phone without a cloud account.
///
/// The old phone seals a backup with a key made up on the spot, serves it
/// from a web server inside the app on the local Wi-Fi, and shows a QR
/// with the address and the key. The new phone scans it, downloads the
/// bytes and restores them through the ordinary restore flow.
///
/// Nothing leaves the local network, the server is alive only while the
/// sending screen is open, the path is a random token (anything else gets
/// a 404), and the key only ever exists on the two screens and in the QR.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// What the QR says: version, host, port, path token, key.
class HandoffTicket {
  const HandoffTicket({
    required this.host,
    required this.port,
    required this.token,
    required this.key,
  });

  final String host;
  final int port;
  final String token;
  final String key;

  static const scheme = 'pfmove';
  static const version = 1;

  Uri get uri => Uri.parse('http://$host:$port/$token');

  /// `pfmove:1|192.168.1.14|53217|<token>|<key>`
  String get code => '$scheme:$version|$host|$port|$token|$key';

  /// Reads a scanned code, or null when it is some other QR entirely.
  static HandoffTicket? parse(String raw) {
    final text = raw.trim();
    if (!text.startsWith('$scheme:')) return null;
    final parts = text.substring(scheme.length + 1).split('|');
    if (parts.length != 5) return null;
    if (int.tryParse(parts[0]) != version) return null;
    final port = int.tryParse(parts[2]);
    if (port == null || port <= 0 || port > 65535) return null;
    if (parts[1].isEmpty || parts[3].isEmpty || parts[4].isEmpty) return null;
    return HandoffTicket(
      host: parts[1],
      port: port,
      token: parts[3],
      key: parts[4],
    );
  }
}

/// Why a handoff couldn't happen.
enum HandoffProblem {
  /// This phone isn't on a network anyone could reach it on.
  noNetwork,

  /// The QR was something else — a payment code, a website.
  notAHandoff,

  /// The other phone didn't answer: different Wi-Fi, or it gave up.
  unreachable,

  /// It answered, but not with the backup.
  refused,
}

class HandoffException implements Exception {
  const HandoffException(this.problem);

  final HandoffProblem problem;

  @override
  String toString() => 'HandoffException(${problem.name})';
}

/// Private-network ranges, the only addresses worth showing: a phone's
/// public address would not be reachable from the next phone anyway.
bool _isPrivate(String address) {
  final parts = address.split('.').map(int.tryParse).toList();
  if (parts.length != 4 || parts.contains(null)) return false;
  final [a, b, _, _] = parts.cast<int>();
  if (a == 10) return true;
  if (a == 192 && b == 168) return true;
  if (a == 172 && b >= 16 && b <= 31) return true;
  // Wi-Fi Direct and hotspot ranges.
  if (a == 169 && b == 254) return true;
  return false;
}

/// This phone's address on the local network, or null when it has none.
Future<String?> localAddress() async {
  try {
    final interfaces = await NetworkInterface.list(
      type: InternetAddressType.IPv4,
      includeLoopback: false,
      includeLinkLocal: false,
    );
    final all = [
      for (final interface in interfaces)
        for (final address in interface.addresses) address.address,
    ];
    return all.where(_isPrivate).firstOrNull ?? all.firstOrNull;
  } catch (_) {
    return null;
  }
}

/// Serves one sealed backup to one phone, once.
class HandoffSender {
  HandoffSender._(this._server, this.ticket, this._bytes);

  final HttpServer _server;
  final HandoffTicket ticket;
  final Uint8List _bytes;
  final _sent = Completer<void>();
  bool _closed = false;

  /// Completes the moment the other phone has the whole file.
  Future<void> get delivered => _sent.future;

  int get size => _bytes.length;

  /// Starts serving [sealed]. [key] is the password it was sealed with and
  /// travels only in the ticket.
  ///
  /// Throws [HandoffException] with [HandoffProblem.noNetwork] when this
  /// phone has no local address to be reached on.
  static Future<HandoffSender> start({
    required Uint8List sealed,
    required String key,
  }) async {
    final host = await localAddress();
    if (host == null) {
      throw const HandoffException(HandoffProblem.noNetwork);
    }
    final server = await HttpServer.bind(InternetAddress.anyIPv4, 0);
    final sender = HandoffSender._(
      server,
      HandoffTicket(
        host: host,
        port: server.port,
        token: randomToken(),
        key: key,
      ),
      sealed,
    );
    unawaited(sender._serve());
    return sender;
  }

  Future<void> _serve() async {
    await for (final request in _server) {
      // Anything but the exact one-time path is nobody's business.
      if (request.method != 'GET' || request.uri.path != '/${ticket.token}') {
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
        continue;
      }
      request.response
        ..statusCode = HttpStatus.ok
        ..headers.contentType = ContentType.binary
        ..headers.contentLength = _bytes.length
        ..add(_bytes);
      try {
        await request.response.close();
        if (!_sent.isCompleted) _sent.complete();
      } catch (_) {
        // The other phone walked away mid-download; stay up for a retry.
      }
    }
  }

  Future<void> stop() async {
    if (_closed) return;
    _closed = true;
    await _server.close(force: true);
  }
}

/// Fetches the sealed backup the other phone is serving.
Future<Uint8List> fetchHandoff(
  HandoffTicket ticket, {
  Duration timeout = const Duration(seconds: 30),
  HttpClient? client,
}) async {
  final http = client ?? HttpClient();
  http.connectionTimeout = const Duration(seconds: 8);
  try {
    final request = await http.getUrl(ticket.uri).timeout(timeout);
    final response = await request.close().timeout(timeout);
    if (response.statusCode != HttpStatus.ok) {
      throw const HandoffException(HandoffProblem.refused);
    }
    final builder = BytesBuilder(copy: false);
    await for (final chunk in response.timeout(timeout)) {
      builder.add(chunk);
    }
    final bytes = builder.takeBytes();
    if (bytes.isEmpty) {
      throw const HandoffException(HandoffProblem.refused);
    }
    return bytes;
  } on HandoffException {
    rethrow;
  } catch (_) {
    throw const HandoffException(HandoffProblem.unreachable);
  } finally {
    if (client == null) http.close(force: true);
  }
}

/// A short random string for a one-time URL path.
String randomToken([int bytes = 9]) => base64Url
    .encode(SecretKeyData.random(length: bytes).bytes)
    .replaceAll('=', '');

/// The key the backup is sealed with for one handoff. Long enough that
/// guessing it is hopeless, and it never outlives the transfer.
String handoffKey() => base64Url
    .encode(SecretKeyData.random(length: 24).bytes)
    .replaceAll('=', '');
