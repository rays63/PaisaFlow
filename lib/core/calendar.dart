/// Which calendar the app counts and writes dates in.
///
/// Nothing is ever *stored* in Bikram Sambat. The ledger, backups, exports
/// and the CSV all keep ISO Gregorian dates, so a file written today still
/// reads the same in ten years and on a phone set to the other calendar.
/// This is a reading of the same instants, nothing more.
library;

import 'package:nepali_utils/nepali_utils.dart';

enum AppCalendar { gregorian, bikramSambat }

/// The calendar dates are read in, kept in step with the setting by
/// `AppStore`. The twin of `appLanguage` in `format.dart`.
AppCalendar appCalendar = AppCalendar.gregorian;

bool get inBikramSambat => appCalendar == AppCalendar.bikramSambat;

/// Earliest and latest Gregorian days that have a Bikram Sambat reading in
/// the table (1970–2250 BS). Dates outside fall back to Gregorian so the
/// app never throws on a stray year.
final _bsFrom = DateTime(1913, 4, 13);
final _bsUntil = DateTime(2193, 4, 13);

bool _convertible(DateTime when) =>
    !when.isBefore(_bsFrom) && when.isBefore(_bsUntil);

/// True when [when] should be read in Bikram Sambat.
bool bsFor(DateTime when) => inBikramSambat && _convertible(when);

