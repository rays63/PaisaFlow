import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:paisa_flow/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A year of imported entries with three things quietly repeating in
/// them, found and turned into repeating entries.
const _theme = String.fromEnvironment('THEME', defaultValue: 'light');
const _lang = String.fromEnvironment('LANG', defaultValue: 'en');

const _ne = _lang == 'ne';
const _repeating = _ne ? 'दोहोरिने कारोबार' : 'Repeating entries';
const _nudge = _ne ? 'कुरा दोहोरिएका देखिन्छन्' : 'look like they repeat';
const _add = _ne ? 'थप्नुहोस्' : 'Add it';
const _notOne = _ne ? 'यो सदस्यता होइन' : 'Not a subscription';

var _next = 0;

Map<String, Object?> _row(
  String title,
  double amount,
  DateTime on, {
  String category = 'Entertainment',
}) => {
  'id': 'txn_${_next++}',
  'bookId': 'nic',
  'title': title,
  'amount': amount,
  'type': 'cashOut',
  'occurredAt': '${on.toIso8601String().substring(0, 10)}T11:00:00.000',
  'createdAt': '${on.toIso8601String().substring(0, 10)}T11:00:00.000',
  'updatedAt': '${on.toIso8601String().substring(0, 10)}T11:00:00.000',
  'category': category,
  'paymentMode': 'Card',
  'notes': '',
  'importSource': 'NIC Asia',
};

List<Map<String, Object?>> _monthly(
  String title,
  double amount,
  int times,
  int day, {
  String category = 'Entertainment',
}) => [
  for (var back = times - 1; back >= 0; back--)
    _row(title, amount, DateTime(2026, 12 - back, day), category: category),
];

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('what repeats, found on its own ($_lang, $_theme)', (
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
          ..._monthly('Netflix', 500, 6, 3),
          ..._monthly('Worldlink internet', 1699, 6, 8, category: 'Utilities'),
          ..._monthly('Gym membership', 2500, 5, 15, category: 'Health'),
          // Noise: the same shop, wildly different amounts.
          _row(
            'Bhatbhateni',
            2400,
            DateTime(2026, 10, 4),
            category: 'Groceries',
          ),
          _row(
            'Bhatbhateni',
            6100,
            DateTime(2026, 11, 4),
            category: 'Groceries',
          ),
          _row(
            'Bhatbhateni',
            980,
            DateTime(2026, 12, 4),
            category: 'Groceries',
          ),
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
    await tap(find.text(_repeating));
    await shot('nudge');

    await tap(find.textContaining(_nudge));
    await shot('found');

    // Take the first one on, wave the last one away.
    await tap(find.text(_add).first);
    await shot('adopted');
    await tap(find.text(_notOne).last);
    await shot('dismissed');
  });
}
