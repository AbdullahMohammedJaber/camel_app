import 'package:flutter/services.dart';
import 'package:camel_market/core/data/response/country/country_response.dart';

/// Keeps a local phone number of [country]: digits only (Arabic digits
/// become Latin), no leading zero, no country code even when pasted as
/// 00966… / 966…, at most `phoneLength` digits.
class CountryPhoneInputFormatter extends TextInputFormatter {
  final Country country;

  CountryPhoneInputFormatter(this.country);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = normalize(newValue.text, country);
    return TextEditingValue(
      text: digits,
      selection: TextSelection.collapsed(offset: digits.length),
    );
  }

  static String normalize(String input, Country country) {
    var digits = latinDigits(input).replaceAll(RegExp(r'\D'), '');
    final code = country.phoneCodeDigits;

    if (code.isNotEmpty) {
      if (digits.startsWith('00$code')) {
        digits = digits.substring(code.length + 2);
      } else if (digits.startsWith(code) &&
          digits.length > country.phoneLength) {
        digits = digits.substring(code.length);
      }
    }

    while (digits.startsWith('0')) {
      digits = digits.substring(1);
    }

    if (country.phoneLength > 0 && digits.length > country.phoneLength) {
      digits = digits.substring(0, country.phoneLength);
    }
    return digits;
  }

  /// ٠-٩ and ۰-۹ to 0-9.
  static String latinDigits(String input) {
    final buffer = StringBuffer();
    for (final unit in input.runes) {
      if (unit >= 0x0660 && unit <= 0x0669) {
        buffer.writeCharCode(0x30 + unit - 0x0660);
      } else if (unit >= 0x06F0 && unit <= 0x06F9) {
        buffer.writeCharCode(0x30 + unit - 0x06F0);
      } else {
        buffer.writeCharCode(unit);
      }
    }
    return buffer.toString();
  }
}
