import 'package:flutter/services.dart';

/// Keeps only the local 8-digit Kuwaiti number: digits only, no country code
/// and never starting with 0.
class KuwaitPhoneInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');

    if (digits.startsWith('00965')) {
      digits = digits.substring(5);
    } else if (digits.startsWith('965') && digits.length > 8) {
      digits = digits.substring(3);
    }

    while (digits.startsWith('0')) {
      digits = digits.substring(1);
    }

    if (digits.length > 8) {
      digits = digits.substring(0, 8);
    }

    return TextEditingValue(
      text: digits,
      selection: TextSelection.collapsed(offset: digits.length),
    );
  }
}
