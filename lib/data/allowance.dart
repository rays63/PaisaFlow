/// What is actually free to spend between now and the end of the month.
///
/// Pace draws the line you are on. This is the companion number: take
/// what is in the spending accounts, subtract what is already spoken for
/// before the month is out, and divide by the days that are left.
///
/// It is deliberately about cash, not categories. Budgets answer "how
/// much on groceries"; this answers "how much today, on anything".
library;

import 'models.dart';

/// Accounts money can actually be spent from. Savings and investments are
/// money already set aside, and a card or a loan is money owed.
bool isSpendable(LedgerBook book) =>
    !book.isLiability &&
    book.accountType != AccountType.savings &&
    book.accountType != AccountType.investment;

/// One line of the working, so the number can be taken apart.
class AllowanceLine {
  const AllowanceLine(this.label, this.amount);

  final String label;

  /// Positive adds to what is free, negative takes away.
  final double amount;
}

class Allowance {
  const Allowance({
    required this.currency,
    required this.from,
    required this.until,
    required this.today,
    required this.available,
    required this.committed,
    required this.income,
    required this.spent,
    required this.accounts,
    this.lines = const [],
  });

  final String currency;

  /// The money month this is about.
  final DateTime from;
  final DateTime until;
  final DateTime today;

  /// What is in the spending accounts right now.
  final double available;

  /// What is already promised before the month is out: instalments and
  /// repeats still to be paid.
  final double committed;

  /// Earned and spent so far this month, for context rather than the sum.
  final double income;
  final double spent;

  /// How many spending accounts there are. With none, there is nothing to
  /// say and the card stays away.
  final int accounts;

  /// What the commitments are, named.
  final List<AllowanceLine> lines;

  /// Days from today to the end of the month, today included. Never less
  /// than one, so the last day doesn't divide by zero.
  int get daysLeft {
    final day = DateTime(today.year, today.month, today.day);
    final end = DateTime(until.year, until.month, until.day);
    final left = end.difference(day).inDays;
    return left < 1 ? 1 : left;
  }

  /// Days of the month already gone, today included.
  int get daysGone {
    final day = DateTime(today.year, today.month, today.day);
    final start = DateTime(from.year, from.month, from.day);
    final gone = day.difference(start).inDays + 1;
    return gone < 1 ? 1 : gone;
  }

  /// What is left after the promises: can be negative.
  double get free => ((available - committed) * 100).round() / 100;

  /// What that comes to a day for the rest of the month, rounded down to
  /// the rupee: an allowance that promises paisa it hasn't got is no
  /// allowance.
  double get perDay => free <= 0 ? 0 : (free / daysLeft).floorToDouble();

  /// More is owed before the month ends than there is to pay it with.
  bool get short => free < 0;

  /// Nothing worth saying: no spending account, or the month is not
  /// running (a month in the past or the future).
  bool get isEmpty =>
      accounts == 0 || today.isBefore(from) || !today.isBefore(until);

  /// What has been spent a day so far, to set the allowance against.
  double get spentPerDaySoFar => (spent / daysGone).roundToDouble();
}

/// Works out the allowance for the money month [from]–[until].
///
/// [balances] is each spending account's balance in the home currency,
/// [stillOwed] what the month's commitments have left to pay.
Allowance workOutAllowance({
  required String currency,
  required DateTime from,
  required DateTime until,
  required DateTime today,
  required Iterable<double> balances,
  required List<AllowanceLine> stillOwed,
  required Iterable<LedgerTransaction> entries,
}) {
  final accounts = balances.length;
  final available = balances.fold(0.0, (sum, value) => sum + value);
  final committed = stillOwed.fold(0.0, (sum, line) => sum - line.amount);
  var income = 0.0, spent = 0.0;
  for (final entry in entries) {
    if (!entry.countsAsFlow) continue;
    if (entry.occurredAt.isBefore(from) || !entry.occurredAt.isBefore(until)) {
      continue;
    }
    if (entry.type == TransactionType.cashIn) {
      income += entry.amount;
    } else {
      spent += entry.amount;
    }
  }
  return Allowance(
    currency: currency,
    from: from,
    until: until,
    today: today,
    available: (available * 100).round() / 100,
    committed: (committed * 100).round() / 100,
    income: income,
    spent: spent,
    accounts: accounts,
    lines: stillOwed,
  );
}
