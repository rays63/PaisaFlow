import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:paisa_flow/data/receipts.dart';
import 'package:paisa_flow/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Walks an entry that carries receipt photos, so a host script can
/// screenshot the strip, the viewer and the form. The photos are drawn
/// here rather than picked, since a test can't drive the phone's camera.
const _theme = String.fromEnvironment('THEME', defaultValue: 'light');
const _lang = String.fromEnvironment('LANG', defaultValue: 'en');

/// A stand-in for a photographed bill: a slip of paper with some lines of
/// writing on it, drawn and encoded as a real PNG.
Future<Uint8List> _slip(String heading, Color ink) async {
  const width = 700.0, height = 1000.0;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, width, height),
    Paint()..color = const Color(0xFFFDFBF5),
  );
  final title = TextPainter(
    text: TextSpan(
      text: heading,
      style: TextStyle(color: ink, fontSize: 54, fontWeight: FontWeight.w900),
    ),
    textDirection: TextDirection.ltr,
  )..layout(maxWidth: width - 80);
  title.paint(canvas, const Offset(40, 60));
  final line = Paint()
    ..color = const Color(0xFF9AA4AA)
    ..strokeWidth = 7;
  for (var i = 0; i < 14; i++) {
    final y = 190.0 + i * 52;
    canvas.drawLine(
      Offset(40, y),
      Offset(width - (i.isEven ? 120 : 220), y),
      line,
    );
  }
  canvas.drawRect(
    Rect.fromLTWH(40, height - 150, width - 80, 90),
    Paint()..color = ink.withValues(alpha: .12),
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(width.toInt(), height.toInt());
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('an entry with receipts ($_lang, $_theme)', (tester) async {
    // Written before the app starts, the way a picked photo would have
    // been on an earlier run.
    final photos = [
      await Receipts.add(await _slip('BHATBHATENI', const Color(0xFF0F7A4A))),
      await Receipts.add(await _slip('NANGLO', const Color(0xFFB8860B))),
    ];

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
          {
            'id': 'txn_receipt',
            'bookId': 'nic',
            'title': 'QR · Bhatbhateni',
            'amount': 4820.0,
            'type': 'cashOut',
            'occurredAt': '2026-12-02T18:10:00.000',
            'createdAt': '2026-12-02T18:10:00.000',
            'updatedAt': '2026-12-02T18:10:00.000',
            'category': 'Groceries',
            'paymentMode': 'QR',
            'notes': 'Monthly shop',
            'importSource': '',
            'photos': photos,
          },
          {
            'id': 'txn_plain',
            'bookId': 'nic',
            'title': 'QR · Baithak',
            'amount': 90.0,
            'type': 'cashOut',
            'occurredAt': '2026-12-03T09:10:00.000',
            'createdAt': '2026-12-03T09:10:00.000',
            'updatedAt': '2026-12-03T09:10:00.000',
            'category': 'Chiya',
            'paymentMode': 'QR',
            'notes': '',
            'importSource': 'NIC Asia',
          },
        ],
      }),
      'hissabkitab_theme_mode': _theme,
      'paisaflow_language': _lang,
    });

    Future<void> shot(String name) async {
      await tester.pumpAndSettle();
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
      for (var i = 0; i < 12 && finder.evaluate().isEmpty; i++) {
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

    await tap(find.text('QR · Bhatbhateni'));
    await shot('entry_detail');

    // The strip's first thumbnail opens the viewer.
    await tap(find.byType(Image).first);
    await shot('viewer');
    await tap(find.byIcon(LucideIcons.x));

    // Reaching the thumbnails scrolled the page down, and a page scrolled
    // down leaves its header off the tree.
    for (var i = 0; i < 6; i++) {
      await tester.drag(page().first, const Offset(0, 400));
      await tester.pumpAndSettle();
    }

    // And the form, where a photo is added or taken off.
    await tap(find.byIcon(LucideIcons.pencil));
    await shot('form');

    await tap(find.byIcon(LucideIcons.plus));
    await shot('picker');

    // The phone's own gallery, which only a person can finish: the host
    // screenshots it and presses back, and the picker hands back null.
    // That round trip is the proof the plugin is really wired up.
    if (const bool.fromEnvironment('PICK')) {
      // ignore: avoid_print
      print('SHOT:${_lang}_${_theme}_system');
      late final XFile? picked;
      await tester.runAsync(() async {
        picked = await ImagePicker().pickImage(source: ImageSource.gallery);
      });
      expect(picked, isNull);
      await tester.pumpAndSettle();
      await shot('after_pick');
    }
  });
}
