import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_flow/data/app_store.dart';
import 'package:paisa_flow/data/models.dart';
import 'package:paisa_flow/data/recap.dart';
import 'package:shared_preferences/shared_preferences.dart';

var _next = 0;

LedgerTransaction _entry(
  String title,
  double amount,
  DateTime when, {
  String category = 'Food',
  TransactionType type = TransactionType.cashOut,
  String? transferId,
}) => LedgerTransaction(
  id: 'txn_${_next++}',
  bookId: 'nic',
  title: title,
  amount: amount,
  type: type,
  occurredAt: when,
  createdAt: when,
  updatedAt: when,
  category: category,
  paymentMode: '',
  notes: '',
  goalId: null,
  runningBalance: 0,
  externalReference: '',
  statementBalance: null,
  sequence: 0,
  importSource: '',
  transferId: transferId,
);

DateTime _on(int month, int day) => DateTime(2026, month, day, 11);

/// November 2026, read on 1 December.
MonthRecap _recap(
  List<LedgerTransaction> entries, {
  int month = 11,
  List<RecapBudget> budgets = const [],
  List<RecapCommitment> commitments = const [],
  int startDay = 1,
}) => buildRecap(
  entries: entries,
  month: DateTime(2026, month),
  currency: 'NPR',
  startDay: startDay,
  now: DateTime(2026, 12, 1, 9),
  budgets: budgets,
  commitments: commitments,
);

