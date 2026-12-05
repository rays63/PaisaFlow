import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:paisa_flow/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Launches with data so the shell comes up, then holds still long enough
/// for the host to read back the shortcuts and the widget the app has
/// just registered with Android.
const _theme = String.fromEnvironment('THEME', defaultValue: 'light');
const _lang = String.fromEnvironment('LANG', defaultValue: 'en');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shortcuts and the widget ($_lang, $_theme)', (tester) async {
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
            'id': 'txn_1',
            'bookId': 'nic',
            'title': 'Salary',
            'amount': 68000,
            'type': 'cashIn',
            'occurredAt': '2026-12-01T11:00:00.000',
            'createdAt': '2026-12-01T11:00:00.000',
            'updatedAt': '2026-12-01T11:00:00.000',
            'category': 'Salary',
            'paymentMode': '',
            'notes': '',
          },
          {
            'id': 'txn_2',
            'bookId': 'nic',
            'title': 'QR · Bhatbhateni',
            'amount': 2400,
            'type': 'cashOut',
            'occurredAt': '2026-12-04T11:00:00.000',
            'createdAt': '2026-12-04T11:00:00.000',
            'updatedAt': '2026-12-04T11:00:00.000',
            'category': 'Groceries',
            'paymentMode': 'QR',
            'notes': '',
          },
        ],
      }),
      'hissabkitab_theme_mode': _theme,
      'paisaflow_language': _lang,
    });

    await tester.pumpWidget(const PaisaFlowBootstrap());
    await tester.pumpAndSettle();
    // ignore: avoid_print
    print('SHOT:${_lang}_${_theme}_home');
    // Registering shortcuts and feeding the widget are platform calls;
    // hold still while the host reads them back.
    await tester.runAsync(() => Future.delayed(const Duration(seconds: 25)));
  });
}
