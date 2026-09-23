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
        const EnvConfig(apiBaseUrl: 'http://localhost:8080', environment: 'test'),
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
  testWidgets('completing all six digits verifies the code, stores the session, and reaches Home', (tester) async {
    final repository = FakeUserAuthRepository();
    final tokenStore = FakeAuthTokenStore();
    await tester.pumpWidget(_wrap(
      const OtpVerifyScreen(phoneNumber: '+22370000001', mode: OtpVerifyMode.login),
      repository: repository,
      tokenStore: tokenStore,
    ));

    final fields = find.byType(TextField);
    for (var i = 0; i < 6; i++) {
      await tester.enterText(fields.at(i), '${(i + 1) % 10}');
      await tester.pump();
    }
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(repository.lastVerifiedCode, '123456');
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

    final fields = find.byType(TextField);
    for (var i = 0; i < 6; i++) {
      await tester.enterText(fields.at(i), '${(i + 1) % 10}');
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(find.text('Incorrect code'), findsOneWidget);
    for (var i = 0; i < 6; i++) {
      final textField = tester.widget<TextField>(fields.at(i));
      expect(textField.controller!.text, isEmpty);
    }
  });
}
