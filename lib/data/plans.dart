import '../core/calendar.dart';
import 'dart:math';

import 'models.dart' show Repeat;

/// A scheduled monthly commitment on an account: a loan being repaid, a
/// recurring deposit, a SIP, a fixed deposit or something else regular.
enum PlanKind {
  /// Repaying a loan: a reducing-balance instalment.
  loanEmi,

  /// Recurring deposit — a fixed amount each month, maturing with interest.
  recurringDeposit,

  /// A systematic investment plan: the same amount each month into a fund
  /// whose value moves, so there is nothing to project.
  sip,

  /// A lump sum left for a fixed term.
  fixedDeposit,

  /// Anything else regular, such as a CIT contribution.
  other;

  static PlanKind? fromName(String? name) {
    for (final kind in values) {
      if (kind.name == name) return kind;
    }
    return null;
  }

  /// Whether money leaves another account every month for this plan.
  bool get isMonthly => this != PlanKind.fixedDeposit;

  /// Whether the plan can say what it will be worth at the end. A SIP
  /// can't: its return isn't promised.
  bool get hasMaturity =>
      this == PlanKind.recurringDeposit || this == PlanKind.fixedDeposit;
}

class Plan {
  const Plan({
    required this.id,
    required this.bookId,
    required this.kind,
    required this.amount,
    required this.startDate,
    this.rate = 0,
    this.months = 0,
    this.fromBookId,
    this.recurringId,
    this.paused = false,
    this.endedAt,
    this.maturityOverride,
  });

  final String id;

  /// The loan, savings or investment account the plan belongs to.
  final String bookId;
  final PlanKind kind;

  /// The amount each month, or the lump sum for a fixed deposit.
  final double amount;

  /// Yearly interest rate in percent; 0 when it isn't known or doesn't
  /// apply (a SIP).
  final double rate;

  /// How many months the plan runs; 0 means no end date.
  final int months;
  final DateTime startDate;

  /// The account the monthly payment comes from.
  final String? fromBookId;

  /// The repeating entry that pays it, once one has been created.
  final String? recurringId;
  final bool paused;

  /// When the user ended it, or when it matured or was paid off.
  final DateTime? endedAt;

  /// The bank's own maturity figure, which replaces the app's estimate.
  final double? maturityOverride;

  bool get isActive => endedAt == null && !paused;

  /// The day of the month the payment falls on, numbered the way the
  /// running calendar numbers it.
  int get dayOfMonth => Cal.dayNumber(startDate);

  /// The month after the last instalment, or null when the plan has no end.
  DateTime? get endsOn => months <= 0
      ? null
      : Cal.dayOf(Cal.addMonths(startDate, months), dayOfMonth);

  Plan copyWith({
    double? amount,
    double? rate,
    int? months,
    DateTime? startDate,
    String? fromBookId,
    String? recurringId,
    bool? paused,
    DateTime? endedAt,
    double? maturityOverride,
    bool clearEnded = false,
    bool clearRecurring = false,
  }) => Plan(
    id: id,
    bookId: bookId,
    kind: kind,
    amount: amount ?? this.amount,
    rate: rate ?? this.rate,
    months: months ?? this.months,
    startDate: startDate ?? this.startDate,
    fromBookId: fromBookId ?? this.fromBookId,
    recurringId: clearRecurring ? null : (recurringId ?? this.recurringId),
    paused: paused ?? this.paused,
    endedAt: clearEnded ? null : (endedAt ?? this.endedAt),
    maturityOverride: maturityOverride ?? this.maturityOverride,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'bookId': bookId,
    'kind': kind.name,
    'amount': amount,
    'rate': rate,
    'months': months,
    'startDate': startDate.toIso8601String(),
    if (fromBookId != null) 'fromBookId': fromBookId,
    if (recurringId != null) 'recurringId': recurringId,
    if (paused) 'paused': true,
    if (endedAt != null) 'endedAt': endedAt!.toIso8601String(),
    if (maturityOverride != null) 'maturityOverride': maturityOverride,
  };

  static Plan fromJson(Map<String, Object?> json) => Plan(
    id: json['id'] as String,
    bookId: json['bookId'] as String,
    kind: PlanKind.fromName(json['kind'] as String?) ?? PlanKind.other,
    amount: (json['amount'] as num?)?.toDouble() ?? 0,
    rate: (json['rate'] as num?)?.toDouble() ?? 0,
    months: (json['months'] as num?)?.toInt() ?? 0,
    startDate:
        DateTime.tryParse(json['startDate'] as String? ?? '') ?? DateTime.now(),
    fromBookId: json['fromBookId'] as String?,
    recurringId: json['recurringId'] as String?,
    paused: json['paused'] as bool? ?? false,
    endedAt: DateTime.tryParse(json['endedAt'] as String? ?? ''),
    maturityOverride: (json['maturityOverride'] as num?)?.toDouble(),
  );
}

/// One thing that leaves every month: a plan's instalment, or a repeat
/// counted as its share of a month.
class Commitment {
  const Commitment({
    required this.id,
    required this.title,
    required this.monthly,
    this.bookId,
    this.plan,
    this.dayOfMonth,
    this.every,
    this.fullAmount,
  });

  final String id;
  final String title;

  /// What it works out to each month.
  final double monthly;
  final String? bookId;

  /// Set when it comes from a plan rather than a plain repeat.
  final Plan? plan;

  /// The day of the month it falls on, when it has one.
  final int? dayOfMonth;

  /// How often the repeat runs, and what it charges each time — set only
  /// when that isn't monthly, so the row can say it's a share.
  final Repeat? every;
  final double? fullAmount;

  bool get isShare => every != null && every != Repeat.monthly;
}

/// Monthly instalment (EMI) on a reducing balance: [principal] over
/// [months] at [yearlyRate] percent a year.
double emiFor(double principal, double yearlyRate, int months) {
  if (months <= 0) return 0;
  final i = yearlyRate / 1200;
  if (i == 0) return principal / months;
  final f = pow(1 + i, months);
  return principal * i * f / (f - 1);
}

/// One month of a repayment schedule.
typedef EmiMonth = ({
  int month,
  double principal,
  double interest,
  double balance,
});

List<EmiMonth> emiSchedule(double principal, double yearlyRate, int months) {
  final emi = emiFor(principal, yearlyRate, months);
  final i = yearlyRate / 1200;
  var balance = principal;
  return [
    for (var m = 1; m <= months; m++)
      () {
        final interest = balance * i;
        // The last payment clears what rounding left over.
        final paid = m == months ? balance : emi - interest;
        balance = max(0, balance - paid);
        return (
          month: m,
          principal: paid,
          interest: interest,
          balance: balance,
        );
      }(),
  ];
}

/// What a recurring deposit is worth at maturity: [monthly] paid every
/// month for [months] at [yearlyRate] percent, compounded quarterly as
/// most Nepali banks do. An estimate — the bank's own figure wins.
double rdMaturity(double monthly, double yearlyRate, int months) {
  if (months <= 0) return 0;
  if (yearlyRate <= 0) return monthly * months;
  final quarterly = yearlyRate / 400;
  var total = 0.0;
  for (var m = 1; m <= months; m++) {
    // Each instalment earns interest for the months it is left in.
    final left = (months - m + 1) / 3;
    total += monthly * pow(1 + quarterly, left);
  }
  return total;
}

/// What a fixed deposit is worth at maturity, compounded quarterly.
double fdMaturity(double principal, double yearlyRate, int months) {
  if (months <= 0) return principal;
  if (yearlyRate <= 0) return principal;
  return principal * pow(1 + yearlyRate / 400, months / 3).toDouble();
}
