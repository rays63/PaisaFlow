/// Finding what repeats, by looking at what already happened.
///
/// The importer has seen every row of every statement. Somewhere in there
/// is Rs 500 to Netflix on roughly the 3rd, five months running, that
/// nobody ever wrote down as a repeating entry. This finds those and
/// offers them; it never adds anything by itself.
library;

import '../core/calendar.dart';
import 'models.dart';

/// How often something comes round. Only the intervals the app can
/// actually schedule — a quarterly bill is left to the user.
const _bands = <(Repeat, int, int, int)>[
  // (repeat, shortest gap, longest gap, unused)
  (Repeat.weekly, 6, 8, 7),
  (Repeat.monthly, 24, 38, 30),
  (Repeat.yearly, 345, 380, 365),
];

/// Something that looks like it repeats, with the entries that say so.
class FoundSubscription {
  const FoundSubscription({
    required this.key,
    required this.title,
    required this.category,
    required this.bookId,
    required this.paymentMode,
    required this.amount,
    required this.sameEveryTime,
    required this.repeat,
    required this.lastSeen,
    required this.nextExpected,
    required this.entries,
  });

  /// What the group is keyed on, so dismissing one makes it stay away.
  final String key;

  /// As it was written the last time.
  final String title;
  final String category;
  final String bookId;
  final String paymentMode;

  /// What it usually costs: the middle amount, not the average, so one
  /// odd month doesn't move it.
  final double amount;

  /// It was the very same amount every time — the mark of a real
  /// subscription rather than a bill that varies.
  final bool sameEveryTime;

  final Repeat repeat;
  final DateTime lastSeen;

  /// When the next one is expected, going by the gap it keeps.
  final DateTime nextExpected;

  /// Every entry that made the case, oldest first.
  final List<LedgerTransaction> entries;

  int get times => entries.length;

  /// What it costs over a year, for adding several up.
  double get yearly => switch (repeat) {
    Repeat.daily => amount * 365,
    Repeat.weekly => amount * 52,
    Repeat.monthly => amount * 12,
    Repeat.yearly => amount,
  };

  /// What it costs in a month, the way people compare them.
  double get monthly => yearly / 12;

  /// The day of the month it keeps to, for a monthly or yearly repeat.
  int get anchorDay => lastSeen.day;
}

/// Keys a title so the same shop is one group however it was written:
/// lower case, no digits, no punctuation, no doubled spaces.
String subscriptionKey(String title) => title
    .toLowerCase()
    .replaceAll(RegExp(r'[0-9]+'), ' ')
    .replaceAll(RegExp(r'[^a-zऀ-ॿ ]'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

double _median(List<double> values) {
  final sorted = [...values]..sort();
  final middle = sorted.length ~/ 2;
  return sorted.length.isOdd
      ? sorted[middle]
      : (sorted[middle - 1] + sorted[middle]) / 2;
}

/// Whole days from [from] to [until], ignoring the time of day.
int _daysBetween(DateTime from, DateTime until) => daysBetween(from, until);

/// [count] days on from [day], counted on the calendar.
///
/// Adding a duration would drift an hour across a daylight-saving change,
/// which is enough to name the wrong day.
DateTime _daysOn(DateTime day, int count) =>
    DateTime(day.year, day.month, day.day + count, day.hour, day.minute);

/// What repeats in [entries], most expensive over a year first.
///
/// A group has to have happened at least [minTimes] times, at a steady
/// interval, for amounts in the same neighbourhood. [ignore] holds keys
/// the user has already said no to.
List<FoundSubscription> findSubscriptions(
  Iterable<LedgerTransaction> entries, {
  DateTime? now,
  Set<String> ignore = const {},
  int minTimes = 3,
  int withinDays = 550,
}) {
  final today = now ?? DateTime.now();
  final floor = today.subtract(Duration(days: withinDays));
  final groups = <String, List<LedgerTransaction>>{};
  for (final entry in entries) {
    // Only real spending: a transfer or a loan is not a subscription, and
    // neither is an opening balance.
    if (!entry.countsAsFlow || entry.type != TransactionType.cashOut) {
      continue;
    }
    if (entry.occurredAt.isBefore(floor)) continue;
    final key = subscriptionKey(entry.title);
    if (key.length < 3 || ignore.contains(key)) continue;
    (groups[key] ??= []).add(entry);
  }

  final found = <FoundSubscription>[];
  for (final MapEntry(key: key, value: group) in groups.entries) {
    if (group.length < minTimes) continue;
    group.sort((a, b) => a.occurredAt.compareTo(b.occurredAt));

    // Two charges on the same day are one charge split, not a rhythm.
    final dates = <DateTime>[];
    for (final entry in group) {
      final day = DateTime(
        entry.occurredAt.year,
        entry.occurredAt.month,
        entry.occurredAt.day,
      );
      if (dates.isEmpty || dates.last != day) dates.add(day);
    }
    if (dates.length < minTimes) continue;

    final gaps = [
      for (var i = 1; i < dates.length; i++)
        _daysBetween(dates[i - 1], dates[i]),
    ];
    final band = _steadyBand(gaps);
    if (band == null) continue;

    final amounts = [for (final entry in group) entry.amount];
    final typical = _median(amounts);
    if (typical <= 0) continue;
    // Amounts have to be in the same neighbourhood, or it is just a shop
    // you happen to visit monthly.
    final spread = amounts.every(
      (value) => (value - typical).abs() <= typical * .25,
    );
    if (!spread) continue;

    final last = group.last;
    found.add(
      FoundSubscription(
        key: key,
        title: last.title,
        category: last.category,
        bookId: last.bookId,
        paymentMode: last.paymentMode,
        amount: (typical * 100).round() / 100,
        sameEveryTime: amounts.every((v) => (v - amounts.first).abs() < .005),
        repeat: band.$1,
        lastSeen: dates.last,
        nextExpected: _daysOn(dates.last, band.$2),
        entries: group,
      ),
    );
  }
  found.sort((a, b) => b.yearly.compareTo(a.yearly));
  return found;
}

/// The band [gaps] keeps to, with the gap to expect next — or null when
/// they keep to none.
(Repeat, int)? _steadyBand(List<int> gaps) {
  for (final (repeat, low, high, _) in _bands) {
    final matching = gaps.where((gap) => gap >= low && gap <= high).toList();
    // Most of the gaps, and never fewer than two, so three charges in a
    // row is the least that counts.
    if (matching.length < 2) continue;
    if (matching.length < (gaps.length * 2 / 3).ceil()) continue;
    final mean = matching.reduce((a, b) => a + b) / matching.length;
    return (repeat, mean.round().clamp(low, high));
  }
  return null;
}

/// What a list of subscriptions costs a month, added up.
double monthlyCost(Iterable<FoundSubscription> found) =>
    found.fold(0.0, (sum, item) => sum + item.monthly);
