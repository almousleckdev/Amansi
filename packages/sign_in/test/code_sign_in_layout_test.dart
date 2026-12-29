import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sign_in_test_app.dart';

void main() {
  testWidgets('four digits send the code and the number stays partly hidden', (tester) async {
    final codes = <String>[];
    await pumpSignIn(
      tester,
      CodeSignInLayout(
        phoneNumber: '+22370000001',
        controller: AmansiOtpInputController(),
        onCode: codes.add,
        onResend: () {},
      ),
    );

    await tester.enterText(find.byType(TextField), '1234');
    await tester.pump();

    expect(codes, ['1234']);
    expect(find.text('Code envoyé au +223 70****01'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a new code can be asked for after one minute', (tester) async {
    var resent = 0;
    await pumpSignIn(
      tester,
      CodeSignInLayout(
        phoneNumber: '+22370000001',
        controller: AmansiOtpInputController(),
        onCode: (_) {},
        onResend: () => resent++,
      ),
      locale: const Locale('en'),
    );
    expect(find.text('Resend in 60s'), findsOneWidget);

    for (var second = 0; second < 61; second++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.tap(find.text('Resend code'));

    expect(resent, 1);
    await tester.pumpWidget(const SizedBox());
  });
}
