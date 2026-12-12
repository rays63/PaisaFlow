import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:paisa_flow/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mid-month, with rent still to pay: what is actually free, and the
/// subtraction behind it.
const _theme = String.fromEnvironment('THEME', defaultValue: 'light');
const _lang = String.fromEnvironment('LANG', defaultValue: 'en');

const _ne = _lang == 'ne';
const _safe = _ne ? 'खर्च गर्न मिल्ने' : 'Safe to spend';

var _next = 0;

Map<String, Object?> _row(
  String title,
  double amount,
  int day, {
  String type = 'cashOut',
  String category = 'Food',
  String book = 'nic',
}) => {
  'id': 'txn_${_next++}',
  'bookId': book,
  'title': title,
  'amount': amount,
  'type': type,
  'occurredAt': '2026-12-${day.toString().padLeft(2, '0')}T11:00:00.000',
  'createdAt': '2026-12-01T09:00:00.000',
  'updatedAt': '2026-12-01T09:00:00.000',
  'category': category,
  'paymentMode': 'QR',
  'notes': '',
};

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('what is free to spend ($_lang, $_theme)', (tester) async {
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
          {
            'id': 'pot',
            'name': 'Savings pot',
            'createdAt': '2026-01-01T00:00:00.000',
            'updatedAt': '2026-12-01T00:00:00.000',
            'currency': 'NPR',
            'type': 'savings',
          },
        ],
        'transactions': [
          _row('Salary', 68000, 1, type: 'cashIn', category: 'Salary'),
          _row('Set aside', 200000, 1, type: 'cashIn', book: 'pot'),
          _row('QR · Bhatbhateni', 6200, 2, category: 'Groceries'),
          _row('NEA bill', 1850, 3, category: 'Utilities'),
          _row('QR · Baithak', 240, 3, category: 'Chiya'),
        ],
        // Rent is still to come this month.
        'recurring': [
          {
            'id': 'r1',
            'repeat': 'monthly',
            'nextDue': '2026-12-25T10:00:00.000',
            'title': 'House rent',
            'type': 'cashOut',
            'amount': 18000,
            'category': 'Rent',
            'paymentMode': '',
            'bookId': 'nic',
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

    await tester.pumpWidget(const PaisaFlowBootstrap());
    await tester.pumpAndSettle();
    await shot('home');

    await tester.tap(find.text(_safe).first);
    await tester.pumpAndSettle();
    await shot('working');
  });
}