void main() {
  test('a month with nothing in it says so', () {
    final recap = _recap([_entry('Chiya', 50, _on(10, 4))]);
    expect(recap.isEmpty, isTrue);
    expect(recap.entries, 0);
    expect(recap.keptShare, isNull);
  });

  test('what came in, what went out, what was kept', () {
    final recap = _recap([
      _entry(
        'Salary',
        60000,
        _on(11, 1),
        category: 'Salary',
        type: TransactionType.cashIn,
      ),
      _entry('Daraz', 4000, _on(11, 3), category: 'Shopping'),
      _entry('Bhatbhateni', 6000, _on(11, 5), category: 'Groceries'),
      // Last month, for the comparison.
      _entry(
        'Salary',
        50000,
        _on(10, 1),
        category: 'Salary',
        type: TransactionType.cashIn,
      ),
      _entry('Bhatbhateni', 8000, _on(10, 5), category: 'Groceries'),
    ]);
    expect(recap.entries, 3);
    expect(recap.income, 60000);
    expect(recap.spending, 10000);
    expect(recap.kept, 50000);
    expect(recap.keptShare, closeTo(50000 / 60000, .0001));
    expect(recap.lastSpending, 8000);
    expect(recap.spendingChange, 2000);
    expect(recap.hasPrevious, isTrue);
  });

  test('transfers and opening balances are not spending', () {
    final recap = _recap([
      _entry('Moved to wallet', 3000, _on(11, 2), transferId: 'xfer_1'),
      _entry('Chiya', 60, _on(11, 2), category: 'Chiya'),
    ]);
    expect(recap.entries, 1);
    expect(recap.spending, 60);
  });

  test('the categories that took most, against last month', () {
    final recap = _recap([
      _entry('Bhatbhateni', 6000, _on(11, 5), category: 'Groceries'),
      _entry('Daraz', 4000, _on(11, 7), category: 'Shopping'),
      _entry('Bhatbhateni', 2000, _on(10, 5), category: 'Groceries'),
    ]);
    expect(recap.movers.first.category, 'Groceries');
    expect(recap.movers.first.previous, 2000);
    expect(recap.movers.first.change, 4000);
    // Nothing last month, so the whole of it is the change.
    expect(recap.movers[1].category, 'Shopping');
    expect(recap.movers[1].previous, 0);
  });

  test('the places paid most, and which are new', () {
    final recap = _recap([
      _entry('QR · Baithak', 120, _on(11, 2), category: 'Chiya'),
      _entry('QR · Baithak', 180, _on(11, 9), category: 'Chiya'),
      _entry('QR · Nanglo', 900, _on(11, 4)),
      // Baithak was already here in October, Nanglo was not.
      _entry('QR · Baithak', 100, _on(10, 2), category: 'Chiya'),
    ]);
    expect(recap.places.first.name, 'QR · Nanglo');
    expect(recap.places.first.isNew, isTrue);
    final baithak = recap.places.firstWhere((p) => p.name == 'QR · Baithak');
    expect(baithak.count, 2);
    expect(baithak.amount, 300);
    expect(baithak.isNew, isFalse);
  });

  test('the days that cost most, and the ones that cost nothing', () {
    final recap = _recap([
      _entry('Lunch', 300, _on(11, 4)),
      _entry('Dinner', 700, _on(11, 4)),
      _entry('Chiya', 60, _on(11, 9), category: 'Chiya'),
    ]);
    expect(recap.days.first.date, DateTime(2026, 11, 4));
    expect(recap.days.first.amount, 1000);
    expect(recap.days.first.count, 2);
    // November has 30 days and the month is over; two of them had spending.
    expect(recap.daysCounted, 30);
    expect(recap.quietDays, 28);
  });

  test('nothing is called quiet while the month is still running', () {
    final entries = [
      for (final month in [9, 10, 11])
        _entry('Travel', 2000, _on(month, 6), category: 'Travel'),
      _entry('Chiya', 3000, _on(12, 2), category: 'Chiya'),
    ];
    final running = buildRecap(
      entries: entries,
      month: DateTime(2026, 12),
      currency: 'NPR',
      now: DateTime(2026, 12, 3, 9),
    );
    expect(running.running, isTrue);
    expect(running.notes.where((n) => n.kind == RecapNoteKind.quiet), isEmpty);
    // Once the month is over, the same data does say it.
    final over = buildRecap(
      entries: entries,
      month: DateTime(2026, 12),
      currency: 'NPR',
      now: DateTime(2027, 1, 2),
    );
    expect(over.running, isFalse);
    expect(
      over.notes.where((n) => n.kind == RecapNoteKind.quiet).single.subject,
      'Travel',
    );
  });

  test('a month still running only counts the days so far', () {
    final recap = buildRecap(
      entries: [_entry('Chiya', 60, _on(12, 2), category: 'Chiya')],
      month: DateTime(2026, 12),
      currency: 'NPR',
      now: DateTime(2026, 12, 3, 9),
    );
    expect(recap.daysCounted, 3);
    expect(recap.quietDays, 2);
  });

  test('a month that starts on payday', () {
    // Month starts on the 15th: 15 Nov – 14 Dec is "November".
    final recap = _recap([
      _entry('Before payday', 500, _on(11, 14)),
      _entry('After payday', 900, _on(11, 16)),
      _entry('Early December', 400, _on(12, 2)),
    ], startDay: 15);
    expect(recap.spending, 1300);
    expect(recap.entries, 2);
  });

  group('what the recap notices', () {
    List<LedgerTransaction> threeQuietMonths(String category, double each) => [
      for (final month in [8, 9, 10])
        _entry(category, each, _on(month, 6), category: category),
    ];

    test('a category at twice its usual', () {
      final recap = _recap([
        ...threeQuietMonths('Travel', 2000),
        _entry('Pokhara', 9000, _on(11, 6), category: 'Travel'),
      ]);
      final note = recap.notes.firstWhere((n) => n.kind == RecapNoteKind.spike);
      expect(note.subject, 'Travel');
      expect(note.amount, 9000);
      expect(note.reference, 2000);
    });

    test('a category that has gone quiet', () {
      final recap = _recap([
        ...threeQuietMonths('Travel', 2000),
        _entry('Chiya', 3000, _on(11, 6), category: 'Chiya'),
      ]);
      final note = recap.notes.firstWhere((n) => n.kind == RecapNoteKind.quiet);
      expect(note.subject, 'Travel');
      expect(note.reference, 2000);
    });

    test('a shop paid for the first time', () {
      final recap = _recap([
        _entry('QR · Nanglo', 2500, _on(11, 4)),
        _entry('QR · Baithak', 100, _on(11, 5), category: 'Chiya'),
        _entry('QR · Baithak', 100, _on(10, 5), category: 'Chiya'),
      ]);
      final note = recap.notes.firstWhere(
        (n) => n.kind == RecapNoteKind.newPlace,
      );
      expect(note.subject, 'QR · Nanglo');
      expect(note.count, 1);
    });

    test('a budget the month went past', () {
      final recap = _recap(
        [_entry('Bhatbhateni', 9000, _on(11, 5), category: 'Groceries')],
        budgets: const [RecapBudget(category: 'Groceries', amount: 6000)],
      );
      final note = recap.notes.firstWhere(
        (n) => n.kind == RecapNoteKind.budget,
      );
      expect(note.subject, 'Groceries');
      expect(note.amount, 9000);
      expect(note.reference, 6000);
    });

    test('a budget still inside its limit says nothing', () {
      final recap = _recap(
        [_entry('Bhatbhateni', 3000, _on(11, 5), category: 'Groceries')],
        budgets: const [RecapBudget(category: 'Groceries', amount: 6000)],
      );
      expect(recap.notes.where((n) => n.kind == RecapNoteKind.budget), isEmpty);
    });

    test('the biggest single entry', () {
      final recap = _recap([
        _entry('Rent', 18000, _on(11, 1), category: 'Rent'),
        _entry('Chiya', 60, _on(11, 2), category: 'Chiya'),
      ]);
      final note = recap.notes.firstWhere(
        (n) => n.kind == RecapNoteKind.biggest,
      );
      expect(note.subject, 'Rent');
      expect(note.amount, 18000);
      expect(note.reference, closeTo(18000 / 18060, .0001));
    });

    test('a small wobble is not a spike', () {
      final recap = _recap([
        ...threeQuietMonths('Chiya', 200),
        _entry('Chiya', 500, _on(11, 6), category: 'Chiya'),
        _entry('Rent', 18000, _on(11, 1), category: 'Rent'),
      ]);
      // Twice its usual, but a fortieth of the month: not worth saying.
      expect(recap.notes.where((n) => n.kind == RecapNoteKind.spike), isEmpty);
    });

    test('a category with no history is not a spike', () {
      final recap = _recap([
        _entry('Pokhara', 9000, _on(11, 6), category: 'Travel'),
      ]);
      expect(recap.notes.where((n) => n.kind == RecapNoteKind.spike), isEmpty);
    });
  });

  group('commitments', () {
    test('what was due and what turned up', () {
      final recap = _recap(
        [_entry('Rent', 18000, _on(11, 1), category: 'Rent')],
        commitments: const [
          RecapCommitment(title: 'Scooter EMI', due: 6500, paid: 6500),
          RecapCommitment(title: 'Netflix', due: 500, paid: 0),
        ],
      );
      expect(recap.commitmentsDue, 7000);
      expect(recap.commitmentsPaid, 6500);
      expect(recap.commitmentsMissed.single.title, 'Netflix');
    });

    test('rounding does not make a paid commitment look missed', () {
      const item = RecapCommitment(title: 'RD', due: 2000.4, paid: 2000);
      expect(item.met, isTrue);
    });
  });

  group('the store puts one together', () {
    Future<AppStore> store(Map<String, Object?> data) async {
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
            {
              'id': 'usd',
              'name': 'Dollar account',
              'createdAt': '2026-01-01T00:00:00.000',
              'updatedAt': '2026-01-01T00:00:00.000',
              'currency': 'USD',
              'type': 'bank',
            },
          ],
          ...data,
        }),
      });
      final s = AppStore();
      await s.load();
      return s;
    }

    test('it counts the home currency and leaves other accounts out', () async {
      final s = await store({
        'transactions': [
          _entry('Chiya', 60, _on(11, 3), category: 'Chiya').toJson(),
          {..._entry('Hosting', 20, _on(11, 4)).toJson(), 'bookId': 'usd'},
        ],
      });
      final recap = s.monthRecap(DateTime(2026, 11), now: DateTime(2026, 12));
      expect(recap.currency, 'NPR');
      expect(recap.entries, 1);
      expect(recap.spending, 60);
    });

    test('one account on its own uses its own currency', () async {
      final s = await store({
        'transactions': [
          {..._entry('Hosting', 20, _on(11, 4)).toJson(), 'bookId': 'usd'},
        ],
      });
      final recap = s.monthRecap(
        DateTime(2026, 11),
        scope: {'usd'},
        now: DateTime(2026, 12),
      );
      expect(recap.currency, 'USD');
      expect(recap.spending, 20);
    });

    test('a budget it went past turns up in the recap', () async {
      final s = await store({
        'transactions': [
          _entry(
            'Bhatbhateni',
            9000,
            _on(11, 5),
            category: 'Groceries',
          ).toJson(),
        ],
        'budgets': [
          {
            'id': 'b1',
            'scope': 'currency:NPR',
            'category': 'Groceries',
            'amount': 6000.0,
          },
        ],
      });
      final recap = s.monthRecap(DateTime(2026, 11), now: DateTime(2026, 12));
      expect(recap.notes.map((n) => n.kind), contains(RecapNoteKind.budget));
    });

    test('a repeat that was paid, and one that was not', () async {
      final s = await store({
        'transactions': [
          _entry(
            'Netflix',
            500,
            _on(11, 3),
            category: 'Entertainment',
          ).toJson(),
        ],
        'recurring': [
          {
            'id': 'r1',
            'bookId': 'nic',
            'title': 'Netflix',
            'amount': 500.0,
            'type': 'cashOut',
            'category': 'Entertainment',
            'paymentMode': '',
            'notes': '',
            'repeat': 'monthly',
            'nextDue': '2026-12-03T00:00:00.000',
            'startDate': '2026-01-03T00:00:00.000',
          },
          {
            'id': 'r2',
            'bookId': 'nic',
            'title': 'Gym',
            'amount': 1500.0,
            'type': 'cashOut',
            'category': 'Health',
            'paymentMode': '',
            'notes': '',
            'repeat': 'monthly',
            'nextDue': '2026-12-05T00:00:00.000',
            'startDate': '2026-01-05T00:00:00.000',
          },
        ],
      });
      final recap = s.monthRecap(DateTime(2026, 11), now: DateTime(2026, 12));
      expect(recap.commitmentsDue, 2000);
      expect(recap.commitmentsPaid, 500);
      expect(recap.commitmentsMissed.single.title, 'Gym');
    });
  });
}
