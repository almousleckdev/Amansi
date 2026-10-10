import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

TextEditingValue _format(String input) =>
    const MaliPhoneInputFormatter().formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: input));

void main() {
  test('keeps only digits', () {
    expect(_format('70 00-00.01').text, '70000001');
  });

  test('stops at the eight digits of a Malian number', () {
    expect(_format('700000019999').text, '70000001');
  });

  test('a pasted number with the country code keeps the local part', () {
    expect(_format('+223 70 00 00 01').text, '70000001');
    expect(_format('00223 70000001').text, '70000001');
  });

  test('places the cursor at the end', () {
    expect(_format('7000').selection.baseOffset, 4);
  });

  test('a Malian number has exactly eight digits', () {
    expect(isValidMaliPhoneDigits('70000001'), isTrue);
    expect(isValidMaliPhoneDigits('7000000'), isFalse);
    expect(isValidMaliPhoneDigits('700000012'), isFalse);
    expect(isValidMaliPhoneDigits('7000000a'), isFalse);
  });
}
