import 'package:flutter/services.dart';

class MaliPhoneInputFormatter extends TextInputFormatter {
  const MaliPhoneInputFormatter();

  static const localLength = 8;
  static const _countryDigits = '223';

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > localLength && digits.startsWith('00')) {
      digits = digits.substring(2);
    }
    if (digits.length > localLength && digits.startsWith(_countryDigits)) {
      digits = digits.substring(_countryDigits.length);
    }
    if (digits.length > localLength) {
      digits = digits.substring(0, localLength);
    }
    return TextEditingValue(text: digits, selection: TextSelection.collapsed(offset: digits.length));
  }
}
