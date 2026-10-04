import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  group('local digits', () {
    test('drops the Mali country code', () {
      expect(localDigitsOf('+22370000001'), '70000001');
    });

    test('leaves other numbers untouched and an absent number empty', () {
      expect(localDigitsOf('+33612345678'), '+33612345678');
      expect(localDigitsOf(null), '');
    });
  });

  group('masked local digits', () {
    test('shows the first two and the last two digits without the country code', () {
      expect(maskedLocalDigits('+22370000001'), '70****01');
    });

    test('hides as many digits as there are in the middle', () {
      expect(maskedLocalDigits('+2237000000012'), '70******12');
      expect(maskedLocalDigits('+2237000000'), '70***00');
    });

    test('never shows the country code or the full number', () {
      final masked = maskedLocalDigits('+22370000001');

      expect(masked, isNot(contains('+223')));
      expect(masked, isNot(contains('70000001')));
    });

    test('a number of four digits or fewer is not hidden', () {
      expect(maskedLocalDigits('+2237000'), '7000');
      expect(maskedLocalDigits(null), '');
    });
  });

  testWidgets('the phone field shows the country code by default', (tester) async {
    await tester.pumpWidget(
      _harness(PhoneNumberField(controller: TextEditingController(), placeholder: '70 00 00 00')),
    );

    expect(find.text(maliCountryCode), findsOneWidget);
  });

  testWidgets('the phone field can leave the country code out', (tester) async {
    await tester.pumpWidget(
      _harness(
        PhoneNumberField(controller: TextEditingController(), placeholder: '70 00 00 00', showCountryCode: false),
      ),
    );

    expect(find.text(maliCountryCode), findsNothing);
    expect(find.byIcon(Icons.chevron_right), findsNothing);
    expect(find.byType(TextField), findsOneWidget);
  });
}
