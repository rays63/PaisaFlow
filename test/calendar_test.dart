import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:paisa_flow/core/calendar.dart';
import 'package:paisa_flow/core/format.dart';
import 'package:paisa_flow/data/app_store.dart';
import 'package:paisa_flow/data/insights.dart';
import 'package:paisa_flow/data/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

var _next = 0;

Map<String, Object?> _row(String title, double amount, String on) => {
  'id': 'txn_${_next++}',
  'bookId': 'nic',
  'title': title,
  'amount': amount,
  'type': 'cashOut',
  'occurredAt': '${on}T11:00:00.000',
  'createdAt': '${on}T11:00:00.000',
  'updatedAt': '${on}T11:00:00.000',
  'category': 'Food',
  'paymentMode': '',
  'notes': '',
};

Future<AppStore> _store({
  List<Map<String, Object?>> rows = const [],
  String? calendar,
}) async {
  SharedPreferences.setMockInitialValues({
    'paisaflow_calendar': ?calendar,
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
      'transactions': rows,
    }),
  });
  final store = AppStore();
  await store.load();
  return store;
}

void main() {
  setUp(() {
    // One value for the whole app; a test that changes it must not decide
    // the next one.
    appCalendar = AppCalendar.gregorian;
    appLanguage = 'en';
  });

  group('reading a day', () {
    test('a Gregorian day has one Bikram Sambat reading', () {
      appCalendar = AppCalendar.bikramSambat;
      expect(dateText('d MMM y', DateTime(2026, 12, 4)), '18 Mangsir 2083');
      expect(dateText('d MMM y', DateTime(2026, 4, 14)), '1 Baishakh 2083');
      expect(dateText('d MMM y', DateTime(2026, 7, 17)), '1 Shrawan 2083');
      expect(dateText('MMMM y', DateTime(2025, 4, 14)), 'Baishakh 2082');
    });

    test('every day of four years reads back as the day it was', () {
      // The reading walks the months by hand, so a day lost or gained at a
      // month or new-year boundary would show up here and nowhere else.
      for (
        var day = DateTime(2024);
        day.isBefore(DateTime(2028));
        day = day.add(const Duration(days: 1))
      ) {
        final bs = bsOf(day);
        final back = bs.toDateTime();
        expect(
          DateTime(back.year, back.month, back.day),
          DateTime(day.year, day.month, day.day),
          reason: '$day read as ${bs.year}-${bs.month}-${bs.day}',
        );
      }
    });

    test('the clock is carried across, whatever the phone is set to', () {
      final bs = bsOf(DateTime(2026, 12, 4, 16, 5, 30));
      expect([bs.hour, bs.minute, bs.second], [16, 5, 30]);
      expect([bs.year, bs.month, bs.day], [2083, 8, 18]);
    });

    test('Gregorian is left exactly as it was', () {
      expect(dateText('d MMM y', DateTime(2026, 12, 4)), '4 Dec 2026');
      expect(dateText('MMMM y', DateTime(2026, 12, 4)), 'December 2026');
    });

    test('digits stay Latin so a date reads beside an amount', () {
      appCalendar = AppCalendar.bikramSambat;
      appLanguage = 'ne';
      final text = dateText('d MMMM y', DateTime(2026, 12, 4));
      expect(text, contains('मंसिर'));
      expect(text, startsWith('18 '));
      expect(text, endsWith(' 2083'));
    });

    test('a weekday still reads as a weekday', () {
      appCalendar = AppCalendar.bikramSambat;
      // 4 December 2026 is a Friday.
      expect(dateText('EEEE d MMMM', DateTime(2026, 12, 4)), startsWith('Fri'));
      expect(dateText('EEE, d MMM', DateTime(2026, 12, 4)), startsWith('Fri'));
    });

    test('the time of day is untouched', () {
      appCalendar = AppCalendar.bikramSambat;
      expect(
        dateText('d MMM y · h:mm a', DateTime(2026, 12, 4, 16, 5)),
        '18 Mangsir 2083 · 4:05 PM',
      );
    });

    test('a file name is always Gregorian, whatever is on screen', () {
      appCalendar = AppCalendar.bikramSambat;
      expect(isoDate(DateTime(2026, 12, 4)), '2026-12-04');
    });
  });

  group('month arithmetic', () {
    test('a Bikram Sambat month starts on the day it really starts', () {
      appCalendar = AppCalendar.bikramSambat;
      expect(Cal.month(DateTime(2026, 12, 4)), DateTime(2026, 11, 17));
      expect(Cal.number(DateTime(2026, 12, 4)), 8);
      expect(Cal.year(DateTime(2026, 12, 4)), 2083);
      expect(Cal.dayNumber(DateTime(2026, 12, 4)), 18);
    });

    test('months are 29 to 32 days, not 28 to 31', () {
      appCalendar = AppCalendar.bikramSambat;
      final mangsir = Cal.month(DateTime(2026, 12, 4));
      expect(Cal.length(mangsir), inInclusiveRange(29, 32));
      // Every month of 2083 adds up to the year.
      var total = 0;
      var month = Cal.month(DateTime(2026, 4, 14));
      for (var i = 0; i < 12; i++) {
        total += Cal.length(month);
        month = Cal.addMonths(month, 1);
      }
      expect(total, inInclusiveRange(365, 366));
      expect(month, DateTime(2027, 4, 14));
    });

    test('stepping a month crosses the Bikram Sambat new year', () {
      appCalendar = AppCalendar.bikramSambat;
      final chaitra = Cal.month(DateTime(2026, 4, 1));
      expect(Cal.number(chaitra), 12);
      expect(Cal.number(Cal.addMonths(chaitra, 1)), 1);
      expect(Cal.year(Cal.addMonths(chaitra, 1)), 2083);
      expect(Cal.addMonths(Cal.addMonths(chaitra, 1), -1), chaitra);
    });

    test('a day number past the end of a short month is its last day', () {
      appCalendar = AppCalendar.bikramSambat;
      final mangsir = Cal.month(DateTime(2026, 12, 4));
      final last = Cal.dayOf(mangsir, 32);
      expect(Cal.dayNumber(last), Cal.length(mangsir));
    });

    test('Gregorian arithmetic is unchanged', () {
      expect(Cal.month(DateTime(2026, 12, 4)), DateTime(2026, 12));
      expect(Cal.addMonths(DateTime(2026, 12), 1), DateTime(2027, 1));
      expect(Cal.length(DateTime(2024, 2)), 29);
      expect(Cal.dayOf(DateTime(2026, 12), 4), DateTime(2026, 12, 4));
    });
  });

  group('the fiscal year', () {
    test('runs Shrawan to Asar whichever calendar is on screen', () {
      for (final calendar in AppCalendar.values) {
        appCalendar = calendar;
        final (from, until) = Cal.fiscalYear(DateTime(2026, 12, 4));
        expect(from, DateTime(2026, 7, 17), reason: '1 Shrawan 2083');
        expect(until, DateTime(2027, 7, 17), reason: '1 Shrawan 2084');
        expect(Cal.fiscalLabel(DateTime(2026, 12, 4)), '2083/84');
      }
    });

    test('a day in Asar belongs to the year that is ending', () {
      final (from, _) = Cal.fiscalYear(DateTime(2026, 7, 1));
      expect(from, DateTime(2025, 7, 17));
      expect(Cal.fiscalLabel(DateTime(2026, 7, 1)), '2082/83');
    });
  });

  group('the money month', () {
    test('follows the Bikram Sambat month', () async {
      final store = await _store(calendar: 'bikramSambat');
      expect(store.calendar, AppCalendar.bikramSambat);
      final anchor = store.periodAnchor(DateTime(2026, 12, 4));
      final (from, until) = store.periodOf(anchor);
      expect(from, DateTime(2026, 11, 17), reason: '1 Mangsir 2083');
      expect(until, DateTime(2026, 12, 16), reason: '1 Poush 2083');
    });

    test('the start day is an offset inside that month', () async {
      final store = await _store(calendar: 'bikramSambat');
      await store.setMonthStartDay(5);
      // 1 Mangsir is 17 November, so day 5 is 21 November.
      final anchor = store.periodAnchor(DateTime(2026, 12, 4));
      final (from, until) = store.periodOf(anchor);
      expect(from, DateTime(2026, 11, 21));
      expect(until, DateTime(2026, 12, 20));
      // A day before the 5th belongs to the month before.
      expect(
        store.periodAnchor(DateTime(2026, 11, 18)),
        Cal.addMonths(anchor, -1),
      );
    });

    test('switching the calendar re-anchors what a month holds', () async {
      // Mangsir 2083 runs 17 November to 15 December, so these two sit in
      // one Gregorian month but two Bikram Sambat ones.
      final store = await _store(
        rows: [
          _row('Dal bhat', 300, '2026-12-10'),
          _row('Momo', 500, '2026-12-20'),
        ],
      );
      double spentIn(DateTime when) {
        final insights = Insights(
          store.transactions,
          startDay: store.monthStartDay,
        );
        return insights
            .flow(store.periodAnchor(when))
            .spending
            .fold(0.0, (sum, b) => sum + b.amount);
      }

      expect(spentIn(DateTime(2026, 12, 20)), 800, reason: 'December');
      await store.setCalendar(AppCalendar.bikramSambat);
      expect(spentIn(DateTime(2026, 12, 10)), 300, reason: 'Mangsir alone');
      expect(spentIn(DateTime(2026, 12, 20)), 500, reason: 'Poush alone');
    });

    test('the setting is kept on this phone, not in the data', () async {
      final store = await _store(calendar: 'bikramSambat');
      expect(store.snapshot().containsKey('calendar'), isFalse);
    });
  });

  group('reading a written date back', () {
    test('a date exported in Bikram Sambat is the day it was', () {
      expect(parseBikramSambat('18 Mangsir 2083'), DateTime(2026, 12, 4));
      expect(
        parseBikramSambat('18 Mangsir 2083, 4:05 PM'),
        DateTime(2026, 12, 4, 16, 5),
      );
      expect(parseBikramSambat('18 मंसिर 2083'), DateTime(2026, 12, 4));
      expect(parseBikramSambat('1 Shrawan 2083'), DateTime(2026, 7, 17));
    });

    test('a Gregorian date falls through untouched', () {
      expect(parseBikramSambat('4 Dec 2026'), isNull);
      expect(parseBikramSambat('4 Mar 2026'), isNull);
      expect(parseBikramSambat(''), isNull);
      expect(parseBikramSambat('nonsense'), isNull);
    });

    test('a day that does not exist is refused', () {
      // Mangsir 2083 is short; 33 is nobody's day.
      expect(parseBikramSambat('30 Mangsir 2083'), isNull);
      expect(parseBikramSambat('4 Mangsir 1800'), isNull);
    });

    test('every month name round-trips through what we write', () {
      appCalendar = AppCalendar.bikramSambat;
      var day = DateTime(2026, 4, 14);
      for (var i = 0; i < 12; i++) {
        final written = dateText('d MMM y', day);
        expect(parseBikramSambat(written), day, reason: written);
        day = Cal.addMonths(day, 1);
      }
    });
  });

  group('what the calendar must not touch', () {
    test('a repeat still lands on the same day of its own month', () {
      appCalendar = AppCalendar.bikramSambat;
      final entry = RecurringEntry(
        id: 'r1',
        bookId: 'nic',
        title: 'Rent',
        amount: 15000,
        type: TransactionType.cashOut,
        category: 'Rent',
        paymentMode: '',
        repeat: Repeat.monthly,
        nextDue: DateTime(2026, 12, 4, 10),
      );
      final next = entry.following(entry.nextDue);
      expect(Cal.dayNumber(next), Cal.dayNumber(entry.nextDue));
      expect(Cal.number(next), 9, reason: 'Poush follows Mangsir');
    });

    test('an entry keeps the real instant it happened', () async {
      final store = await _store(
        calendar: 'bikramSambat',
        rows: [_row('Momo', 500, '2026-12-10')],
      );
      expect(store.transactions.single.occurredAt, DateTime(2026, 12, 10, 11));
    });
  });
}
