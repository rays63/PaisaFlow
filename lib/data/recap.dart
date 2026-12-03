import 'models.dart';

/// A category that took a lot this month, next to what it took the month
/// before.
class RecapMover {
  const RecapMover({
    required this.category,
    required this.amount,
    required this.previous,
  });

  final String category;
  final double amount;

  /// The same category last month; zero when it is new.
  final double previous;

  double get change => amount - previous;
}

/// A day the month's money went out on.
class RecapDay {
  const RecapDay({
    required this.date,
    required this.amount,
    required this.count,
  });

  final DateTime date;
  final double amount;
  final int count;
}

/// A shop or person paid this month, by entry title.
class RecapPlace {
  const RecapPlace({
    required this.name,
    required this.amount,
    required this.count,
    required this.isNew,
  });

  final String name;
  final double amount;
  final int count;

  /// First seen this month: nothing before it carries this title.
  final bool isNew;
}

/// What kind of thing the recap noticed.
enum RecapNoteKind {
  /// A budget the month went past.
  budget,

  /// A category that took at least twice its usual.
  spike,

  /// A category the months before all had, and this one doesn't.
  quiet,

  /// A shop or person paid for the first time.
  newPlace,

  /// The single largest entry of the month.
  biggest,
}

/// One unusual thing worth a sentence.
class RecapNote {
  const RecapNote({
    required this.kind,
    required this.subject,
    required this.amount,
    this.reference = 0,
    this.count = 0,
  });

  final RecapNoteKind kind;

  /// The category, shop or entry the note is about.
  final String subject;
  final double amount;

  /// What it is being measured against: the budget, or the usual month.
  final double reference;

  /// How many entries the note covers, where that reads better than one.
  final int count;
}

/// A monthly commitment and whether the month's payment turned up.
class RecapCommitment {
  const RecapCommitment({
    required this.title,
    required this.due,
    required this.paid,
  });

  final String title;
  final double due;
  final double paid;

  /// Paid in full, give or take rounding.
  bool get met => paid >= due - 0.5;
}

/// A budget in the recap's scope, as [buildRecap] needs it.
class RecapBudget {
  const RecapBudget({required this.category, required this.amount});

  /// Null for the month's overall budget.
  final String? category;
  final double amount;
}

/// A month read back: what came in, what went out, what was kept, and the
/// few things worth saying about it.
class MonthRecap {
  const MonthRecap({
    required this.month,
    required this.currency,
    required this.entries,
    required this.income,
    required this.spending,
    required this.lastIncome,
    required this.lastSpending,
    required this.movers,
    required this.places,
    required this.days,
    required this.notes,
    required this.commitments,
    required this.daysCounted,
    required this.quietDays,
    required this.running,
  });

  final DateTime month;
  final String currency;

  /// Entries the month counted: spending and income, no transfers.
  final int entries;
  final double income;
  final double spending;
  final double lastIncome;
  final double lastSpending;

  /// Spending categories, biggest first.
  final List<RecapMover> movers;
  final List<RecapPlace> places;

  /// The days that cost most, biggest first.
  final List<RecapDay> days;
  final List<RecapNote> notes;
  final List<RecapCommitment> commitments;

  /// Days of the month that have happened, and how many of them had no
  /// spending at all.
  final int daysCounted;
  final int quietDays;

  /// The month is still going, so nothing in it is late yet: a payment
  /// that hasn't turned up may simply not be due.
  final bool running;

  double get kept => income - spending;
  double get lastKept => lastIncome - lastSpending;

  /// The share of income that stayed, or null when nothing came in.
  double? get keptShare => income > 0 ? kept / income : null;

  /// Spending against the month before: positive means more went out.
  double get spendingChange => spending - lastSpending;

  bool get isEmpty => entries == 0;

  /// True once there is a month before to compare with.
  bool get hasPrevious => lastIncome > 0 || lastSpending > 0;

  double get commitmentsDue =>
      commitments.fold(0.0, (sum, item) => sum + item.due);

  double get commitmentsPaid =>
      commitments.fold(0.0, (sum, item) => sum + item.paid);

  List<RecapCommitment> get commitmentsMissed => [
    for (final item in commitments)
      if (!item.met) item,
  ];
}

/// How many spending categories and places the recap carries.
const _topCategories = 6;
const _topPlaces = 5;
const _topDays = 3;
const _maxNotes = 5;