/// Whole days from [from] to [until], ignoring the time of day.
///
/// Counted in UTC, where a day is always 24 hours. Subtracting two local
/// times gives 23 or 25 hours across a daylight-saving change, and `inDays`
/// then rounds a whole day away — so a phone in Sydney would say an account
/// was last valued 34 days ago when it was 35, and the spending pace would
/// be a day behind twice a year. Nepal never changes its clocks, which is
/// why this only ever shows up abroad.
int daysBetween(DateTime from, DateTime until) => DateTime.utc(
  until.year,
  until.month,
  until.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// The first day of Bikram Sambat [year], as a UTC day.
///
/// `toDateTime()` is plain field arithmetic over the package's own table,
/// so it says the same thing on every phone.
DateTime _newYear(int year) {
  final at = NepaliDateTime(year, 1, 1).toDateTime();
  return DateTime.utc(at.year, at.month, at.day);
}

/// The Bikram Sambat reading of a day on the phone's own clock.
///
/// The package's `toNepaliDateTime()` cannot be used for this. It reads the
/// *instant* in Nepal time — `toUtc().add(5:45)` — so on a phone set to New
/// York an entry written at 9 pm would be read as the next day at 7:45 am.
/// It then counts the days since 1913 with local `DateTime`s, which is a
/// whole number of days only where the zone has not moved since: under
/// daylight saving the count comes up an hour short and loses a day. The
/// package carries a correction for exactly one zone, Kathmandu, which is
/// why none of this shows up on a phone in Nepal.
///
/// So the day is counted in UTC, where every day is 24 hours, and walked
/// through the package's own month lengths. The clock is carried across
/// untouched: a date reads as the day the phone wrote it, in Kathmandu and
/// in Sydney alike.
NepaliDateTime bsOf(DateTime when) {
  final target = DateTime.utc(when.year, when.month, when.day);
  // Baisakh starts in mid-April, so the year is Gregorian + 56 or + 57.
  var year = (when.month < 4 ? when.year + 56 : when.year + 57).clamp(
    1970,
    2250,
  );
  while (year > 1970 && target.isBefore(_newYear(year))) {
    year--;
  }
  while (year < 2250 && !target.isBefore(_newYear(year + 1))) {
    year++;
  }

  var left = target.difference(_newYear(year)).inDays;
  var month = 1;
  while (month < 12 && left >= NepaliDateTime(year, month).totalDays) {
    left -= NepaliDateTime(year, month).totalDays;
    month++;
  }
  return NepaliDateTime(
    year,
    month,
    left + 1,
    when.hour,
    when.minute,
    when.second,
    when.millisecond,
    when.microsecond,
  );
}

DateTime _ad(int year, int month, int day) {
  final at = NepaliDateTime(year, month, day).toDateTime();
  return DateTime(at.year, at.month, at.day);
}

/// Month arithmetic in whichever calendar is switched on.
///
/// A *month anchor* is always a plain [DateTime]: midnight on the first day
/// of that month. In Gregorian that is 1 December; in Bikram Sambat it is
/// whichever Gregorian day 1 Mangsir happens to land on. Every caller works
/// in anchors, so the rest of the app never has to know which calendar is
/// running.
class Cal {
  const Cal._();

  /// The anchor of the month [when] falls in.
  static DateTime month(DateTime when) {
    if (!bsFor(when)) return DateTime(when.year, when.month);
    final bs = bsOf(when);
    return _ad(bs.year, bs.month, 1);
  }

  /// [anchor] moved [count] months (negative moves back).
  static DateTime addMonths(DateTime anchor, int count) {
    if (count == 0) return month(anchor);
    if (!bsFor(anchor)) {
      return DateTime(anchor.year, anchor.month + count);
    }
    final bs = bsOf(anchor);
    final zero = bs.year * 12 + (bs.month - 1) + count;
    final year = zero ~/ 12;
    final shifted = DateTime(year, 1);
    // Outside the table there is nothing to convert to; fall back rather
    // than throw.
    if (year < 1970 || year > 2250) return shifted;
    return _ad(year, zero % 12 + 1, 1);
  }

  /// Day number [day] inside [anchor]'s month, as a real date. [day] is
  /// clamped to the month's length, so a 31st in a 29-day Mangsir still
  /// lands inside the month.
  static DateTime dayOf(DateTime anchor, int day) {
    final at = day.clamp(1, length(anchor));
    if (!bsFor(anchor)) return DateTime(anchor.year, anchor.month, at);
    final bs = bsOf(anchor);
    return _ad(bs.year, bs.month, at);
  }

  /// How many days [anchor]'s month has (29–32 in Bikram Sambat).
  static int length(DateTime anchor) {
    if (!bsFor(anchor)) {
      return DateTime(anchor.year, anchor.month + 1, 0).day;
    }
    final bs = bsOf(anchor);
    return NepaliDateTime(bs.year, bs.month).totalDays;
  }

  /// The month's number, 1–12, in the running calendar.
  static int number(DateTime anchor) =>
      bsFor(anchor) ? bsOf(anchor).month : anchor.month;

  /// The year the month belongs to, in the running calendar.
  static int year(DateTime anchor) =>
      bsFor(anchor) ? bsOf(anchor).year : anchor.year;

  /// Day of the month [when] is, in the running calendar.
  static int dayNumber(DateTime when) =>
      bsFor(when) ? bsOf(when).day : when.day;

  /// Whole months from [from]'s month to [until]'s, signed.
  static int monthsBetween(DateTime from, DateTime until) {
    if (!inBikramSambat || !_convertible(from) || !_convertible(until)) {
      return (until.year - from.year) * 12 + (until.month - from.month);
    }
    final a = bsOf(from), b = bsOf(until);
    return (b.year - a.year) * 12 + (b.month - a.month);
  }

  /// The quarter [anchor] falls in, 1–4, and the anchor it starts at.
  static DateTime quarter(DateTime anchor) =>
      addMonths(month(anchor), -((number(anchor) - 1) % 3));

  /// Nepal's fiscal year runs Shrawan (month 4) to the end of Asar. It is
  /// defined in Bikram Sambat whichever calendar the app is showing, so
  /// this always converts.
  ///
  /// Returns the first day (inclusive) and the day after the last
  /// (exclusive) of the fiscal year containing [when].
  static (DateTime, DateTime) fiscalYear(DateTime when) {
    if (!_convertible(when)) {
      return (DateTime(when.year, 7, 16), DateTime(when.year + 1, 7, 16));
    }
    final bs = bsOf(when);
    final start = bs.month >= 4 ? bs.year : bs.year - 1;
    return (_ad(start, 4, 1), _ad(start + 1, 4, 1));
  }

  /// `2082/83`, the way a Nepali fiscal year is written.
  static String fiscalLabel(DateTime when) {
    if (!_convertible(when)) {
      return '${when.year}/${(when.year + 1) % 100}';
    }
    final bs = bsOf(when);
    final start = bs.month >= 4 ? bs.year : bs.year - 1;
    return '$start/${(start + 1) % 100}';
  }
}

/// Every spelling `nepali_utils` writes a Bikram Sambat month in, in both
/// scripts, mapped back to its number. Matched whole, never by prefix, so
/// `Mar` stays March and does not become Marga.
const _bsMonthNames = <String, int>{
  'baishakh': 1,
  'baisak': 1,
  'bai': 1,
  'बैशाख': 1,
  'बै': 1,
  'jestha': 2,
  'jeth': 2,
  'jes': 2,
  'जेष्ठ': 2,
  'जेठ': 2,
  'जे': 2,
  'ashadh': 3,
  'asar': 3,
  'आषाढ': 3,
  'असार': 3,
  'अ': 3,
  'shrawan': 4,
  'saun': 4,
  'shr': 4,
  'श्रावण': 4,
  'साउन': 4,
  'श्रा': 4,
  'bhadra': 5,
  'bhadau': 5,
  'bha': 5,
  'भाद्र': 5,
  'भदौ': 5,
  'भा': 5,
  'ashwin': 6,
  'asoj': 6,
  'ash': 6,
  'आश्विन': 6,
  'असोज': 6,
  'आ': 6,
  'kartik': 7,
  'kar': 7,
  'कार्तिक': 7,
  'कात्तिक': 7,
  'का': 7,
  'mangsir': 8,
  'marga': 8,
  'marg': 8,
  'मंसिर': 8,
  'मार्ग': 8,
  'मं': 8,
  'poush': 9,
  'pus': 9,
  'pou': 9,
  'पौष': 9,
  'पुस': 9,
  'पौ': 9,
  'magh': 10,
  'mag': 10,
  'माघ': 10,
  'मा': 10,
  'falgun': 11,
  'fagun': 11,
  'fal': 11,
  'फाल्गुण': 11,
  'फागुन': 11,
  'फा': 11,
  'chaitra': 12,
  'chait': 12,
  'cha': 12,
  'चैत्र': 12,
  'चैत': 12,
  'चै': 12,
};

final _bsWritten = RegExp(
  r'^\s*(\d{1,2})\s+([^\s,\d]+)\s+(\d{4})'
  r'(?:\s*,\s*(\d{1,2}):(\d{2})(?:\s*([AaPp])\.?[Mm]\.?)?)?\s*$',
  unicode: true,
);

/// A date written in Bikram Sambat — `18 Mangsir 2083, 4:05 PM`, or the
/// same in Devanagari — read back as the real day it was.
///
/// Null for anything else, so a Gregorian `4 Dec 2026` falls through to the
/// ordinary parser untouched. This is what lets a report exported while the
/// app was set to Bikram Sambat be imported again.
DateTime? parseBikramSambat(String text) {
  final match = _bsWritten.firstMatch(text);
  if (match == null) return null;
  final month = _bsMonthNames[match[2]!.toLowerCase()];
  if (month == null) return null;
  final year = int.parse(match[3]!);
  if (year < 1970 || year > 2250) return null;
  final day = int.parse(match[1]!);
  if (day < 1 || day > NepaliDateTime(year, month).totalDays) return null;
  var hour = int.tryParse(match[4] ?? '') ?? 0;
  final minute = int.tryParse(match[5] ?? '') ?? 0;
  final half = match[6]?.toLowerCase();
  if (half == 'p' && hour < 12) hour += 12;
  if (half == 'a' && hour == 12) hour = 0;
  final at = NepaliDateTime(year, month, day).toDateTime();
  return DateTime(at.year, at.month, at.day, hour, minute);
}
