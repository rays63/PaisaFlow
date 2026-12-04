import 'package:flutter/services.dart';

/// The largest amount the app accepts: 99,99,99,99,999.99. Big enough for
/// any personal or shop ledger, and far below where totals lose precision
/// or overflow when formatted.
const maxAmount = 99999999999.99;

/// Digits before the decimal point allowed by [maxAmount].
const maxAmountDigits = 11;

/// Keeps an amount field to a valid number while typing: digits, one ".",
/// at most 2 decimals and [maxAmountDigits] digits before the point.
/// Commas (from pasting "1,250") are dropped. An edit that would break these
/// rules is ignored, so "1.1.1" can't be typed.
class AmountInputFormatter extends TextInputFormatter {
  const AmountInputFormatter({this.decimals = true, this.indian = true});

  /// False for whole numbers only (e.g. a budget or a goal target).
  final bool decimals;

  /// Lakh grouping (1,20,000) as Nepal and India write it; false gives
  /// thousands (120,000) for the other currencies.
  final bool indian;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll(',', '');
    final pattern = decimals
        ? RegExp('^\\d{0,$maxAmountDigits}(\\.\\d{0,2})?\$')
        : RegExp('^\\d{0,$maxAmountDigits}\$');
    if (!pattern.hasMatch(text)) return oldValue;
    final grouped = groupDigits(text, indian: indian);
    // Keep the caret where the typing left it: after the same number of
    // digits, wherever the separators have landed.
    final caret = newValue.selection.baseOffset.clamp(0, newValue.text.length);
    final typed = newValue.text.substring(0, caret).replaceAll(',', '').length;
    var seen = 0;
    var offset = typed == 0 ? 0 : grouped.length;
    for (var i = 0; i < grouped.length && typed > 0; i++) {
      if (grouped[i] != ',') seen++;
      if (seen == typed) {
        offset = i + 1;
        break;
      }
    }
    return TextEditingValue(
      text: grouped,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}

/// Puts the separators into a plain number as it is typed: `1,20,000.50`
/// in lakh style, `120,000.50` otherwise.
String groupDigits(String text, {bool indian = true}) {
  final dot = text.indexOf('.');
  final whole = dot == -1 ? text : text.substring(0, dot);
  final rest = dot == -1 ? '' : text.substring(dot);
  if (whole.length <= 3) return '$whole$rest';
  final head = whole.substring(0, whole.length - 3);
  final step = indian ? 2 : 3;
  final parts = <String>[];
  var i = head.length;
  while (i > step) {
    parts.insert(0, head.substring(i - step, i));
    i -= step;
  }
  parts.insert(0, head.substring(0, i));
  return '${parts.join(',')},${whole.substring(whole.length - 3)}$rest';
}

/// Why an amount can't be saved.
enum AmountProblem { empty, invalid, zero, tooLarge }

/// Reads a typed amount: the value, or what's wrong with it.
({double? value, AmountProblem? problem}) readAmount(
  String text, {
  bool allowZero = false,
}) {
  final clean = text.replaceAll(',', '').trim();
  if (clean.isEmpty) return (value: null, problem: AmountProblem.empty);
  if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(clean)) {
    return (value: null, problem: AmountProblem.invalid);
  }
  final value = double.parse(clean);
  if (value > maxAmount) return (value: null, problem: AmountProblem.tooLarge);
  if (value <= 0 && !allowZero) {
    return (value: null, problem: AmountProblem.zero);
  }
  return (value: value, problem: null);
}

/// An amount as it belongs in an input field: grouped digits, decimals
/// only when there are any. `1250.5` → `1,250.50`, `1250` → `1,250`.
String plainAmount(double value) => groupDigits(
  value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(2),
);
