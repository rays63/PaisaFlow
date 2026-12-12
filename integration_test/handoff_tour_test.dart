import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:paisa_flow/data/backup.dart';
import 'package:paisa_flow/data/handoff.dart';
import 'package:paisa_flow/main.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Opens the send screen, which really does pack a backup, really does
/// start a web server on the device's Wi-Fi address, and really does draw
/// the code the other phone would scan.
const _theme = String.fromEnvironment('THEME', defaultValue: 'light');
const _lang = String.fromEnvironment('LANG', defaultValue: 'en');

const _ne = _lang == 'ne';
const _backup = _ne ? 'ब्याकअप र रिस्टोर' : 'Backup & restore';
const _send = _ne ? 'नयाँ फोनमा पठाउनुहोस्' : 'Send to a new phone';
const _receive = _ne ? 'पुरानो फोनबाट लिनुहोस्' : 'Receive from your old phone';
const _waiting = _ne ? 'नयाँ फोनको पर्खाइमा' : 'Waiting for your new phone';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // The UI tour below can only show the code; this proves the file really
  // travels. It runs on the device, over the device's own network stack,
  // so Android's cleartext policy and the socket both have to be right.
  testWidgets('the file travels, on this phone\'s own network', (tester) async {
    await tester.runAsync(() async {
      final sealed = await BackupCodec.encode(
        {
          'books': [
            {'id': 'nic', 'name': 'NIC Asia'},
          ],
        },
        password: 'carried-in-the-qr',
        appVersion: '1.2.0',
      );
      final sender = await HandoffSender.start(
        sealed: sealed,
        key: 'carried-in-the-qr',
      );
      // ignore: avoid_print
      print('WIFI:${sender.ticket.host}:${sender.ticket.port}');
      final got = await fetchHandoff(sender.ticket);
      expect(got, sealed, reason: 'byte for byte');
      await sender.delivered;
      final data = await BackupCodec.decode(got, password: sender.ticket.key);
      expect((data['books'] as List).single['name'], 'NIC Asia');
      await sender.stop();
    });
  });

  testWidgets('moving to a new phone ($_lang, $_theme)', (tester) async {
    SharedPreferences.setMockInitialValues({
      'hissabkitab_data_v1': jsonEncode({
        'onboarded': true,
        'defaultCurrency': 'NPR',
        'profile': {'name': 'Aarav Shrestha', 'phone': '', 'email': ''},
        'books': [
          {
            'id': 'nic',
            'name': 'NIC Asia',
            'createdAt': '2026-01-01T00:00:00.000',
            'updatedAt': '2026-12-01T00:00:00.000',
            'currency': 'NPR',
            'type': 'bank',
          },
        ],
        'transactions': [
          for (var i = 1; i <= 40; i++)
            {
              'id': 'txn_$i',
              'bookId': 'nic',
              'title': 'Entry $i',
              'amount': 100.0 * i,
              'type': i.isEven ? 'cashOut' : 'cashIn',
              'occurredAt':
                  '2026-11-${((i % 28) + 1).toString().padLeft(2, '0')}'
                  'T11:00:00.000',
              'createdAt': '2026-11-01T09:00:00.000',
              'updatedAt': '2026-11-01T09:00:00.000',
              'category': 'Food',
              'paymentMode': 'QR',
              'notes': '',
            },
        ],
      }),
      'hissabkitab_theme_mode': _theme,
      'paisaflow_language': _lang,
    });

    /// [settles] false where a spinner is on screen: pumpAndSettle waits
    /// for every animation to stop, and a progress ring never does.
    Future<void> shot(String name, {bool settles = true}) async {
      if (settles) {
        await tester.pumpAndSettle();
      } else {
        await tester.pump(const Duration(milliseconds: 300));
      }
      // ignore: avoid_print
      print('SHOT:${_lang}_${_theme}_$name');
      await tester.runAsync(() => Future.delayed(const Duration(seconds: 2)));
    }

    Finder page() => find
        .byWidgetPredicate(
          (w) =>
              w is Scrollable &&
              axisDirectionToAxis(w.axisDirection) == Axis.vertical,
        )
        .hitTestable();

    Future<void> tap(Finder finder) async {
      for (var i = 0; i < 14 && finder.evaluate().isEmpty; i++) {
        await tester.drag(page().first, const Offset(0, -260));
        await tester.pumpAndSettle();
      }
      if (page().evaluate().isNotEmpty) {
        await tester.ensureVisible(finder.first);
        await tester.pumpAndSettle();
      }
      await tester.tap(finder.first);
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(const PaisaFlowBootstrap());
    await tester.pumpAndSettle();

    await tap(find.text('AS'));
    await tap(find.text(_backup));
    await shot('backup');

    // Packing a backup and binding a socket are real work off the test
    // clock, and the screen shows a spinner the whole time — so this is
    // hand-pumped rather than settled.
    await tester.ensureVisible(find.text(_send).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(_send).first);
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 400));
      await tester.runAsync(
        () => Future.delayed(const Duration(milliseconds: 400)),
      );
      if (find.byType(QrImageView).evaluate().isNotEmpty) break;
    }
    await shot('sending', settles: false);

    // A code is on screen, which means the backup was packed and the
    // server really did bind a port on this device's Wi-Fi address.
    expect(find.byType(QrImageView), findsOneWidget);
    final address =
        find
                .byWidgetPredicate(
                  (w) =>
                      w is Text &&
                      RegExp(
                        r'^\d+\.\d+\.\d+\.\d+:\d+$',
                      ).hasMatch(w.data ?? ''),
                )
                .evaluate()
                .single
                .widget
            as Text;
    // ignore: avoid_print
    print('SERVING:${address.data}');
    expect(find.textContaining(_waiting), findsOneWidget);

    await tester.tap(find.byIcon(LucideIcons.x).first);
    await tester.pumpAndSettle();

    // The camera preview is a platform view; give it real time to come up.
    await tap(find.text(_receive));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 400));
      await tester.runAsync(
        () => Future.delayed(const Duration(milliseconds: 400)),
      );
    }
    await shot('receiving', settles: false);
  });
}
