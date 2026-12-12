import 'package:intl/intl.dart';
import 'package:nepali_utils/nepali_utils.dart';

import 'calendar.dart';

export 'calendar.dart'
    show AppCalendar, Cal, appCalendar, daysBetween, inBikramSambat;

/// Currencies a book can be kept in. Order is the order shown in pickers.
class Currency {
  const Currency(
    this.code,
    this.symbol,
    this.name, {
    this.indianGrouping = false,
    this.cents = false,
  });

  final String code;
  final String symbol;
  final String name;

  /// Lakh/crore grouping (1,54,720) instead of thousands (154,720).
  final bool indianGrouping;

  /// Always show two decimals (dollars, euros…). Rupee and yen amounts only
  /// show them when there is a fractional part.
  final bool cents;

  String get label => '$symbol  $code · $name';

  static const npr = Currency(
    'NPR',
    'Rs',
    'Nepalese Rupee',
    indianGrouping: true,
  );

  static const all = [
    npr,
    Currency('INR', '₹', 'Indian Rupee', indianGrouping: true),
    Currency('USD', r'$', 'US Dollar', cents: true),
    Currency('EUR', '€', 'Euro', cents: true),
    Currency('GBP', '£', 'British Pound', cents: true),
    Currency('AUD', r'A$', 'Australian Dollar', cents: true),
    Currency('JPY', '¥', 'Japanese Yen'),
  ];

  static Currency of(String code) =>
      all.firstWhere((currency) => currency.code == code, orElse: () => npr);
}

final _formats = {
  for (final indian in [true, false])
    for (final whole in [true, false])
      (indian, whole): NumberFormat(
        '${indian ? '#,##,##0' : '#,##0'}${whole ? '' : '.00'}',
        'en_US',
      ),
};

/// Formats an absolute amount with the currency symbol, e.g. `Rs 1,54,720`.
///
/// Whole rupee/yen amounts drop the decimals; amounts with paisa keep two
/// places so imported statements still reconcile to the last paisa.
String money(num value, [String currency = 'NPR']) {
  final info = Currency.of(currency);
  final amount = (value.abs() * 100).round() / 100;
  final whole = !info.cents && amount == amount.roundToDouble();
  return '${info.symbol} ${_formats[(info.indianGrouping, whole)]!.format(amount)}';
}

/// `+ Rs 85,000` / `− Rs 3,460`. Uses a true minus sign as in the design.
String signedMoney(num value, [String currency = 'NPR']) =>
    '${value < 0 ? '−' : '+'} ${money(value, currency)}';

/// Balance style: no sign when positive, `− Rs 500` when negative.
String balanceMoney(num value, [String currency = 'NPR']) =>
    value < 0 ? '− ${money(value, currency)}' : money(value, currency);

/// The language dates are written in, kept in step with the setting by
/// [AppStore]. Exports stay English so the app can read them back.
String appLanguage = 'en';

final _devanagari = RegExp('[०-९]');

/// Amounts are always in Latin digits, so dates beside them are too — even
/// in Nepali, where `२५` would otherwise sit next to `Rs 1,250`.
String _latinDigits(String text) => text.replaceAllMapped(
  _devanagari,
  (match) => '${match[0]!.codeUnitAt(0) - 0x0966}',
);

/// A quoted run (`'at'`) or a run of one repeated letter (`MMM`).
final _token = RegExp(r"'[^']*'|([A-Za-z])\1*");

/// The same pattern as `intl` would read it, said the way `nepali_utils`
/// spells it. Nepali month names are short already, so `MMM` asks for the
/// whole name: `18 Mangsir 2083`, not `18 Marg 2083`.
String _bsPattern(String pattern) => pattern.replaceAllMapped(_token, (match) {
  final token = match[0]!;
  if (token.startsWith("'")) return token;
  return switch (token) {
    'MMM' => 'MMMM',
    'EEEE' => 'EEE',
    'EEE' || 'EE' || 'E' => 'EE',
    _ => token,
  };
});

/// A date written in the app's language and calendar, with Latin digits so
/// it reads beside the amounts: `25 Nov 2026`, `25 नोभेम्बर 2026`, or in
/// Bikram Sambat `10 Poush 2083` / `10 पौष 2083`.
String dateText(String pattern, DateTime date) {
  if (bsFor(date)) {
    final english = appLanguage == 'en';
    final text = _latinDigits(
      NepaliDateFormat(
        _bsPattern(pattern),
        english ? Language.english : Language.nepali,
      ).format(bsOf(date)),
    );
    // `nepali_utils` writes "4:05 pm"; the rest of the app writes "4:05 PM".
    return english
        ? text.replaceAll(' am', ' AM').replaceAll(' pm', ' PM')
        : text;
  }
  // English needs no locale data loaded, so dates still read in a plain
  // unit test that never started the app.
  if (appLanguage == 'en') return DateFormat(pattern).format(date);
  return _latinDigits(DateFormat(pattern, appLanguage).format(date));
}

/// `2026-12-04`, always Gregorian: for file names and anything else a
/// machine reads back. Never shown as a date the user is meant to read.
String isoDate(DateTime date) => DateFormat('yyyy-MM-dd').format(date);

String timeLabel(DateTime date) => dateText('h:mm a', date);

String initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
  if (parts.isEmpty) return 'PF';
  return parts.take(2).map((p) => p[0].toUpperCase()).join();
}

bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
