import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_flow/data/backup.dart';
import 'package:paisa_flow/data/handoff.dart';

Uint8List _bytes(int length) =>
    Uint8List.fromList(List.generate(length, (i) => i % 251));

void main() {
  group('the ticket', () {
    test('what is written is what is read', () {
      const ticket = HandoffTicket(
        host: '192.168.1.14',
        port: 53217,
        token: 'abc-123',
        key: 'K3y_value',
      );
      final back = HandoffTicket.parse(ticket.code)!;
      expect(back.host, ticket.host);
      expect(back.port, ticket.port);
      expect(back.token, ticket.token);
      expect(back.key, ticket.key);
      expect(back.uri.toString(), 'http://192.168.1.14:53217/abc-123');
    });

    test('someone else\'s QR is not a handoff', () {
      for (final other in [
        'https://esewa.com.np/pay/123',
        'thisisnotacode',
        '',
        'pfmove:1|192.168.1.14|53217',
        'pfmove:9|192.168.1.14|53217|t|k',
        'pfmove:1|192.168.1.14|notaport|t|k',
        'pfmove:1||53217|t|k',
      ]) {
        expect(HandoffTicket.parse(other), isNull, reason: other);
      }
    });

    test('a key is long enough to be hopeless to guess', () {
      final keys = {for (var i = 0; i < 50; i++) handoffKey()};
      expect(keys, hasLength(50), reason: 'never the same twice');
      expect(keys.first.length, greaterThanOrEqualTo(30));
    });
  });

  group('sending and receiving', () {
    test('the file arrives byte for byte', () async {
      final payload = _bytes(200000);
      final sender = await HandoffSender.start(
        sealed: payload,
        key: 'the-key',
      );
      addTearDown(sender.stop);
      expect(sender.size, payload.length);
      expect(sender.ticket.key, 'the-key');

      final got = await fetchHandoff(
        HandoffTicket(
          // The server binds every address; the test reaches it locally.
          host: InternetAddress.loopbackIPv4.address,
          port: sender.ticket.port,
          token: sender.ticket.token,
          key: sender.ticket.key,
        ),
      );
      expect(got, payload);
      await sender.delivered;
    });

    test('a sealed backup opens with the key from the ticket', () async {
      final sealed = await BackupCodec.encode(
        {'books': [], 'transactions': []},
        password: 'carried-in-the-qr',
        appVersion: '1.2.0',
      );
      final sender = await HandoffSender.start(
        sealed: sealed,
        key: 'carried-in-the-qr',
      );
      addTearDown(sender.stop);
      final got = await fetchHandoff(
        HandoffTicket(
          host: InternetAddress.loopbackIPv4.address,
          port: sender.ticket.port,
          token: sender.ticket.token,
          key: sender.ticket.key,
        ),
      );
      final data = await BackupCodec.decode(got, password: sender.ticket.key);
      expect(data['books'], isEmpty);
      expect(BackupCodec.readInfo(got).protected, isTrue);
    });

    test('any other path gets nothing', () async {
      final sender = await HandoffSender.start(
        sealed: _bytes(64),
        key: 'k',
      );
      addTearDown(sender.stop);
      await expectLater(
        fetchHandoff(
          HandoffTicket(
            host: InternetAddress.loopbackIPv4.address,
            port: sender.ticket.port,
            token: 'guessed',
            key: 'k',
          ),
        ),
        throwsA(
          isA<HandoffException>().having(
            (e) => e.problem,
            'problem',
            HandoffProblem.refused,
          ),
        ),
      );
    });

    test('a phone that is not there says so', () async {
      // Bind and release, so the port is almost certainly free.
      final probe = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final port = probe.port;
      await probe.close();
      await expectLater(
        fetchHandoff(
          HandoffTicket(
            host: InternetAddress.loopbackIPv4.address,
            port: port,
            token: 't',
            key: 'k',
          ),
          timeout: const Duration(seconds: 3),
        ),
        throwsA(
          isA<HandoffException>().having(
            (e) => e.problem,
            'problem',
            HandoffProblem.unreachable,
          ),
        ),
      );
    });

    test('the server is gone once it is stopped', () async {
      final sender = await HandoffSender.start(sealed: _bytes(64), key: 'k');
      final ticket = HandoffTicket(
        host: InternetAddress.loopbackIPv4.address,
        port: sender.ticket.port,
        token: sender.ticket.token,
        key: 'k',
      );
      expect(await fetchHandoff(ticket), hasLength(64));
      await sender.stop();
      await expectLater(
        fetchHandoff(ticket, timeout: const Duration(seconds: 3)),
        throwsA(isA<HandoffException>()),
      );
    });

    test('stopping twice is harmless', () async {
      final sender = await HandoffSender.start(sealed: _bytes(8), key: 'k');
      await sender.stop();
      await sender.stop();
    });
  });

  test('a byte count reads the way people say it', () {
    expect(byteSize(512), '512 B');
    expect(byteSize(2048), '2.0 KB');
    expect(byteSize(1024 * 1024 * 3 ~/ 2), '1.5 MB');
    expect(byteSize(1024 * 1024 * 20), '20 MB');
  });

  test('a token is URL-safe and never repeats', () {
    final tokens = {for (var i = 0; i < 100; i++) randomToken()};
    expect(tokens, hasLength(100));
    for (final token in tokens) {
      expect(Uri.encodeComponent(token), token, reason: token);
      expect(base64Url.normalize(token), isNotEmpty);
    }
  });
}
