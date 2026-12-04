import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_flow/data/app_store.dart';
import 'package:paisa_flow/data/insights.dart';
import 'package:paisa_flow/data/lending.dart';
import 'package:paisa_flow/data/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppStore> _store() async {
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
      'friends': [
        {'id': 'f_ram', 'name': 'Ram', 'color': 0xFFE39A2E},
        {'id': 'f_sita', 'name': 'Sita', 'color': 0xFF8B5CF6},
      ],
      'transactions': <Object>[],
    }),
  });
  final store = AppStore();
  await store.load();
  return store;
}

Loan _loan({
  double amount = 5000,
  LoanDirection direction = LoanDirection.lent,
  List<LoanPayment> payments = const [],
  DateTime? dueOn,
  DateTime? writtenOffAt,
}) => Loan(
  id: 'l1',
  friendId: 'f_ram',
  direction: direction,
  amount: amount,
  at: DateTime(2026, 12, 1),
  dueOn: dueOn,
  payments: payments,
  writtenOffAt: writtenOffAt,
);

LoanPayment _paid(double amount, [int day = 10]) => LoanPayment(
  id: 'p$day',
  amount: amount,
  at: DateTime(2026, 12, day),
);

void main() {
  setUp(() => transfersCountAsSpending = false);

  group('what a loan is worth', () {
    test('nothing paid back leaves the whole amount out', () {
      final loan = _loan();
      expect(loan.outstanding, 5000);
      expect(loan.repaid, 0);
      expect(loan.settled, isFalse);
      expect(loan.balance, 5000, reason: 'Ram owes you');
    });

    test('part paid back leaves the rest', () {
      final loan = _loan(payments: [_paid(2000)]);
      expect(loan.repaid, 2000);
      expect(loan.outstanding, 3000);
      expect(loan.settled, isFalse);
    });

    test('paid in full settles it', () {
      final loan = _loan(payments: [_paid(2000), _paid(3000, 20)]);
      expect(loan.outstanding, 0);
      expect(loan.settled, isTrue);
      expect(loan.balance, 0);
    });

    test('overpaying closes it rather than turning it around', () {
      final loan = _loan(payments: [_paid(6000)]);
      expect(loan.outstanding, 0);
      expect(loan.overpaid, 1000);
      expect(loan.balance, 0);
    });

    test('borrowed money is owed the other way', () {
      final loan = _loan(direction: LoanDirection.borrowed);
      expect(loan.balance, -5000);
    });

    test('written off stops counting but stays on the record', () {
      final loan = _loan(writtenOffAt: DateTime(2027));
      expect(loan.outstanding, 0);
      expect(loan.settled, isTrue);
      expect(loan.amount, 5000, reason: 'the record is still there');
    });
  });

  group('when it is due', () {
    final today = DateTime(2026, 12, 4);

    test('no date is never late', () {
      expect(_loan().overdue(today), isFalse);
      expect(_loan().daysLeft(today), isNull);
    });

    test('a date in the past is late', () {
      final loan = _loan(dueOn: DateTime(2026, 12, 1));
      expect(loan.overdue(today), isTrue);
      expect(loan.daysLeft(today), -3);
    });

    test('due today is not late yet', () {
      final loan = _loan(dueOn: DateTime(2026, 12, 4));
      expect(loan.overdue(today), isFalse);
      expect(loan.daysLeft(today), 0);
    });

    test('a settled loan is never late', () {
      final loan = _loan(
        dueOn: DateTime(2026, 11, 1),
        payments: [_paid(5000)],
      );
      expect(loan.overdue(today), isFalse);
    });
  });

  group('adding it all up', () {
    final today = DateTime(2026, 12, 4);

    test('both directions are kept apart', () {
      final summary = summariseLoans([
        _loan(),
        _loan(direction: LoanDirection.borrowed, amount: 2000),
      ], 'NPR', now: today);
      expect(summary.owedToYou, 5000);
      expect(summary.youOwe, 2000);
    });

    test('another currency is never mixed in', () {
      final other = Loan(
        id: 'l2',
        friendId: 'f_sita',
        direction: LoanDirection.lent,
        amount: 100,
        currency: 'USD',
        at: DateTime(2026, 12, 1),
      );
      final summary = summariseLoans([_loan(), other], 'NPR', now: today);
      expect(summary.owedToYou, 5000);
    });

    test('overdue and due soon are sorted by date', () {
      final summary = summariseLoans([
        _loan(dueOn: DateTime(2026, 12, 2)),
        _loan(dueOn: DateTime(2026, 11, 20)),
        _loan(dueOn: DateTime(2026, 12, 8)),
        _loan(dueOn: DateTime(2027, 6, 1)),
      ], 'NPR', now: today);
      expect(
        summary.overdue.map((l) => l.dueOn),
        [DateTime(2026, 11, 20), DateTime(2026, 12, 2)],
      );
      expect(summary.dueSoon.map((l) => l.dueOn), [DateTime(2026, 12, 8)]);
    });
  });

  group('the store', () {
    test('lending money records it leaving the account', () async {
      final store = await _store();
      await store.saveLoan(
        friendId: 'f_ram',
        direction: LoanDirection.lent,
        amount: 5000,
        at: DateTime(2026, 12, 1),
        recordInBookId: 'nic',
      );
      final entry = store.transactions.single;
      expect(entry.type, TransactionType.cashOut);
      expect(entry.amount, 5000);
      expect(entry.category, lendingCategory);
      expect(entry.title, 'Lent · Ram');
      expect(entry.occurredAt, DateTime(2026, 12, 1));
    });

    test('borrowing records it arriving', () async {
      final store = await _store();
      await store.saveLoan(
        friendId: 'f_ram',
        direction: LoanDirection.borrowed,
        amount: 5000,
        at: DateTime(2026, 12, 1),
        recordInBookId: 'nic',
      );
      expect(store.transactions.single.type, TransactionType.cashIn);
    });

    test('a loan recorded in no account touches no ledger', () async {
      final store = await _store();
      await store.saveLoan(
        friendId: 'f_ram',
        direction: LoanDirection.lent,
        amount: 5000,
        at: DateTime(2026, 12, 1),
      );
      expect(store.transactions, isEmpty);
      expect(store.loans.single.outstanding, 5000);
    });

    test('money lent is not money spent', () async {
      final store = await _store();
      await store.saveLoan(
        friendId: 'f_ram',
        direction: LoanDirection.lent,
        amount: 5000,
        at: DateTime(2026, 12, 1),
        recordInBookId: 'nic',
      );
      final spending = Insights(store.transactions)
          .flow(DateTime(2026, 12))
          .spending
          .fold(0.0, (sum, b) => sum + b.amount);
      expect(spending, 0);
    });

    test('a repayment comes back in and clears the balance', () async {
      final store = await _store();
      final loan = await store.saveLoan(
        friendId: 'f_ram',
        direction: LoanDirection.lent,
        amount: 5000,
        at: DateTime(2026, 12, 1),
        recordInBookId: 'nic',
      );
      await store.addLoanPayment(
        loanId: loan.id,
        amount: 2000,
        recordInBookId: 'nic',
        at: DateTime(2026, 12, 10),
      );
      final back = store.transactions.last;
      expect(back.type, TransactionType.cashIn);
      expect(back.amount, 2000);
      expect(back.title, 'Repaid · Ram');
      expect(store.loanById(loan.id)!.outstanding, 3000);
      expect(store.friendBalances['f_ram'], 3000);
    });

    test('a repayment can never take a loan past settled', () async {
      final store = await _store();
      final loan = await store.saveLoan(
        friendId: 'f_ram',
        direction: LoanDirection.lent,
        amount: 5000,
        at: DateTime(2026, 12, 1),
      );
      await store.addLoanPayment(loanId: loan.id, amount: 9000);
      expect(store.loanById(loan.id)!.repaid, 5000);
      expect(store.loanById(loan.id)!.settled, isTrue);
      // Nothing left to pay, so a second payment does nothing.
      expect(await store.addLoanPayment(loanId: loan.id, amount: 100), isNull);
    });

    test('a loan and a split bill make one balance per person', () async {
      final store = await _store();
      await store.saveBill(
        title: 'Momo',
        amount: 1000,
        shares: {'me': 1, 'f_ram': 1},
      );
      await store.saveLoan(
        friendId: 'f_ram',
        direction: LoanDirection.lent,
        amount: 5000,
        at: DateTime(2026, 12, 1),
      );
      expect(store.friendBalances['f_ram'], 5500);
      expect(store.owedToYou, 5500);
    });

    test('deleting a loan leaves the money that really moved', () async {
      final store = await _store();
      final loan = await store.saveLoan(
        friendId: 'f_ram',
        direction: LoanDirection.lent,
        amount: 5000,
        at: DateTime(2026, 12, 1),
        recordInBookId: 'nic',
      );
      await store.deleteLoan(loan.id);
      expect(store.loans, isEmpty);
      expect(store.transactions, hasLength(1));
      expect(store.friendBalances['f_ram'] ?? 0, 0);
    });

    test('writing one off clears the balance and can be undone', () async {
      final store = await _store();
      final loan = await store.saveLoan(
        friendId: 'f_ram',
        direction: LoanDirection.lent,
        amount: 5000,
        at: DateTime(2026, 12, 1),
      );
      await store.writeOffLoan(loan.id);
      expect(store.owedToYou, 0);
      await store.writeOffLoan(loan.id, undo: true);
      expect(store.owedToYou, 5000);
    });

    test('loans survive a restart', () async {
      final store = await _store();
      await store.saveLoan(
        friendId: 'f_ram',
        direction: LoanDirection.lent,
        amount: 5000,
        at: DateTime(2026, 12, 1),
        dueOn: DateTime(2027, 1, 1),
        note: 'Scooter repair',
      );
      final again = AppStore();
      await again.load();
      final loan = again.loans.single;
      expect(loan.amount, 5000);
      expect(loan.dueOn, DateTime(2027, 1, 1));
      expect(loan.note, 'Scooter repair');
      expect(again.owedToYou, 5000);
    });

    test('an entry a loan posted cannot be split again', () async {
      final store = await _store();
      await store.saveLoan(
        friendId: 'f_ram',
        direction: LoanDirection.lent,
        amount: 5000,
        at: DateTime(2026, 12, 1),
        recordInBookId: 'nic',
      );
      expect(store.isSplitEntry(store.transactions.single.id), isTrue);
    });

    test('the most pressing loan comes first', () async {
      final store = await _store();
      Future<void> add(String friend, DateTime? due) => store.saveLoan(
        friendId: friend,
        direction: LoanDirection.lent,
        amount: 1000,
        at: DateTime(2026, 12, 1),
        dueOn: due,
      );
      await add('f_ram', DateTime(2027, 6, 1));
      await add('f_sita', null);
      await add('f_ram', DateTime(2020, 1, 1));
      final order = store.loansByUrgency.map((l) => l.dueOn).toList();
      expect(order.first, DateTime(2020, 1, 1));
      expect(order.last, isNull);
    });
  });
}