/// A category has to take at least twice its usual, and a twentieth of the
/// month, before it is worth pointing at. Below that a spike is noise.
const _spikeFactor = 2.0;
const _notableShare = .05;

/// Reads [month] back from [entries], which are every entry of every
/// account in the recap's scope — the earlier months included, since the
/// recap measures this one against them.
MonthRecap buildRecap({
  required List<LedgerTransaction> entries,
  required DateTime month,
  required String currency,
  int startDay = 1,
  DateTime? now,
  List<RecapBudget> budgets = const [],
  List<RecapCommitment> commitments = const [],
}) {
  final today = now ?? DateTime.now();
  DateTime startOf(DateTime m) => DateTime(m.year, m.month, startDay);
  final start = startOf(month);
  final end = startOf(DateTime(month.year, month.month + 1));
  final last = DateTime(month.year, month.month - 1);

  bool counts(LedgerTransaction e) => e.countsAsFlow;
  bool inMonth(LedgerTransaction e, DateTime m) {
    final from = startOf(m);
    final to = startOf(DateTime(m.year, m.month + 1));
    return !e.occurredAt.isBefore(from) && e.occurredAt.isBefore(to);
  }

  var income = 0.0, spending = 0.0, lastIncome = 0.0, lastSpending = 0.0;
  var count = 0;
  final byCategory = <String, double>{};
  final lastByCategory = <String, double>{};
  final byDay = <DateTime, ({double amount, int count})>{};
  final placeAmount = <String, double>{};
  final placeCount = <String, int>{};
  final seenBefore = <String>{};
  LedgerTransaction? biggest;

  for (final entry in entries) {
    final title = entry.title.trim();
    if (entry.occurredAt.isBefore(start) &&
        entry.type == TransactionType.cashOut &&
        counts(entry) &&
        title.isNotEmpty) {
      seenBefore.add(title.toLowerCase());
    }
    if (!counts(entry)) continue;
    if (inMonth(entry, last)) {
      if (entry.type == TransactionType.cashIn) {
        lastIncome += entry.amount;
      } else {
        lastSpending += entry.amount;
        final category = _categoryOf(entry);
        lastByCategory[category] =
            (lastByCategory[category] ?? 0) + entry.amount;
      }
      continue;
    }
    if (!inMonth(entry, month)) continue;
    count++;
    if (entry.type == TransactionType.cashIn) {
      income += entry.amount;
      continue;
    }
    spending += entry.amount;
    final category = _categoryOf(entry);
    byCategory[category] = (byCategory[category] ?? 0) + entry.amount;
    final day = DateTime(
      entry.occurredAt.year,
      entry.occurredAt.month,
      entry.occurredAt.day,
    );
    final sofar = byDay[day] ?? (amount: 0.0, count: 0);
    byDay[day] = (amount: sofar.amount + entry.amount, count: sofar.count + 1);
    if (title.isNotEmpty) {
      placeAmount[title] = (placeAmount[title] ?? 0) + entry.amount;
      placeCount[title] = (placeCount[title] ?? 0) + 1;
    }
    if (biggest == null || entry.amount > biggest.amount) biggest = entry;
  }

  final movers =
      (byCategory.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
          .take(_topCategories)
          .map(
            (e) => RecapMover(
              category: e.key,
              amount: e.value,
              previous: lastByCategory[e.key] ?? 0,
            ),
          )
          .toList();

  final places =
      (placeAmount.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
          .take(_topPlaces)
          .map(
            (e) => RecapPlace(
              name: e.key,
              amount: e.value,
              count: placeCount[e.key]!,
              isNew: !seenBefore.contains(e.key.toLowerCase()),
            ),
          )
          .toList();

  final days =
      (byDay.entries.toList()
            ..sort((a, b) => b.value.amount.compareTo(a.value.amount)))
          .take(_topDays)
          .map(
            (e) => RecapDay(
              date: e.key,
              amount: e.value.amount,
              count: e.value.count,
            ),
          )
          .toList();

  // Days of the month that have happened: the whole month once it is over.
  final running = !today.isBefore(start) && today.isBefore(end);
  final through = today.isBefore(start)
      ? 0
      : (running
            ? today.difference(start).inDays + 1
            : end.difference(start).inDays);
  final spentOn = byDay.keys
      .where((day) => !day.isBefore(start) && day.isBefore(end))
      .length;

  return MonthRecap(
    month: DateTime(month.year, month.month),
    currency: currency,
    entries: count,
    income: income,
    spending: spending,
    lastIncome: lastIncome,
    lastSpending: lastSpending,
    movers: movers,
    places: places,
    days: days,
    notes: _notes(
      entries: entries,
      month: month,
      startDay: startDay,
      spending: spending,
      byCategory: byCategory,
      places: places,
      budgets: budgets,
      biggest: biggest,
      counts: counts,
      running: running,
    ),
    commitments: commitments,
    daysCounted: through,
    quietDays: through - spentOn < 0 ? 0 : through - spentOn,
    running: running,
  );
}

String _categoryOf(LedgerTransaction entry) =>
    entry.category.trim().isEmpty ? 'Uncategorised' : entry.category.trim();

/// The few things about the month that are worth a sentence, most telling
/// first: a budget passed, a category at twice its usual, one that has
/// gone quiet, a shop paid for the first time, and the single biggest
/// entry.
List<RecapNote> _notes({
  required List<LedgerTransaction> entries,
  required DateTime month,
  required int startDay,
  required double spending,
  required Map<String, double> byCategory,
  required List<RecapPlace> places,
  required List<RecapBudget> budgets,
  required LedgerTransaction? biggest,
  required bool Function(LedgerTransaction) counts,
  required bool running,
}) {
  final notes = <RecapNote>[];
  if (spending <= 0) return notes;
  final floor = spending * _notableShare;

  for (final budget in budgets) {
    final spent = budget.category == null
        ? spending
        : byCategory[budget.category] ?? 0;
    if (budget.amount > 0 && spent > budget.amount) {
      notes.add(
        RecapNote(
          kind: RecapNoteKind.budget,
          subject: budget.category ?? '',
          amount: spent,
          reference: budget.amount,
        ),
      );
    }
  }

  // What a category usually takes: the three months before this one,
  // counting only the ones it actually appeared in.
  final usual = <String, double>{};
  final appeared = <String, int>{};
  for (var back = 1; back <= 3; back++) {
    final m = DateTime(month.year, month.month - back);
    final from = DateTime(m.year, m.month, startDay);
    final to = DateTime(m.year, m.month + 1, startDay);
    final totals = <String, double>{};
    for (final entry in entries) {
      if (!counts(entry) || entry.type != TransactionType.cashOut) continue;
      if (entry.occurredAt.isBefore(from) || !entry.occurredAt.isBefore(to)) {
        continue;
      }
      final category = _categoryOf(entry);
      totals[category] = (totals[category] ?? 0) + entry.amount;
    }
    for (final MapEntry(:key, :value) in totals.entries) {
      usual[key] = (usual[key] ?? 0) + value;
      appeared[key] = (appeared[key] ?? 0) + 1;
    }
  }

  final spikes = <RecapNote>[];
  for (final MapEntry(:key, :value) in byCategory.entries) {
    final months = appeared[key] ?? 0;
    if (months < 2) continue;
    final average = usual[key]! / months;
    if (value >= average * _spikeFactor && value >= floor) {
      spikes.add(
        RecapNote(
          kind: RecapNoteKind.spike,
          subject: key,
          amount: value,
          reference: average,
        ),
      );
    }
  }
  spikes.sort((a, b) => b.amount.compareTo(a.amount));
  notes.addAll(spikes.take(2));

  // A category only counts as quiet once the month has run its course:
  // on the third of the month nothing has gone missing yet.
  for (final MapEntry(:key, :value)
      in running ? const <String, int>{}.entries : appeared.entries) {
    if (value < 3 || byCategory.containsKey(key)) continue;
    final average = usual[key]! / value;
    if (average >= floor) {
      notes.add(
        RecapNote(
          kind: RecapNoteKind.quiet,
          subject: key,
          amount: 0,
          reference: average,
        ),
      );
      break;
    }
  }

  for (final place in places) {
    if (!place.isNew) continue;
    if (place.amount < floor && place.count < 3) continue;
    notes.add(
      RecapNote(
        kind: RecapNoteKind.newPlace,
        subject: place.name,
        amount: place.amount,
        count: place.count,
      ),
    );
    break;
  }

  if (biggest != null) {
    notes.add(
      RecapNote(
        kind: RecapNoteKind.biggest,
        subject: biggest.title.trim(),
        amount: biggest.amount,
        reference: spending <= 0 ? 0 : biggest.amount / spending,
      ),
    );
  }
  return notes.take(_maxNotes).toList();
}
