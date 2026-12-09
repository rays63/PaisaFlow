import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_flow/data/app_store.dart';
import 'package:paisa_flow/data/recap.dart';
import 'package:paisa_flow/data/recap_pdf.dart';
import 'package:paisa_flow/features/insights/recap_screen.dart';
import 'package:paisa_flow/l10n/l10n.dart';
import 'package:paisa_flow/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

var _next = 0;

Map<String, Object?> _row(
  String title,
  double amount,
  int month,
  int day, {
  String category = 'Food',
  String type = 'cashOut',
}) => {
  'id': 'txn_${_next++}',
  'bookId': 'nic',
  'title': title,
  'amount': amount,
  'type': type,
  'occurredAt':
      '2026-${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}T11:20:00.000',
  'createdAt': '2026-01-01T09:00:00.000',
  'updatedAt': '2026-01-01T09:00:00.000',
  'category': category,
  'paymentMode': '',
  'notes': '',
  'importSource': '',
};

Future<MonthRecap> _recap() async {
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
      'transactions': [
        for (final month in [9, 10, 11]) ...[
          _row('Salary', 68000, month, 1, category: 'Salary', type: 'cashIn'),
          _row('House rent', 18000, month, 2, category: 'Rent'),
          _row('QR · Bhatbhateni', 6200, month, 5, category: 'Groceries'),
          _row('QR · Baithak', 120, month, 7, category: 'Chiya'),
          _row('NEA bill', 1850, month, 11, category: 'Utilities'),
        ],
        _row('Pokhara hotel', 12500, 11, 18, category: 'Travel'),
        _row('QR · Nanglo Bakery', 2450, 11, 22),
      ],
      'budgets': [
        {
          'id': 'b1',
          'scope': 'currency:NPR',
          'category': 'Groceries',
          'amount': 5000.0,
        },
      ],
    }),
  });
  final store = AppStore();
  await store.load();
  return store.monthRecap(DateTime(2026, 11), now: DateTime(2026, 12, 1));
}

Widget _app(MonthRecap recap, String language) => MaterialApp(
  locale: Locale(language),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: AppTheme.light,
  home: Scaffold(
    body: Center(
      child: RepaintBoundary(
        child: SizedBox(
          width: 390,
          child: SingleChildScrollView(
            child: RecapSheet(recap: recap, branded: true),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('the recap sheet lays out in English and Nepali', (tester) async {
    final recap = await _recap();
    for (final language in ['en', 'ne']) {
      await tester.pumpWidget(_app(recap, language));
      await tester.pumpAndSettle();
      // A layout that overflows fails the test on its own; this is the
      // sentence that has to be there either way.
      expect(find.textContaining('November'), findsWidgets);
    }
  });

  testWidgets('a sheet parked off-screen still draws, so sharing works', (
    tester,
  ) async {
    final recap = await _recap();
    final poster = GlobalKey();
    // The arrangement the recap screen uses: the page, and beside it, out
    // past the edge of the screen, the picture that gets shared.
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light,
        home: Scaffold(
          body: Stack(
            clipBehavior: Clip.none,
            children: [
              ListView(children: [RecapSheet(recap: recap)]),
              Positioned(
                left: -430,
                top: 0,
                child: RepaintBoundary(
                  key: poster,
                  child: SizedBox(
                    width: 390,
                    child: RecapSheet(recap: recap, branded: true),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    late final ui.Image image;
    await tester.runAsync(() async {
      final boundary =
          poster.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      image = await boundary.toImage(pixelRatio: 2);
    });
    late final ByteData pixels;
    await tester.runAsync(() async {
      pixels = (await image.toByteData())!;
    });
    // Wider than one screen of pixels, and not a single flat colour: the
    // sheet really was painted where nobody can see it.
    expect(image.width, 780);
    expect(image.height, greaterThan(1000));
    final colours = <int>{};
    for (var i = 0; i + 3 < pixels.lengthInBytes; i += 4000) {
      colours.add(pixels.getUint32(i));
    }
    expect(colours.length, greaterThan(3));
    image.dispose();
  });

  testWidgets('the shared picture is really drawn, and becomes a PDF', (
    tester,
  ) async {
    final recap = await _recap();
    await tester.pumpWidget(_app(recap, 'en'));
    await tester.pumpAndSettle();

    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byType(RepaintBoundary).first,
    );
    late final List<int> png;
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      png = data!.buffer.asUint8List();
    });
    // A real PNG, and big enough to be the sheet rather than a blank box.
    expect(png.take(4), [0x89, 0x50, 0x4E, 0x47]);
    expect(png.length, greaterThan(10000));

    final pdf = await recapPdf(Uint8List.fromList(png));
    expect(pdf.take(5), '%PDF-'.codeUnits);
  });
}
