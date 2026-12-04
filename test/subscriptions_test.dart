import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_flow/data/app_store.dart';
import 'package:paisa_flow/data/models.dart';
import 'package:paisa_flow/data/subscriptions.dart';
import 'package:shared_preferences/shared_preferences.dart';

var _next = 0;

LedgerTransaction _row(
  String title,
  double amount,
  DateTime on, {
  String category = 'Entertainment',
  TransactionType type = TransactionType.cashOut,
  String? transferId,
}) => LedgerTransaction(
  id: 'txn_${_next++}',
  bookId: 'nic',
  title: title,
  amount: amount,
  type: type,
  occurredAt: on,
  createdAt: on,
  updatedAt: on,
  category: category,
  paymentMode: 'Card',
  notes: '',
  goalId: null,
  runningBalance: 0,
  externalReference: '',
  statementBalance: null,
  sequence: 0,
  importSource: 'NIC Asia',
  transferId: transferId,
);

/// The same charge, once a month, [times] times, ending [endsOn].
List<LedgerTransaction> _monthly(
  String title,
  double amount,
  int times, {
  DateTime? endsOn,
  String category = 'Entertainment',
}) {
  final last = endsOn ?? DateTime(2026, 12, 3);
  return [
    for (var back = times - 1; back >= 0; back--)
      _row(
        title,
        amount,
        DateTime(last.year, last.month - back, last.day),
        category: category,
      ),
  ];
}

final _today = DateTime(2026, 12, 10);

Future<AppStore> _store(List<LedgerTransaction> rows) async {
  SharedPreferences.setMockInitialValues({
    'hissabkitab_data_v1': jsonEncode({
      'onboarded': true,
      'defaultCurrency': 'NPR',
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
      'transactions': [for (final row in rows) row.toJson()],
    }),
  });
  final store = AppStore();
  await store.load();
  return store;
}

