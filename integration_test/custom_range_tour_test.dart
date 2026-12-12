import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:paisa_flow/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Picking a span of dates for the trend, and a day for a goal.
const _theme = String.fromEnvironment('THEME', defaultValue: 'light');
const _lang = String.fromEnvironment('LANG', defaultValue: 'en');

const _ne = _lang == 'ne';
const _trends = _ne ? 'प्रवृत्ति' : 'Trends';
const _custom = _ne ? 'आफ्नै' : 'Custom';
const _monthsBack = _ne ? 'पछिल्ला केही महिना' : 'Last few months';
const _goals = _ne ? 'लक्ष्यहरू' : 'Goals';
const _newGoal = _ne ? 'नयाँ लक्ष्य' : 'New goal';
const _pickDate = _ne ? 'मिति छान्नुहोस्' : 'Pick a date';
const _monthsUnit = _ne ? 'महिना' : 'months';
const _done = _ne ? 'भयो' : 'Done';
// Material's own picker is fully localised: Devanagari digits, and its
// own word for OK.
const _ok = _ne ? 'ठिक छ' : 'OK';
const _day20 = _ne ? '२०' : '20';

var _next = 0;

Map<String, Object?> _row(double amount, String on, {String type = 'cashOut'}) {
  return {
    'id': 'txn_${_next++}',
    'bookId': 'nic',
    'title': 'Entry $_next',
    'amount': amount,
    'type': type,
    'occurredAt': '${on}T11:00:00.000',
    'createdAt': '${on}T11:00:00.000',
    'updatedAt': '${on}T11:00:00.000',
    'category': type == 'cashIn' ? 'Salary' : 'Groceries',
    'paymentMode': 'QR',
    'notes': '',
  };
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a span of dates you choose ($_lang, $_theme)', (tester) async {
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
          for (var month = 7; month <= 12; month++) ...[
            _row(
              60000 + month * 500,
              '2026-${month.toString().padLeft(2, '0')}-01',
              type: 'cashIn',
            ),
            _row(
              4000 + month * 300,
              '2026-${month.toString().padLeft(2, '0')}-08',
            ),
            _row(
              2500 + month * 120,
              '2026-${month.toString().padLeft(2, '0')}-19',
            ),
          ],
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
      for (var i = 0; i < 16 && finder.evaluate().isEmpty; i++) {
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

    // Insights → Trends → Custom.
    await tester.tap(find.byIcon(LucideIcons.chartPie));
    await tester.pumpAndSettle();
    await tap(find.text(_trends));
    await shot('trend_preset');
    await tap(find.text(_custom));
    await shot('range_sheet');

    // Six months to start with; wind it out to nine with the plus.
    expect(find.text(_monthsBack), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byIcon(LucideIcons.plus).first);
      await tester.pumpAndSettle();
    }
    await shot('trend_nine_months');
    // And in with the minus.
    for (var i = 0; i < 6; i++) {
      await tester.tap(find.byIcon(LucideIcons.minus).first);
      await tester.pumpAndSettle();
    }
    await shot('trend_three_months');
    // The number itself takes a typed value, for a jump a stepper can't
    // make in a reasonable number of taps.
    // The stepper's own number. "Last few months" holds the word too, so
    // this has to be the whole label and not a fragment of it.
    await tester.tap(find.text('3 $_monthsUnit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '24');
    await tester.pumpAndSettle();
    await tester.tap(find.text(_done));
    await tester.pumpAndSettle();
    await shot('trend_typed');

    // Then a goal with a day of its own.
    await tester.tap(find.byIcon(LucideIcons.house).last);
    await tester.pumpAndSettle();
    await tap(find.text(_goals));
    await tap(find.text(_newGoal));
    await shot('goal_form');
    // The same stepper sets how far out the goal is.
    for (var i = 0; i < 6; i++) {
      await tester.tap(find.byIcon(LucideIcons.plus).first);
      await tester.pumpAndSettle();
    }
    await shot('goal_months');
    await tap(find.text(_pickDate));
    await shot('goal_picker');
    await tester.tap(find.text(_day20).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(_ok));
    await tester.pumpAndSettle();
    await shot('goal_dated');
  });
}
