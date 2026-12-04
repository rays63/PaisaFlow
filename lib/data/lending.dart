/// Udharo: money lent to a person, or borrowed from one.
///
/// This is not a split bill. A split divides a cost you already paid; a
/// loan is money that genuinely left your account and is expected back.
/// Both are about the same people, so both use [Friend] from `split.dart`
/// and both land in one balance per person.
library;

/// The category every ledger entry a loan creates is filed under, so the
/// money reads as moved rather than spent or earned.
const lendingCategory = 'Lending';

enum LoanDirection {
  /// You gave the money and expect it back.
  lent,

  /// You took the money and owe it back.
  borrowed,
}

/// Part or all of a loan paid back.
class LoanPayment {
  const LoanPayment({
    required this.id,
    required this.amount,
    required this.at,
    this.transactionId,
  });

  final String id;

  /// Always positive: how much of the loan this cleared.
  final double amount;
  final DateTime at;

  /// The ledger entry recorded for it, if any.
  final String? transactionId;

  Map<String, Object?> toJson() => {
    'id': id,
    'amount': amount,
    'at': at.toIso8601String(),
    'transactionId': ?transactionId,
  };

  factory LoanPayment.fromJson(Map<String, Object?> json) => LoanPayment(
    id: json['id'] as String,
    amount: (json['amount'] as num).toDouble(),
    at: DateTime.parse(json['at'] as String),
    transactionId: json['transactionId'] as String?,
  );
}

class Loan {
  const Loan({
    required this.id,
    required this.friendId,
    required this.direction,
    required this.amount,
    required this.at,
    this.currency = 'NPR',
    this.dueOn,
    this.note = '',
    this.transactionId,
    this.payments = const [],
    this.writtenOffAt,
  });

  final String id;
  final String friendId;
  final LoanDirection direction;

  /// What was handed over, before any repayment.
  final double amount;
  final String currency;
  final DateTime at;

  /// When it was promised back. Null when nothing was agreed.
  final DateTime? dueOn;
  final String note;

  /// The ledger entry for the money changing hands, if one was recorded.
  final String? transactionId;
  final List<LoanPayment> payments;

  /// Set when the loan was closed without being paid: forgiven, or given
  /// up on. It stops counting towards a balance but stays on the record.
  final DateTime? writtenOffAt;

  bool get isLent => direction == LoanDirection.lent;

  double get repaid =>
      ((payments.fold(0.0, (sum, p) => sum + p.amount)) * 100).round() / 100;

  /// What is still out, never below zero — overpaying closes a loan, it
  /// does not turn it around.
  double get outstanding {
    if (writtenOffAt != null) return 0;
    final left = ((amount - repaid) * 100).round() / 100;
    return left < 0 ? 0 : left;
  }

  bool get settled => outstanding < .005;

  /// Paid back beyond what was owed, if that happened.
  double get overpaid {
    final over = ((repaid - amount) * 100).round() / 100;
    return over > 0 ? over : 0;
  }

  /// What this means between you and the friend: positive when they owe
  /// you, negative when you owe them.
  double get balance => isLent ? outstanding : -outstanding;

  /// Past its due date with money still out.
  bool overdue([DateTime? now]) {
    final due = dueOn;
    if (due == null || settled) return false;
    final today = now ?? DateTime.now();
    return DateTime(
      due.year,
      due.month,
      due.day,
    ).isBefore(DateTime(today.year, today.month, today.day));
  }

  /// Days until it is due: negative once it is late, null with no date.
  int? daysLeft([DateTime? now]) {
    final due = dueOn;
    if (due == null) return null;
    final today = now ?? DateTime.now();
    return DateTime(
      due.year,
      due.month,
      due.day,
    ).difference(DateTime(today.year, today.month, today.day)).inDays;
  }

  Loan copyWith({
    String? friendId,
    LoanDirection? direction,
    double? amount,
    DateTime? at,
    DateTime? dueOn,
    bool clearDueOn = false,
    String? note,
    String? transactionId,
    List<LoanPayment>? payments,
    DateTime? writtenOffAt,
    bool clearWriteOff = false,
  }) => Loan(
    id: id,
    friendId: friendId ?? this.friendId,
    direction: direction ?? this.direction,
    amount: amount ?? this.amount,
    currency: currency,
    at: at ?? this.at,
    dueOn: clearDueOn ? null : (dueOn ?? this.dueOn),
    note: note ?? this.note,
    transactionId: transactionId ?? this.transactionId,
    payments: payments ?? this.payments,
    writtenOffAt: clearWriteOff ? null : (writtenOffAt ?? this.writtenOffAt),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'friendId': friendId,
    'direction': direction.name,
    'amount': amount,
    'currency': currency,
    'at': at.toIso8601String(),
    'dueOn': ?dueOn?.toIso8601String(),
    if (note.isNotEmpty) 'note': note,
    'transactionId': ?transactionId,
    if (payments.isNotEmpty)
      'payments': payments.map((p) => p.toJson()).toList(),
    'writtenOffAt': ?writtenOffAt?.toIso8601String(),
  };

  factory Loan.fromJson(Map<String, Object?> json) => Loan(
    id: json['id'] as String,
    friendId: json['friendId'] as String,
    direction: LoanDirection.values.firstWhere(
      (d) => d.name == json['direction'],
      orElse: () => LoanDirection.lent,
    ),
    amount: (json['amount'] as num).toDouble(),
    currency: json['currency'] as String? ?? 'NPR',
    at: DateTime.parse(json['at'] as String),
    dueOn: DateTime.tryParse(json['dueOn'] as String? ?? ''),
    note: json['note'] as String? ?? '',
    transactionId: json['transactionId'] as String?,
    payments: (json['payments'] as List? ?? const [])
        .cast<Map>()
        .map((p) => LoanPayment.fromJson(p.cast()))
        .toList(),
    writtenOffAt: DateTime.tryParse(json['writtenOffAt'] as String? ?? ''),
  );
}

/// Everything open between you and your friends, added up.
class LendingSummary {
  const LendingSummary({
    required this.owedToYou,
    required this.youOwe,
    required this.overdue,
    required this.dueSoon,
  });

  /// Still to come back to you.
  final double owedToYou;

  /// Still to go back out.
  final double youOwe;

  /// Open loans past their date, soonest due first.
  final List<Loan> overdue;

  /// Open loans due within the next week, soonest first.
  final List<Loan> dueSoon;

  bool get isEmpty => owedToYou == 0 && youOwe == 0;
}

/// Adds up [loans] in [currency] only — balances in two currencies are
/// never mixed into one number.
LendingSummary summariseLoans(
  Iterable<Loan> loans,
  String currency, {
  DateTime? now,
  int soonDays = 7,
}) {
  final today = now ?? DateTime.now();
  var owed = 0.0, owe = 0.0;
  final overdue = <Loan>[], soon = <Loan>[];
  for (final loan in loans) {
    if (loan.currency != currency || loan.settled) continue;
    if (loan.isLent) {
      owed += loan.outstanding;
    } else {
      owe += loan.outstanding;
    }
    if (loan.overdue(today)) {
      overdue.add(loan);
    } else {
      final left = loan.daysLeft(today);
      if (left != null && left <= soonDays) soon.add(loan);
    }
  }
  int byDue(Loan a, Loan b) => a.dueOn!.compareTo(b.dueOn!);
  overdue.sort(byDue);
  soon.sort(byDue);
  return LendingSummary(
    owedToYou: (owed * 100).round() / 100,
    youOwe: (owe * 100).round() / 100,
    overdue: overdue,
    dueSoon: soon,
  );
}
