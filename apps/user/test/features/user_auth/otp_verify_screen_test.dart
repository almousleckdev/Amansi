import 'package:user_app/core/config/env_config.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/core/providers/env_config_provider.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/user_auth/presentation/screens/otp_verify_screen.dart';
import 'package:user_app/features/home/presentation/screens/home_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

Widget _wrap(Widget child, {required FakeUserAuthRepository repository, required FakeAuthTokenStore tokenStore}) {
  return ProviderScope(
    overrides: [
      userAuthRepositoryProvider.overrideWithValue(repository),
      authTokenStoreProvider.overrideWithValue(tokenStore),
      envConfigProvider.overrideWithValue(
        const EnvConfig(apiBaseUrl: 'http://localhost:8080', environment: 'test', placesApiKey: 'test-places-api-key'),
      ),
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
  testWidgets('completing all four digits verifies the code, stores the session, and reaches Home', (tester) async {
    final repository = FakeUserAuthRepository();
    final tokenStore = FakeAuthTokenStore();
    await tester.pumpWidget(_wrap(
      const OtpVerifyScreen(phoneNumber: '+22370000001', mode: OtpVerifyMode.login),
      repository: repository,
      tokenStore: tokenStore,
    ));

    await tester.enterText(find.byType(TextField), '1234');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(repository.lastVerifiedCode, '1234');
    expect(await tokenStore.readAccessToken(), 'access-token');
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('an incorrect code shows an inline error and clears the boxes', (tester) async {
    final repository = FakeUserAuthRepository()
      ..verifyOtpError = const ApiException(kind: ApiErrorKind.invalidCredentials);
    final tokenStore = FakeAuthTokenStore();
    await tester.pumpWidget(_wrap(
      const OtpVerifyScreen(phoneNumber: '+22370000001', mode: OtpVerifyMode.login),
      repository: repository,
      tokenStore: tokenStore,
    ));

    await tester.enterText(find.byType(TextField), '1234');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Incorrect code'), findsOneWidget);
    final textField = tester.widget<TextField>(find.byType(TextField));
    expect(textField.controller!.text, isEmpty);
  });
}
