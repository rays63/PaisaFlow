import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:paisa_flow/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Walks the month in review over four months of seeded entries, so a host
/// script can screenshot it. Run with `-d <device>`; see tour.sh.
const _theme = String.fromEnvironment('THEME', defaultValue: 'light');
const _lang = String.fromEnvironment('LANG', defaultValue: 'en');

const _ne = _lang == 'ne';
const _open = _ne ? 'महिनाको समीक्षा' : 'Month in review';

var _next = 0;

Map<String, Object?> _entry(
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
  'paymentMode': 'QR',
  'notes': '',
  'importSource': '',
};

/// Three months that look like each other, so November's spike, its quiet
/// category and its new shop all stand out against them.
List<Map<String, Object?>> _ordinary(int month) => [
  _entry('Salary', 68000, month, 1, category: 'Salary', type: 'cashIn'),
  _entry('QR · Bhatbhateni', 6200, month, 5, category: 'Groceries'),
  _entry('QR · Baithak', 120, month, 7, category: 'Chiya'),
  _entry('QR · Baithak', 90, month, 14, category: 'Chiya'),
  _entry('Ncell top up', 500, month, 9, category: 'Cellular topup'),
  _entry('NEA bill', 1850, month, 11, category: 'Utilities'),
  _entry('House rent', 18000, month, 2, category: 'Rent'),
  _entry('Pathao', 2100, month, 16, category: 'Transport'),
  _entry('Netflix', 500, month, 3, category: 'Entertainment'),
  _entry('Gym', 1500, month, 5, category: 'Health'),
];

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the month in review ($_lang, $_theme)', (tester) async {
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
        'transactions':
            [
              for (final month in [8, 9, 10]) ..._ordinary(month),
              // November: the same shape, then the things worth saying.
              ..._ordinary(11),
              // Groceries well past their budget.
              _entry('QR · Bhatbhateni', 5400, 11, 21, category: 'Groceries'),
              // Travel at four times its usual — Pokhara happened.
              _entry('Pokhara hotel', 12500, 11, 18, category: 'Travel'),
              _entry('Bus to Pokhara', 1600, 11, 17, category: 'Travel'),
              // A shop never paid before.
              _entry('QR · Nanglo Bakery', 2450, 11, 22, category: 'Food'),
              _entry('QR · Nanglo Bakery', 980, 11, 26, category: 'Food'),
              // Chiya, often.
              for (final day in [8, 10, 12, 19, 23, 27])
                _entry('QR · Baithak', 80, 11, day, category: 'Chiya'),
              // The gym was not paid in November: it stays in the missed list.
              // December, so the month arrows have somewhere to go.
              _entry(
                'Salary',
                68000,
                12,
                1,
                category: 'Salary',
                type: 'cashIn',
              ),
              _entry('QR · Baithak', 90, 12, 2, category: 'Chiya'),
            ]..removeWhere(
              (e) =>
                  e['occurredAt'] == '2026-11-05T11:20:00.000' &&
                  e['title'] == 'Gym',
            ),
        'budgets': [
          {
            'id': 'b_groceries',
            'scope': 'currency:NPR',
            'category': 'Groceries',
            'amount': 8000.0,
          },
        ],
        'recurring': [
          {
            'id': 'r_netflix',
            'bookId': 'nic',
            'title': 'Netflix',
            'amount': 500.0,
            'type': 'cashOut',
            'category': 'Entertainment',
            'paymentMode': '',
            'notes': '',
            'repeat': 'monthly',
            'nextDue': '2027-01-03T00:00:00.000',
            'startDate': '2026-03-03T00:00:00.000',
          },
          {
            'id': 'r_gym',
            'bookId': 'nic',
            'title': 'Gym',
            'amount': 1500.0,
            'type': 'cashOut',
            'category': 'Health',
            'paymentMode': '',
            'notes': '',
            'repeat': 'monthly',
            'nextDue': '2027-01-05T00:00:00.000',
            'startDate': '2026-03-05T00:00:00.000',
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

    // Every tab stays in the tree behind an IndexedStack, so the word
    // "Insights" is on the screen twice. The bar's own icon is not.
    await tester.tap(find.byIcon(LucideIcons.chartPie));
    await tester.pumpAndSettle();
    await shot('insights_card');

    await tap(find.text(_open));
    await shot('recap_december');

    // Back a month, to one that ran its course.
    await tap(find.byTooltip(_ne ? 'अघिल्लो महिना' : 'Previous month'));
    await shot('recap_top');

    for (final name in ['where', 'places_days', 'noticed', 'commitments']) {
      await tester.drag(page().first, const Offset(0, -520));
      await shot(name);
    }
  });
}
