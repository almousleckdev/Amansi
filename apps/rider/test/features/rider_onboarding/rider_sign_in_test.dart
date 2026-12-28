import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/network/api_exception.dart';
import 'package:rider_app/core/providers/network_providers.dart';
import 'package:rider_app/features/rider_onboarding/presentation/screens/steps/otp_verify_step.dart';
import 'package:rider_app/features/rider_onboarding/presentation/screens/steps/password_login_step.dart';
import 'package:rider_app/features/rider_onboarding/presentation/screens/steps/phone_entry_step.dart';
import 'package:rider_app/l10n/generated/app_localizations.dart';

import '../../support/failing_driver_auth_repository.dart';

Widget _host(Widget home, ApiException error) => ProviderScope(
  overrides: [driverAuthRepositoryProvider.overrideWithValue(FailingDriverAuthRepository(error))],
  child: MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  ),
);

void _expectErrorToast(WidgetTester tester, String message) {
  expect(find.descendant(of: find.byType(SnackBar), matching: find.text(message)), findsOneWidget);
  expect(tester.widget<SnackBar>(find.byType(SnackBar)).backgroundColor, AmansiColors.messageError);
}

void main() {
  testWidgets('a failed code request is reported in a red message', (tester) async {
    await tester.pumpWidget(_host(const PhoneEntryStep(), const ApiException(kind: ApiErrorKind.network)));
    await tester.enterText(find.byType(TextField), '70000001');
    await tester.pump();
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();

    _expectErrorToast(tester, "Couldn't connect. Check your internet connection.");
    expect(find.byType(OtpVerifyStep), findsNothing);
  });

  testWidgets('the code cannot be requested for an incomplete number', (tester) async {
    await tester.pumpWidget(_host(const PhoneEntryStep(), const ApiException(kind: ApiErrorKind.network)));
    await tester.enterText(find.byType(TextField), '7000');
    await tester.pump();

    expect(tester.widget<AmansiButton>(find.widgetWithText(AmansiButton, 'Send code')).onPressed, isNull);
  });

  testWidgets('a wrong password is reported in a red message', (tester) async {
    await tester.pumpWidget(
      _host(const PasswordLoginStep(), const ApiException(kind: ApiErrorKind.invalidCredentials)),
    );
    await tester.enterText(find.byType(TextField).at(0), '70000001');
    await tester.enterText(find.byType(TextField).at(1), 'the-wrong-password');
    await tester.pump();
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.tap(find.widgetWithText(AmansiButton, 'Log in'));
    await tester.pumpAndSettle();

    _expectErrorToast(tester, 'Incorrect phone number or password');
  });

  testWidgets('a wrong code is reported and the boxes are cleared', (tester) async {
    await tester.pumpWidget(
      _host(
        const OtpVerifyStep(phoneNumber: '+22370000001'),
        const ApiException(kind: ApiErrorKind.invalidCredentials),
      ),
    );
    await tester.enterText(find.byType(TextField), '1234');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    _expectErrorToast(tester, 'Incorrect code');
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });
}
