import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _harness(TargetPlatform platform, Widget child) => MaterialApp(
  theme: ThemeData(platform: platform),
  home: Scaffold(
    body: Column(
      children: [
        child,
        const SizedBox(height: 200, width: 400, child: Text('Outside')),
      ],
    ),
  ),
);

void main() {
  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('touching outside the phone field closes the keyboard on ${platform.name}', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _harness(platform, PhoneNumberField(controller: controller, placeholder: 'Phone', autofocus: true)),
      );
      await tester.pump();
      expect(tester.testTextInput.isVisible, isTrue);

      await tester.tap(find.text('Outside'));
      await tester.pump();

      expect(tester.testTextInput.isVisible, isFalse);
    });

    testWidgets('touching outside the code boxes closes the keyboard on ${platform.name}', (tester) async {
      final controller = AmansiOtpInputController();
      await tester.pumpWidget(
        _harness(platform, AmansiOtpInput(length: 4, controller: controller, onCompleted: (_) {})),
      );
      await tester.pump();
      expect(tester.testTextInput.isVisible, isTrue);

      await tester.tap(find.text('Outside'));
      await tester.pump();
      expect(tester.testTextInput.isVisible, isFalse);

      await tester.tapAt(tester.getCenter(find.byType(AmansiOtpInput)));
      await tester.pump();
      expect(tester.testTextInput.isVisible, isTrue);
    });
  }
}
