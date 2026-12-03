import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:integration_test/integration_test.dart';
import 'package:paisa_flow/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Walks the re-categorise action over a month imported the way build 5
/// left it — every row filed under one grey "Imported" — so a host script
/// can screenshot before, the preview, after, and the undo. Run with
/// `-d <device>`; see tour.sh.
const _theme = String.fromEnvironment('THEME', defaultValue: 'light');
const _lang = String.fromEnvironment('LANG', defaultValue: 'en');

/// The handful of labels the walk taps, in whichever language is running.
const _ne = _lang == 'ne';
const _home = _ne ? 'गृह' : 'Home';
const _insights = _ne ? 'विश्लेषण' : 'Insights';
const _action = _ne
    ? 'आयातको श्रेणी फेरि मिलाउनुहोस्'
    : 'Re-categorise imports';
const _apply = _ne ? 'को श्रेणी मिलाउनुहोस्' : 'Re-categorise 1';
const _undo = _ne ? 'फिर्ता लैजानुहोस्' : 'Undo it';

var _next = 0;

/// A row as it came off a NIC Asia statement before the rules knew these
/// names: a cleaned title, the bank's own wording in the notes, and the
/// one category every import used to get.
Map<String, Object?> _row(
  String title,
  double amount,
  int day, {
  String notes = '',
  String type = 'cashOut',
}) => {
  'id': 'txn_${_next++}',
  'bookId': 'nic',
  'title': title,
  'amount': amount,
  'type': type,
  'occurredAt': '2026-12-${day.toString().padLeft(2, '0')}T11:20:00.000',
  'createdAt': '2026-12-01T09:00:00.000',
  'updatedAt': '2026-12-01T09:00:00.000',
  'category': 'Imported',
  'paymentMode': 'QR',
  'notes': notes,
  'importSource': 'NIC Asia',
};

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('re-categorising an old import ($_lang, $_theme)', (
    tester,
  ) async {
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
          _row('SALARY FOR MANGSIR', 68000, 1, type: 'cashIn'),
          _row('QR · Baithak', 120, 1),
          _row('QR · Baithak', 90, 2),
          _row('QR · Baithak', 150, 3),
          _row('QR · Pancheshworstore', 480, 2),
          _row('QR · Mega Mart Nagaun', 2340, 3),
          _row('QR · Surya Chandrafarmacy', 760, 4),
          _row('QR · Shree Manakamanabakery', 220, 4),
          _row('NTC top up 9841', 500, 5),
          _row('Khanepani bill', 410, 5),
          _row('NEA bill payment', 1870, 6),
          _row('Fund transfer · chiya', 95, 6, notes: 'FT,174787537,chiya,'),
          _row('QR · Thakali Restaurant', 1250, 7),
          _row('LoadeSewa/338133393', 2000, 7),
          _row('ATM CWDR 9841', 5000, 8),
          _row('QR · Vaidya Energy PVT. L', 3100, 8),
          _row('Daraz order', 1890, 9),
          _row('IPS · Raymond Maharjan', 4500, 9),
          _row('QR · 9843692200', 300, 10),
          _row('Service charge', 113, 10),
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
      // A long settings list builds rows that are still off-screen.
      if (page().evaluate().isNotEmpty) {
        await tester.ensureVisible(finder.first);
        await tester.pumpAndSettle();
      }
      await tester.tap(finder.first);
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(const PaisaFlowBootstrap());
    await tester.pumpAndSettle();

    // One grey block: this is what the month looks like today.
    await tap(find.text(_insights).last);
    await shot('insights_before');

    // The avatar in the Home header opens Settings.
    await tap(find.text(_home).last);
    await tap(find.text('AS'));
    await shot('settings_row');

    await tap(find.text(_action));
    await shot('preview');

    // Further down: where they go, and a few of them.
    await tester.drag(page().first, const Offset(0, -420));
    await shot('preview_sample');

    await tap(find.textContaining(_apply));
    await shot('after_apply');

    // Back out until the shell's tabs are in reach again.
    // A scrolled-down page leaves its header off the tree, so come back
    // up before reaching for the arrow.
    Future<void> goBack() async {
      final back = find.byIcon(LucideIcons.arrowLeft);
      for (var i = 0; i < 8 && back.evaluate().isEmpty; i++) {
        await tester.drag(page().first, const Offset(0, 400));
        await tester.pumpAndSettle();
      }
      await tester.tap(back.first);
      await tester.pumpAndSettle();
    }

    await goBack();
    await goBack();
    await tap(find.text(_insights).last);
    await shot('insights_after');

    // And it can be put back.
    await tap(find.text(_home).last);
    await tap(find.text('AS'));
    await tap(find.text(_action));
    await shot('undo');
    await tap(find.text(_undo));
    await shot('undone');
  });
}
