import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/user_auth/presentation/screens/set_password_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

Widget _wrap(FakeAuthTokenStore tokenStore) {
  return ProviderScope(
    overrides: [
      userAuthRepositoryProvider.overrideWithValue(FakeUserAuthRepository()),
      authTokenStoreProvider.overrideWithValue(tokenStore),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const SetPasswordScreen(),
    ),
  );
}

void main() {
  testWidgets('a password shorter than 8 characters is rejected before calling the backend', (tester) async {
    final tokenStore = FakeAuthTokenStore()..saveTokenPair(accessToken: 'existing-token', refreshToken: 'r');
    await tester.pumpWidget(_wrap(tokenStore));

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'short');
    await tester.enterText(fields.at(1), 'short');
    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(find.text('Password must be at least 8 characters'), findsOneWidget);
  });

  testWidgets('mismatched confirmation is rejected', (tester) async {
    final tokenStore = FakeAuthTokenStore()..saveTokenPair(accessToken: 'existing-token', refreshToken: 'r');
    await tester.pumpWidget(_wrap(tokenStore));

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'a-strong-password');
    await tester.enterText(fields.at(1), 'a-different-password');
    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(find.text('Passwords don\'t match'), findsOneWidget);
  });

  testWidgets('skip for now pops without saving', (tester) async {
    final tokenStore = FakeAuthTokenStore()..saveTokenPair(accessToken: 'existing-token', refreshToken: 'r');
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => ProviderScope(
                      overrides: [authTokenStoreProvider.overrideWithValue(tokenStore)],
                      child: const SetPasswordScreen(),
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(SetPasswordScreen), findsOneWidget);

    await tester.tap(find.text('Skip for now'));
    await tester.pumpAndSettle();

    expect(find.byType(SetPasswordScreen), findsNothing);
  });
}
