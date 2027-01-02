import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Amounts are whole minor units. How many decimals a currency has comes from
/// the server with each amount, because it is not always two (OMR has three).
String formatMoney(
  BuildContext context,
  int minor,
  String currency,
  int decimals,
) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  // Split into whole and rest, so large amounts never pass through a double.
  final scale = _scale(decimals);
  final whole = NumberFormat.decimalPattern(locale)
      .format(minor.abs() ~/ scale);
  final point = NumberFormat.decimalPattern(locale).symbols.DECIMAL_SEP;
  final rest = decimals == 0
      ? ''
      : '$point${'${minor.abs() % scale}'.padLeft(decimals, '0')}';
  // Kept left to right as one piece inside Arabic text.
  return '\u2066${minor < 0 ? '−' : ''}$currency $whole$rest\u2069';
}

/// The plain text for an amount field: "12.50".
String moneyInput(int minor, int decimals) {
  final scale = _scale(decimals);
  return decimals == 0
      ? '$minor'
      : '${minor ~/ scale}.${'${minor % scale}'.padLeft(decimals, '0')}';
}

/// Reads a typed amount into minor units, in Western, Arabic, Hindi or
/// Malayalam digits. Null when it is not clearly one positive amount, such as
/// "1,234" in a currency with two decimals: better to ask than to guess.
int? parseMoney(String text, int decimals) {
  final buffer = StringBuffer();
  for (final c in text.trim().runes) {
    final digit = switch (c) {
      >= 0x30 && <= 0x39 => c - 0x30,
      >= 0x660 && <= 0x669 => c - 0x660,
      >= 0x6F0 && <= 0x6F9 => c - 0x6F0,
      >= 0x966 && <= 0x96F => c - 0x966,
      >= 0xD66 && <= 0xD6F => c - 0xD66,
      _ => null,
    };
    if (digit != null) {
      buffer.write(digit);
    } else if (c == 0x2E || c == 0x2C || c == 0x66B) {
      buffer.write('.');
    } else {
      return null;
    }
  }
  final m = RegExp(r'^(\d{1,10})(?:\.(\d*))?$').firstMatch('$buffer');
  if (m == null) return null;
  final rest = m.group(2) ?? '';
  if (rest.length > decimals) return null;
  final minor =
      int.parse(m.group(1)!) * _scale(decimals) +
      (decimals == 0 ? 0 : int.parse(rest.padRight(decimals, '0')));
  return minor > 0 ? minor : null;
}

int _scale(int decimals) => switch (decimals) {
  0 => 1,
  1 => 10,
  2 => 100,
  _ => 1000,
};
