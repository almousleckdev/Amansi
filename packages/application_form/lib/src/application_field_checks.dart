import 'package:amansi_design_system/amansi_design_system.dart';

class ApplicationFieldChecks {
  const ApplicationFieldChecks._();

  static const _shortestText = 2;
  static const _shortestReference = 4;

  static final _personName = RegExp(r"^[\p{L}\p{M}\s'’.-]+$", unicode: true);
  static final _letter = RegExp(r'\p{L}', unicode: true);
  static final _reference = RegExp(r'^[\p{L}\d\s/.-]+$', unicode: true);
  static final _letterOrDigit = RegExp(r'[\p{L}\d]', unicode: true);
  static final _digit = RegExp(r'\d');
  static final _spaces = RegExp(r'\s');
  static final _international = RegExp(r'^\+[1-9]\d{7,14}$');

  static bool isText(String value) => value.trim().length >= _shortestText;

  static bool isPersonName(String value) =>
      _personName.hasMatch(value.trim()) && _letter.allMatches(value).length >= _shortestText;

  static bool isReferenceNumber(String value) =>
      _reference.hasMatch(value.trim()) &&
      _digit.hasMatch(value) &&
      _letterOrDigit.allMatches(value).length >= _shortestReference;

  static bool isContactPhone(String value) {
    final number = value.replaceAll(_spaces, '');
    return number.startsWith(maliCountryCode)
        ? isValidMaliPhoneDigits(localDigitsOf(number))
        : isValidMaliPhoneDigits(number) || _international.hasMatch(number);
  }
}
