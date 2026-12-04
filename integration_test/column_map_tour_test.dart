import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:paisa_flow/features/import/map_columns_screen.dart';
import 'package:paisa_flow/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A statement from a bank nobody has written a parser for, mapped by
/// hand and then recognised on its own the next month.
const _theme = String.fromEnvironment('THEME', defaultValue: 'light');
const _lang = String.fromEnvironment('LANG', defaultValue: 'en');

const _ne = _lang == 'ne';
const _use = _ne ? 'यसरी फाइल पढ्नुहोस्' : 'Read the file this way';
const _balance = _ne ? 'मौज्दात' : 'Balance';
const _notUsed = _ne ? 'प्रयोग नगरिने' : 'Not used';

const _november = '''
Machhapuchchhre Bank Limited
Statement of Account for 0123456789

Txn Dt,Narration Text,Value,Running
2026-11-02,QR PAYMENT BHATBHATENI SUPERMARKET,-6200,54000
2026-11-03,SALARY CREDIT NOV 2026,68000,122000
2026-11-05,ATM WDL NAXAL BRANCH,-5000,117000
2026-11-09,FONEPAY TRANSFER TO RAMESH,-3500,113500
2026-11-14,NEA ELECTRICITY BILL,-1850,111650
''';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('teaching the importer a new bank ($_lang, $_theme)', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'hissabkitab_data_v1': jsonEncode({
        'onboarded': true,
        'defaultCurrency': 'NPR',
        'profile': {'name': 'Aarav Shrestha', 'phone': '', 'email': ''},
        'books': [
          {
            'id': 'mbl',
            'name': 'Machhapuchchhre',
            'createdAt': '2026-01-01T00:00:00.000',
            'updatedAt': '2026-12-01T00:00:00.000',
            'currency': 'NPR',
            'type': 'bank',
          },
        ],
        'transactions': <Object>[],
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

    // The file picker is a system dialog, so the screen is pushed with the
    // grid the picker would have produced. Everything from here on is the
    // real screen doing the real work.
    final rows = ImportParser.readTable(utf8.encode(_november))!;
    final context = tester.element(find.byType(Scaffold).first);
    final statement = Navigator.of(context).push<Object?>(
      MaterialPageRoute(
        builder: (_) => MapColumnsScreen(
          bookId: 'mbl',
          fileName: 'November.csv',
          rows: rows,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await shot('guessed');

    // The guess got the date, the description and the amount. Point the
    // last column at the balance too, which it left alone.
    await tap(find.text(_notUsed));
    await shot('roles');
    await tap(find.text(_balance).last);
    await shot('balance_set');

    await tester.enterText(find.byType(TextField).first, 'Machhapuchchhre');
    await tester.pumpAndSettle();
    await shot('named');

    await tap(find.text(_use));
    await shot('imported');

    final parsed = await statement;
    expect(parsed, isA<ParsedStatement>());
    expect((parsed as ParsedStatement).rows, hasLength(5));

    // Taught once: December comes in without being asked about.
    final store = AppScope.read(tester.element(find.byType(Scaffold).first));
    expect(store.columnMaps, hasLength(1));
    final december = ImportParser.readTable(
      utf8.encode(
        'Machhapuchchhre Bank Limited\n'
        'Statement of Account for 0123456789\n'
        '\n'
        'Txn Dt,Narration Text,Value,Running\n'
        '2026-12-02,SHOP,-1200,110450\n',
      ),
    )!;
    final known = store.columnMapFit(december);
    expect(known, isNotNull);
    expect(known!.name, 'Machhapuchchhre');
    // ignore: avoid_print
    print('REMEMBERED:${known.name} balance=${known.balance}');
  });
}
