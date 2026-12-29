import 'package:amansi_network/testing.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/user_auth/presentation/screens/otp_verify_screen.dart';
import 'package:user_app/features/user_auth/presentation/screens/password_login_screen.dart';
import 'package:user_app/features/user_auth/presentation/screens/phone_entry_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

Widget _wrap(Widget child, {FakeUserAuthRepository? repository}) {
  return ProviderScope(
    overrides: [
      userAuthRepositoryProvider.overrideWithValue(repository ?? FakeUserAuthRepository()),
      authTokenStoreProvider.overrideWithValue(FakeAuthTokenStore()),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

void main() {
  testWidgets('tapping send-code without accepting consent shows the prompt and does not call the repository', (
    tester,
  ) async {
    final repository = FakeUserAuthRepository();
    await tester.pumpWidget(_wrap(const PhoneEntryScreen(), repository: repository));

    await tester.enterText(find.byType(TextField).first, '70000001');
    await tester.pump();
    await tester.tap(find.text('Send code'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Please agree to the terms first'), findsOneWidget);
    expect(repository.lastRequestedOtpPhone, isNull);
  });

  testWidgets('accepting consent and submitting a valid phone requests an OTP and navigates to verification', (
    tester,
  ) async {
    final repository = FakeUserAuthRepository();
    await tester.pumpWidget(_wrap(const PhoneEntryScreen(), repository: repository));

    await tester.enterText(find.byType(TextField).first, '70000001');
    await tester.pump();
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.tap(find.text('Send code'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(repository.lastRequestedOtpPhone, '+22370000001');
    expect(find.byType(OtpVerifyScreen), findsOneWidget);
  });

  testWidgets('the password-login link navigates to the password login screen', (tester) async {
    await tester.pumpWidget(_wrap(const PhoneEntryScreen()));

    await tester.tap(find.text('Log in with password'));
    await tester.pumpAndSettle();

    expect(find.byType(PasswordLoginScreen), findsOneWidget);
  });

  testWidgets('send-code stays disabled until a full 8-digit number is typed', (tester) async {
    await tester.pumpWidget(_wrap(const PhoneEntryScreen()));

    await tester.enterText(find.byType(TextField).first, '7');
    await tester.pump();
    expect(tester.widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Send code')).onPressed, isNull);

    await tester.enterText(find.byType(TextField).first, '70000001');
    await tester.pump();
    expect(tester.widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Send code')).onPressed, isNotNull);
  });

  testWidgets('a pasted number with the country code is reduced to 8 digits', (tester) async {
    await tester.pumpWidget(_wrap(const PhoneEntryScreen()));

    await tester.enterText(find.byType(TextField).first, '+223 70 00 00 01');
    await tester.pump();

    expect(find.text('70000001'), findsOneWidget);
  });
}
