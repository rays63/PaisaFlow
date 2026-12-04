import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:paisa_flow/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lends Ram some money, takes part of it back, and walks what that does
/// to Home, the Split tab and the ledger.
const _theme = String.fromEnvironment('THEME', defaultValue: 'light');
const _lang = String.fromEnvironment('LANG', defaultValue: 'en');

const _ne = _lang == 'ne';

const _new = _ne ? 'सापटी थप्नुहोस्' : 'Lend or borrow';
const _save = _ne ? 'सुरक्षित गर्नुहोस्' : 'Save';
const _repay = _ne ? 'फिर्ता आएको लेख्नुहोस्' : 'Record a repayment';
const _noBook = _ne
    ? 'खातामा रेकर्ड नगर्नुहोस्'
    : 'Don\u2019t record in an account';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('lending money and getting some back ($_lang, $_theme)', (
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
        'friends': [
          {'id': 'f_ram', 'name': 'Ram Thapa', 'color': 0xFFE39A2E},
          {'id': 'f_sita', 'name': 'Sita Gurung', 'color': 0xFF8B5CF6},
        ],
        // One already overdue, so Home has something to say.
        'loans': [
          {
            'id': 'loan_old',
            'friendId': 'f_sita',
            'direction': 'lent',
            'amount': 12000,
            'currency': 'NPR',
            'at': '2026-09-02T10:00:00.000',
            'dueOn': '2026-11-01T00:00:00.000',
            'note': 'Hospital bill',
            'payments': [
              {'id': 'r1', 'amount': 4000, 'at': '2026-10-05T10:00:00.000'},
            ],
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

    // Home says a loan is overdue; tapping it lands on Lending.
    await shot('home_overdue');
    await tap(find.textContaining(_ne ? 'ढिलो' : 'overdue'));
    await shot('lending_list');

    // Lend Ram some money.
    await tap(find.text(_new));
    await shot('form_empty');
    await tester.enterText(find.byType(TextField).first, '5000');
    await tester.pumpAndSettle();
    await tap(find.text('Ram Thapa'));
    await shot('form_filled');
    await tap(find.text(_save));
    await shot('record_sheet');
    await tap(find.textContaining('NIC Asia').last);
    await shot('lending_after');

    // Open it and take Rs 2,000 back.
    await tap(find.textContaining('Ram Thapa').first);
    await shot('loan_detail');
    await tap(find.text(_repay));
    await tester.enterText(find.byType(TextField).first, '2000');
    await tester.pumpAndSettle();
    await shot('repay_sheet');
    await tap(find.text(_repay).last);
    await shot('repay_record');
    await tap(find.text(_noBook));
    await shot('loan_after_repayment');
  });
}
