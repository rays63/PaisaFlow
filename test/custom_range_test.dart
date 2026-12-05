import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_flow/core/format.dart';
import 'package:paisa_flow/data/insights.dart';
import 'package:paisa_flow/data/models.dart';

var _next = 0;

LedgerTransaction _row(
  double amount,
  DateTime on, {
  TransactionType type = TransactionType.cashOut,
  String category = 'Food',
}) => LedgerTransaction(
  id: 'txn_${_next++}',
  bookId: 'nic',
  title: 'Entry',
  amount: amount,
  type: type,
  occurredAt: on,
  createdAt: on,
  updatedAt: on,
  category: category,
  paymentMode: 'QR',
  notes: '',
  goalId: null,
  runningBalance: 0,
  externalReference: '',
  statementBalance: null,
  sequence: 0,
  importSource: '',
);

void main() {
  setUp(() {
    appCalendar = AppCalendar.gregorian;
    appLanguage = 'en';
    transfersCountAsSpending = false;
  });

  group('a span the user picked', () {
    test('both end days are counted', () {
      final trend = Insights([
        _row(100, DateTime(2026, 12, 1, 9)),
        _row(200, DateTime(2026, 12, 7, 23, 30)),
        _row(999, DateTime(2026, 11, 30, 23)),
        _row(999, DateTime(2026, 12, 8)),
      ]).trendBetween(DateTime(2026, 12, 1), DateTime(2026, 12, 7));
      expect(trend.spending, 300, reason: 'the 30th and the 8th are outside');
      expect(trend.buckets.first.start, DateTime(2026, 12, 1));
      expect(trend.buckets.last.end, DateTime(2026, 12, 8));
    });

    test('a week is a bar a day', () {
      final trend = Insights(
        const [],
      ).trendBetween(DateTime(2026, 12, 1), DateTime(2026, 12, 7));
      expect(trend.buckets, hasLength(7));
      expect(trend.buckets.every((b) => b.kind == BucketKind.span), isTrue);
      expect(trend.buckets.map((b) => b.label).first, '1');
      expect(trend.buckets.last.label, '7');
    });

    test('a couple of months is a bar a week', () {
      final trend = Insights(
        const [],
      ).trendBetween(DateTime(2026, 10, 1), DateTime(2026, 11, 14));
      expect(trend.buckets, hasLength(7));
      expect(trend.buckets.first.label, '1 Oct');
      expect(
        trend.buckets[1].start.difference(trend.buckets[0].start).inDays,
        7,
      );
    });

    test('half a year is a bar a month', () {
      final trend = Insights(
        const [],
      ).trendBetween(DateTime(2026, 6, 1), DateTime(2026, 11, 30));
      expect(trend.buckets, hasLength(6));
      expect(trend.buckets.map((b) => b.label), [
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
      ]);
    });

    test('a long span never draws more bars than the chart can hold', () {
      for (final years in [2, 5, 20]) {
        final trend = Insights(
          const [],
        ).trendBetween(DateTime(2026, 1, 1), DateTime(2026 + years, 1, 1));
        expect(
          trend.buckets.length,
          lessThanOrEqualTo(8),
          reason: '$years years',
        );
        expect(trend.buckets.first.start, DateTime(2026, 1, 1));
        expect(trend.buckets.last.end, DateTime(2026 + years, 1, 2));
      }
    });

    test('one day is one bar, not none', () {
      final trend = Insights([
        _row(450, DateTime(2026, 12, 5, 14)),
      ]).trendBetween(DateTime(2026, 12, 5), DateTime(2026, 12, 5));
      expect(trend.buckets, hasLength(1));
      expect(trend.spending, 450);
    });

    test('dates the wrong way round still give something readable', () {
      final trend = Insights(
        const [],
      ).trendBetween(DateTime(2026, 12, 10), DateTime(2026, 12, 1));
      expect(trend.buckets, hasLength(1));
      expect(
        trend.buckets.single.end.isAfter(trend.buckets.single.start),
        isTrue,
      );
    });

    test('the buckets touch without gaps or overlaps', () {
      final trend = Insights(
        const [],
      ).trendBetween(DateTime(2026, 3, 11), DateTime(2026, 9, 27));
      for (var i = 1; i < trend.buckets.length; i++) {
        expect(trend.buckets[i].start, trend.buckets[i - 1].end);
      }
    });

    test('income and spending are split as they are for a preset', () {
      final trend = Insights([
        _row(
          68000,
          DateTime(2026, 12, 2),
          type: TransactionType.cashIn,
          category: 'Salary',
        ),
        _row(6200, DateTime(2026, 12, 3), category: 'Groceries'),
        _row(240, DateTime(2026, 12, 4), category: 'Chiya'),
      ]).trendBetween(DateTime(2026, 12, 1), DateTime(2026, 12, 7));
      expect(trend.income, 68000);
      expect(trend.spending, 6440);
      expect(trend.categories.first.name, 'Groceries');
      expect(trend.savedRate, closeTo(.905, .001));
    });

    test('money only moved is left out, as everywhere else', () {
      final trend = Insights([
        _row(9000, DateTime(2026, 12, 3), category: 'Transfer'),
        _row(500, DateTime(2026, 12, 3), category: 'Food'),
      ]).trendBetween(DateTime(2026, 12, 1), DateTime(2026, 12, 7));
      expect(trend.spending, 500);
    });

    test('a number of months back ends today and starts whole', () {
      final insights = Insights(const [], now: DateTime(2026, 12, 5, 16));
      final trend = insights.trendMonths(6);
      expect(trend.buckets.first.start, DateTime(2026, 7, 1));
      expect(trend.buckets.last.end, DateTime(2026, 12, 6));
      expect(trend.buckets.map((b) => b.label), [
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ]);
    });

    test('one month back is this month so far', () {
      final trend = Insights([
        _row(450, DateTime(2026, 12, 3)),
        _row(900, DateTime(2026, 11, 28)),
      ], now: DateTime(2026, 12, 5)).trendMonths(1);
      expect(trend.buckets.first.start, DateTime(2026, 12, 1));
      expect(trend.spending, 450, reason: 'November is a month back');
    });

    test('eight months is still a bar a month', () {
      final trend = Insights(
        const [],
        now: DateTime(2026, 12, 5),
      ).trendMonths(8);
      expect(trend.buckets, hasLength(8));
      expect(trend.buckets.first.label, 'May');
    });

    test('a long count stays inside what the chart can draw', () {
      for (final months in [9, 12, 24, 60]) {
        final trend = Insights(
          const [],
          now: DateTime(2026, 12, 5),
        ).trendMonths(months);
        expect(
          trend.buckets.length,
          lessThanOrEqualTo(8),
          reason: '$months months',
        );
        expect(trend.buckets.last.end, DateTime(2026, 12, 6));
      }
    });

    test('zero or less is read as this month', () {
      final trend = Insights(
        const [],
        now: DateTime(2026, 12, 5),
      ).trendMonths(0);
      expect(trend.buckets.first.start, DateTime(2026, 12, 1));
    });

    test('months follow the calendar on screen', () {
      appCalendar = AppCalendar.bikramSambat;
      final trend = Insights(
        const [],
        now: DateTime(2026, 12, 5),
      ).trendMonths(3);
      // 5 December 2026 is 19 Mangsir 2083; three months back is Asoj.
      expect(trend.buckets.map((b) => b.label), [
        'Ashwin',
        'Kartik',
        'Mangsir',
      ]);
    });

    test('labels follow the calendar on screen', () {
      appCalendar = AppCalendar.bikramSambat;
      final trend = Insights(
        const [],
      ).trendBetween(DateTime(2026, 6, 1), DateTime(2026, 11, 30));
      expect(trend.buckets.first.label, 'Jestha');
    });
  });
}
