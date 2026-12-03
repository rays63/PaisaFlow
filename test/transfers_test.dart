import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_flow/data/app_store.dart';
import 'package:paisa_flow/data/insights.dart';
import 'package:paisa_flow/data/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

var _next = 0;

Map<String, Object?> _row(
  String title,
  double amount,
  int day, {
  String category = 'Food',
  String type = 'cashOut',
  String? transferId,
}) => {
  'id': 'txn_${_next++}',
  'bookId': 'nic',
  'title': title,
  'amount': amount,
  'type': type,
  'occurredAt': '2026-11-${day.toString().padLeft(2, '0')}T11:00:00.000',
  'createdAt': '2026-11-01T09:00:00.000',
  'updatedAt': '2026-11-01T09:00:00.000',
  'category': category,
  'paymentMode': '',
  'notes': '',
  'importSource': 'NIC Asia',
  'transferId': ?transferId,
};

/// A month with Rs 1,000 really spent and Rs 9,000 moved to another
/// account, the way a statement leaves it: named, not paired.
List<Map<String, Object?>> get _month => [
  _row('Salary', 50000, 1, category: 'Salary', type: 'cashIn'),
  _row('QR · Baithak', 1000, 3, category: 'Chiya'),
  _row('IPS · Raymond Maharjan', 9000, 5, category: 'Transfer'),
];

Future<AppStore> _store({
  bool transfersAsSpending = false,
  List<Map<String, Object?>>? rows,
}) async {
  SharedPreferences.setMockInitialValues({
    'hissabkitab_data_v1': jsonEncode({
      'onboarded': true,
      'defaultCurrency': 'NPR',
      'transfersAsSpending': transfersAsSpending,
      'books': [
        {
          'id': 'nic',
          'name': 'NIC Asia',
          'createdAt': '2026-01-01T00:00:00.000',
          'updatedAt': '2026-01-01T00:00:00.000',
          'currency': 'NPR',
          'type': 'bank',
        },
      ],
      'transactions': rows ?? _month,
    }),
  });
  final store = AppStore();
  await store.load();
  return store;
}

double _spending(AppStore store) => Insights(
  store.transactions,
).flow(DateTime(2026, 11)).spending.fold(0.0, (sum, b) => sum + b.amount);

void main() {
  setUp(() {
    // The rule is one value for the whole app; a test that changes it
    // must not decide the next one.
    transfersCountAsSpending = false;
  });

  test('a row filed as Transfer is money moved, not spent', () async {
    final store = await _store();
    expect(store.transfersAsSpending, isFalse);
    expect(_spending(store), 1000);
    final categories = Insights(
      store.transactions,
    ).flow(DateTime(2026, 11)).spending.map((b) => b.name);
    expect(categories, ['Chiya']);
  });

  test('counted, it is spending again', () async {
    final store = await _store(transfersAsSpending: true);
    expect(_spending(store), 10000);
  });

  test('the setting can be changed and sticks', () async {
    final store = await _store();
    await store.setTransfersAsSpending(true);
    expect(_spending(store), 10000);

    final again = AppStore();
    await again.load();
    expect(again.transfersAsSpending, isTrue);
    expect(_spending(again), 10000);

    await again.setTransfersAsSpending(false);
    expect(_spending(again), 1000);
  });

  test('the money still left the account', () async {
    final store = await _store();
    // Left out of spending, but the balance knows it is gone.
    expect(store.balanceFor('nic'), 50000 - 1000 - 9000);
    expect(store.transactions.length, 3);
  });

  test('budgets leave it out, and count it when asked to', () async {
    final store = await _store();
    expect(store.budgetSpent('currency:NPR', null, DateTime(2026, 11)), 1000);
    await store.setTransfersAsSpending(true);
    expect(store.budgetSpent('currency:NPR', null, DateTime(2026, 11)), 10000);
  });

  test('the recap leaves it out', () async {
    final store = await _store();
    final recap = store.monthRecap(DateTime(2026, 11), now: DateTime(2026, 12));
    expect(recap.spending, 1000);
    expect(recap.movers.map((m) => m.category), ['Chiya']);
  });

  test('day by day, pace counts only what was spent', () async {
    final store = await _store();
    final pace = Insights(
      store.transactions,
      now: DateTime(2026, 12),
    ).pace(DateTime(2026, 11));
    expect(pace.thisMonth.last, 1000);
  });

  test('a paired transfer leg is left out whatever the setting', () async {
    final rows = [
      _row('Salary', 50000, 1, category: 'Salary', type: 'cashIn'),
      _row('Moved', 9000, 5, category: 'Transfer', transferId: 'xfer_1'),
    ];
    for (final counted in [false, true]) {
      final store = await _store(transfersAsSpending: counted, rows: rows);
      expect(_spending(store), 0, reason: 'counted: $counted');
    }
  });

  test('a row the user re-filed is spending again', () async {
    final store = await _store();
    final moved = store.transactions.firstWhere(
      (e) => e.category == 'Transfer',
    );
    await store.saveTransaction(moved.copyWith(category: 'Rent'));
    expect(_spending(store), 10000);
  });
}
