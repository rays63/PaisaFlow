import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:paisa_flow/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Walks the same month twice: once read in Gregorian, once in Bikram
/// Sambat, so a host script can screenshot both.
const _theme = String.fromEnvironment('THEME', defaultValue: 'light');
const _lang = String.fromEnvironment('LANG', defaultValue: 'en');

const _ne = _lang == 'ne';
const _setting = _ne ? 'पात्रो' : 'Calendar';
const _bs = _ne ? 'विक्रम सम्वत्' : 'Bikram Sambat';
const _pace = _ne ? 'गति' : 'Pace';

var _next = 0;

Map<String, Object?> _row(
  String title,
  double amount,
  String on, {
  String category = 'Food',
  String type = 'cashOut',
}) => {
  'id': 'txn_${_next++}',
  'bookId': 'nic',
  'title': title,
  'amount': amount,
  'type': type,
  'occurredAt': '${on}T11:00:00.000',
  'createdAt': '${on}T09:00:00.000',
  'updatedAt': '${on}T09:00:00.000',
  'category': category,
  'paymentMode': 'QR',
  'notes': '',
  'importSource': 'NIC Asia',
};

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a month read in both calendars ($_lang, $_theme)', (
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
        // Mangsir 2083 runs 17 November to 15 December, so these rows sit
        // in one Gregorian month but two Bikram Sambat ones.
        'transactions': [
          _row(
            'Salary',
            68000,
            '2026-12-01',
            category: 'Salary',
            type: 'cashIn',
          ),
          _row('House rent', 18000, '2026-12-01', category: 'Rent'),
          _row('QR · Bhatbhateni', 6200, '2026-12-02', category: 'Groceries'),
          _row('NEA bill', 1850, '2026-12-03', category: 'Utilities'),
          _row('QR · Baithak', 240, '2026-12-04', category: 'Chiya'),
          _row('Dashain shopping', 9400, '2026-11-20', category: 'Shopping'),
          _row('QR · Civil Mall', 3100, '2026-12-20', category: 'Shopping'),
          _row('Petrol', 2200, '2026-12-22', category: 'Vehicle'),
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

    Future<void> toInsights() async {
      await tester.tap(find.byIcon(LucideIcons.chartPie));
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(const PaisaFlowBootstrap());
    await tester.pumpAndSettle();

    await shot('home_gregorian');
    await toInsights();
    await shot('flow_gregorian');
    await tap(find.text(_pace));
    await shot('pace_gregorian');

    // Switch the calendar.
    await tester.tap(find.byIcon(LucideIcons.house).last);
    await tester.pumpAndSettle();
    await tap(find.text('AS'));
    await tap(find.text(_setting));
    await shot('setting');
    await tap(find.text(_bs));
    await shot('setting_bs');

    await toTop();
    await tap(find.byIcon(LucideIcons.arrowLeft));
    await shot('home_bs');
    await toInsights();
    await shot('flow_bs');
    await tap(find.text(_pace));
    await shot('pace_bs');
  });
}
