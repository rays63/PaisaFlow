import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_flow/data/app_store.dart';
import 'package:paisa_flow/data/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

var _next = 0;

Map<String, Object?> _row(
  String title,
  double amount,
  String on, {
  String book = 'nic',
  String type = 'cashOut',
  String category = 'Food',
}) => {
  'id': 'txn_${_next++}',
  'bookId': book,
  'title': title,
  'amount': amount,
  'type': type,
  'occurredAt': '${on}T11:00:00.000',
  'createdAt': '${on}T11:00:00.000',
  'updatedAt': '${on}T11:00:00.000',
  'category': category,
  'paymentMode': '',
  'notes': '',
};

Map<String, Object?> _book(String id, String name, String type) => {
  'id': id,
  'name': name,
  'createdAt': '2026-01-01T00:00:00.000',
  'updatedAt': '2026-01-01T00:00:00.000',
  'currency': 'NPR',
  'type': type,
};

Future<AppStore> _store({
  List<Map<String, Object?>>? books,
  List<Map<String, Object?>> rows = const [],
  List<Map<String, Object?>> recurring = const [],
}) async {
  SharedPreferences.setMockInitialValues({
    'hissabkitab_data_v1': jsonEncode({
      'onboarded': true,
      'defaultCurrency': 'NPR',
      'books': books ?? [_book('nic', 'NIC Asia', 'bank')],
      'transactions': rows,
      'recurring': recurring,
    }),
  });
  final store = AppStore();
  await store.load();
  return store;
}

final _today = DateTime(2026, 12, 13, 10);

void main() {
  setUp(() => transfersCountAsSpending = false);

  group('what is actually free', () {
    test('the balance, less what is promised, over the days left', () async {
      final store = await _store(
        rows: [
          _row(
            'Salary',
            68000,
            '2026-12-01',
            type: 'cashIn',
            category: 'Salary',
          ),
          _row('Rent', 18000, '2026-12-01', category: 'Rent'),
          _row('Groceries', 6000, '2026-12-05', category: 'Groceries'),
        ],
      );
      final a = store.allowance(now: _today);
      expect(a.available, 44000);
      expect(a.committed, 0);
      expect(a.free, 44000);
      // 13 December, month ends 1 January: 19 days including today.
      expect(a.daysLeft, 19);
      expect(a.perDay, 2315, reason: 'whole rupees, rounded down');
      expect(a.short, isFalse);
      expect(a.income, 68000);
      expect(a.spent, 24000);
      expect(a.daysGone, 13);
      expect(a.spentPerDaySoFar, 1846);
    });

    test('savings and investments are not spending money', () async {
      final store = await _store(
        books: [
          _book('nic', 'NIC Asia', 'bank'),
          _book('pot', 'Savings pot', 'savings'),
          _book('shares', 'Shares', 'investment'),
          _book('visa', 'Visa card', 'card'),
        ],
        rows: [
          _row('Opening', 20000, '2026-12-01', type: 'cashIn'),
          _row('Opening', 500000, '2026-12-01', book: 'pot', type: 'cashIn'),
          _row('Opening', 300000, '2026-12-01', book: 'shares', type: 'cashIn'),
          _row('Card spend', 4000, '2026-12-02', book: 'visa'),
        ],
      );
      final a = store.allowance(now: _today);
      expect(a.accounts, 1, reason: 'only the bank can be spent from');
      expect(a.available, 20000);
    });

    test('a commitment still to be paid is taken off', () async {
      final store = await _store(
        rows: [_row('Opening', 30000, '2026-12-01', type: 'cashIn')],
        recurring: [
          {
            'id': 'r1',
            'repeat': 'monthly',
            'nextDue': '2026-12-20T10:00:00.000',
            'title': 'House rent',
            'type': 'cashOut',
            'amount': 18000,
            'category': 'Rent',
            'paymentMode': '',
            'bookId': 'nic',
          },
        ],
      );
      final a = store.allowance(now: _today);
      expect(a.committed, 18000);
      expect(a.free, 12000);
      expect(a.lines.single.label, 'House rent');
      expect(a.lines.single.amount, -18000);
    });

    test('a commitment already paid is not taken off twice', () async {
      final store = await _store(
        rows: [
          _row('Opening', 30000, '2026-12-01', type: 'cashIn'),
          _row('House rent', 18000, '2026-12-05', category: 'Rent'),
        ],
        recurring: [
          {
            'id': 'r1',
            'repeat': 'monthly',
            'nextDue': '2027-01-05T10:00:00.000',
            'title': 'House rent',
            'type': 'cashOut',
            'amount': 18000,
            'category': 'Rent',
            'paymentMode': '',
            'bookId': 'nic',
          },
        ],
      );
      final a = store.allowance(now: _today);
      expect(a.committed, 0);
      expect(a.free, 12000);
      expect(a.lines, isEmpty);
    });

    test(
      'owing more than you hold says so rather than a daily figure',
      () async {
        final store = await _store(
          rows: [_row('Opening', 5000, '2026-12-01', type: 'cashIn')],
          recurring: [
            {
              'id': 'r1',
              'repeat': 'monthly',
              'nextDue': '2026-12-20T10:00:00.000',
              'title': 'House rent',
              'type': 'cashOut',
              'amount': 18000,
              'category': 'Rent',
              'paymentMode': '',
              'bookId': 'nic',
            },
          ],
        );
        final a = store.allowance(now: _today);
        expect(a.short, isTrue);
        expect(a.free, -13000);
        expect(a.perDay, 0, reason: 'there is no safe daily figure');
      },
    );

    test('money moved is neither earned nor spent', () async {
      final store = await _store(
        rows: [
          _row('Opening', 30000, '2026-12-01', type: 'cashIn'),
          _row('IPS to self', 9000, '2026-12-04', category: 'Transfer'),
        ],
      );
      final a = store.allowance(now: _today);
      expect(a.spent, 0);
      // It still left the account, so there is less to spend.
      expect(a.available, 21000);
    });

    test('with no spending account there is nothing to say', () async {
      final store = await _store(
        books: [_book('pot', 'Savings pot', 'savings')],
      );
      expect(store.allowance(now: _today).isEmpty, isTrue);
    });

    test('the last day of the month does not divide by zero', () async {
      final store = await _store(
        rows: [_row('Opening', 3100, '2026-12-01', type: 'cashIn')],
      );
      final a = store.allowance(now: DateTime(2026, 12, 31, 20));
      expect(a.daysLeft, 1);
      expect(a.perDay, 3100);
    });
  });

  test('a month start day of its own moves the window', () async {
    final store = await _store(
      rows: [_row('Opening', 30000, '2026-11-20', type: 'cashIn')],
    );
    await store.setMonthStartDay(15);
    final a = store.allowance(now: _today);
    expect(a.from, DateTime(2026, 11, 15));
    expect(a.until, DateTime(2026, 12, 15));
    expect(a.daysLeft, 2, reason: '13 and 14 December');
  });
}