void main() {
  setUp(() => transfersCountAsSpending = false);

  group('what counts as repeating', () {
    test('the same amount every month, five months running', () {
      final found = findSubscriptions(
        _monthly('Netflix', 500, 5),
        now: _today,
      );
      expect(found, hasLength(1));
      final netflix = found.single;
      expect(netflix.title, 'Netflix');
      expect(netflix.repeat, Repeat.monthly);
      expect(netflix.amount, 500);
      expect(netflix.times, 5);
      expect(netflix.sameEveryTime, isTrue);
      expect(netflix.monthly, 500);
      expect(netflix.yearly, 6000);
    });

    test('twice is not a rhythm', () {
      expect(findSubscriptions(_monthly('Netflix', 500, 2), now: _today),
          isEmpty);
    });

    test('three times is', () {
      expect(findSubscriptions(_monthly('Netflix', 500, 3), now: _today),
          hasLength(1));
    });

    test('a weekly one is found as weekly', () {
      final rows = [
        for (var week = 0; week < 6; week++)
          _row(
            'Chiya card top-up',
            200,
            DateTime(2026, 11, 1).add(Duration(days: week * 7)),
          ),
      ];
      final found = findSubscriptions(rows, now: _today).single;
      expect(found.repeat, Repeat.weekly);
      expect(found.nextExpected, DateTime(2026, 12, 13));
    });

    test('a yearly one is found as yearly', () {
      final rows = [
        _row('Domain renewal', 1800, DateTime(2024, 6, 12)),
        _row('Domain renewal', 1800, DateTime(2025, 6, 14)),
        _row('Domain renewal', 1800, DateTime(2026, 6, 13)),
      ];
      final found = findSubscriptions(
        rows,
        now: DateTime(2026, 12, 10),
        withinDays: 1200,
      ).single;
      expect(found.repeat, Repeat.yearly);
      expect(found.monthly, closeTo(150, 1));
    });

    test('an amount that wanders is not a subscription', () {
      final rows = [
        _row('Bhatbhateni', 2000, DateTime(2026, 10, 3)),
        _row('Bhatbhateni', 6400, DateTime(2026, 11, 3)),
        _row('Bhatbhateni', 980, DateTime(2026, 12, 3)),
      ];
      expect(findSubscriptions(rows, now: _today), isEmpty);
    });

    test('a bill that varies a little still counts, and says so', () {
      final rows = [
        _row('NEA bill', 1800, DateTime(2026, 10, 3), category: 'Utilities'),
        _row('NEA bill', 1900, DateTime(2026, 11, 3), category: 'Utilities'),
        _row('NEA bill', 2050, DateTime(2026, 12, 3), category: 'Utilities'),
      ];
      final found = findSubscriptions(rows, now: _today).single;
      expect(found.sameEveryTime, isFalse);
      expect(found.amount, 1900, reason: 'the middle one, not the average');
      expect(found.category, 'Utilities');
    });

    test('dates scattered across the month are not a rhythm', () {
      final rows = [
        _row('Momo', 450, DateTime(2026, 11, 2)),
        _row('Momo', 450, DateTime(2026, 11, 6)),
        _row('Momo', 450, DateTime(2026, 11, 21)),
        _row('Momo', 450, DateTime(2026, 12, 9)),
      ];
      expect(findSubscriptions(rows, now: _today), isEmpty);
    });

    test('money only moved is never a subscription', () {
      final rows = [
        for (final row in _monthly('To savings', 5000, 5))
          _row(
            row.title,
            row.amount,
            row.occurredAt,
            category: 'Transfer',
          ),
      ];
      expect(findSubscriptions(rows, now: _today), isEmpty);
    });

    test('money coming in is not a subscription either', () {
      final rows = [
        for (final row in _monthly('Salary', 68000, 5))
          _row(
            row.title,
            row.amount,
            row.occurredAt,
            category: 'Salary',
            type: TransactionType.cashIn,
          ),
      ];
      expect(findSubscriptions(rows, now: _today), isEmpty);
    });

    test('the costliest over a year comes first', () {
      final found = findSubscriptions([
        ..._monthly('Netflix', 500, 4),
        ..._monthly('Gym', 2500, 4),
        ..._monthly('Chiya club', 150, 4),
      ], now: _today);
      expect(found.map((f) => f.title), ['Gym', 'Netflix', 'Chiya club']);
      expect(monthlyCost(found), 3150);
    });

    test('one key however the statement spells it', () {
      expect(subscriptionKey('NETFLIX.COM 4412'), 'netflix com');
      expect(subscriptionKey('Netflix.com'), 'netflix com');
      expect(subscriptionKey('  '), '');
    });

    test('nothing older than the window is counted', () {
      final rows = _monthly('Netflix', 500, 5, endsOn: DateTime(2024, 1, 3));
      expect(findSubscriptions(rows, now: _today), isEmpty);
    });

    test('something already waved away stays away', () {
      final rows = _monthly('Netflix', 500, 5);
      expect(
        findSubscriptions(rows, now: _today, ignore: {'netflix'}),
        isEmpty,
      );
    });
  });

  group('in the app', () {
    test('what is already repeating is not suggested again', () async {
      final store = await _store(_monthly('Netflix', 500, 5));
      expect(store.foundSubscriptions(now: _today), hasLength(1));
      await store.adoptSubscription(
        store.foundSubscriptions(now: _today).single,
      );
      expect(store.foundSubscriptions(now: _today), isEmpty);
    });

    test('adopting one sets up the next date, and posts nothing', () async {
      final store = await _store(_monthly('Netflix', 500, 5));
      final before = store.transactions.length;
      final entry = await store.adoptSubscription(
        store.foundSubscriptions(now: _today).single,
      );
      expect(entry.repeat, Repeat.monthly);
      expect(entry.amount, 500);
      expect(entry.title, 'Netflix');
      expect(entry.bookId, 'nic');
      expect(entry.anchorDay, 3);
      expect(entry.nextDue, DateTime(2027, 1, 3, 10));
      expect(store.transactions, hasLength(before));
    });

    test('waving one away is remembered across a restart', () async {
      final store = await _store(_monthly('Netflix', 500, 5));
      await store.dismissSubscription('netflix');
      expect(store.foundSubscriptions(now: _today), isEmpty);
      final again = AppStore();
      await again.load();
      expect(again.foundSubscriptions(now: _today), isEmpty);
      await again.restoreSubscriptions();
      expect(again.foundSubscriptions(now: _today), hasLength(1));
    });
  });
}
