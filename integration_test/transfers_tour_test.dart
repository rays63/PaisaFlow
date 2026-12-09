import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:paisa_flow/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Walks a month where a third of what left the account only moved to
/// another one, so a host script can screenshot it both ways.
const _theme = String.fromEnvironment('THEME', defaultValue: 'light');
const _lang = String.fromEnvironment('LANG', defaultValue: 'en');

const _ne = _lang == 'ne';
const _setting = _ne
    ? 'ट्रान्सफरलाई खर्च गन्ने'
    : 'Count transfers as spending';
const _countIt = _ne ? 'खर्च भएको पैसा — गन्नुहोस्' : 'Money spent — count it';
const _pace = _ne ? 'गति' : 'Pace';

var _next = 0;

Map<String, Object?> _row(
  String title,
  double amount,
  int day, {
  String category = 'Food',
  String type = 'cashOut',
}) => {
  'id': 'txn_${_next++}',
  'bookId': 'nic',
  'title': title,
  'amount': amount,
  'type': type,
  'occurredAt': '2026-12-${day.toString().padLeft(2, '0')}T11:00:00.000',
  'createdAt': '2026-12-01T09:00:00.000',
  'updatedAt': '2026-12-01T09:00:00.000',
  'category': category,
  'paymentMode': 'QR',
  'notes': '',
  'importSource': 'NIC Asia',
};

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('transfers in and out of spending ($_lang, $_theme)', (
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
          _row('Salary', 68000, 1, category: 'Salary', type: 'cashIn'),
          _row('House rent', 18000, 1, category: 'Rent'),
          _row('QR · Bhatbhateni', 6200, 2, category: 'Groceries'),
          _row('NEA bill', 1850, 2, category: 'Utilities'),
          _row('QR · Baithak', 240, 3, category: 'Chiya'),
          // Money that only went to another of the user's accounts: a
          // statement shows this side and no other.
          _row('IPS · Raymond Maharjan', 9000, 1, category: 'Transfer'),
          _row('Fonepay · RA', 4500, 2, category: 'Transfer'),
          _row('LoadeSewa/338133393', 2000, 3, category: 'Transfer'),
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

    Future<void> toTop() async {
      for (var i = 0; i < 16; i++) {
        await tester.drag(page().first, const Offset(0, 500));
        await tester.pumpAndSettle();
      }
    }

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

    // Every tab stays in the tree behind an IndexedStack, so a tab's word
    // is on the screen twice. Its icon is not.
    Future<void> toInsights() async {
      await tester.tap(find.byIcon(LucideIcons.chartPie));
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(const PaisaFlowBootstrap());
    await tester.pumpAndSettle();

    await toInsights();
    await shot('flow_left_out');
    // The note at the foot of the page says what is left out.
    for (var i = 0; i < 14; i++) {
      await tester.drag(page().first, const Offset(0, -400));
      await tester.pumpAndSettle();
    }
    await shot('note_left_out');
    await toTop();
    await tap(find.text(_pace));
    await shot('pace_left_out');

    // Now say they are spending after all. The house is the nav bar's,
    // not the Rent category's in the chart behind it.
    await tester.tap(find.byIcon(LucideIcons.house).last);
    await tester.pumpAndSettle();
    await tap(find.text('AS'));
    await tap(find.text(_setting));
    await shot('setting');
    await tap(find.text(_countIt));
    await shot('setting_counted');

    await toTop();
    await tap(find.byIcon(LucideIcons.arrowLeft));
    await toInsights();
    await shot('flow_counted');
  });
}
