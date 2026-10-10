import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/api_error_kind.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/user_auth/presentation/screens/set_password_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import 'support/fakes.dart';

Widget _wrap(FakeUserAuthRepository repository, {bool changing = false, ValueChanged<bool?>? onResult}) {
  final tokenStore = FakeAuthTokenStore()..saveTokenPair(accessToken: 'existing-token', refreshToken: 'r');
  return ProviderScope(
    overrides: [
      userAuthRepositoryProvider.overrideWithValue(repository),
      authTokenStoreProvider.overrideWithValue(tokenStore),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () async {
                final result = await Navigator.of(
                  context,
                ).push<bool>(MaterialPageRoute<bool>(builder: (_) => SetPasswordScreen(changing: changing)));
                onResult?.call(result);
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a password shorter than 8 characters is rejected before calling the backend', (tester) async {
    await tester.pumpWidget(_wrap(FakeUserAuthRepository()));
    await _open(tester);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'short');
    await tester.enterText(fields.at(1), 'short');
    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(find.text('Password must be at least 8 characters'), findsOneWidget);
  });

  testWidgets('mismatched confirmation is rejected', (tester) async {
    await tester.pumpWidget(_wrap(FakeUserAuthRepository()));
    await _open(tester);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'a-strong-password');
    await tester.enterText(fields.at(1), 'a-different-password');
    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(find.text('Passwords don\'t match'), findsOneWidget);
  });

  testWidgets('the Save button spans the full width of the form', (tester) async {
    await tester.pumpWidget(_wrap(FakeUserAuthRepository()));
    await _open(tester);

    final saveWidth = tester.getSize(find.widgetWithText(AmansiButton, 'Save')).width;
    final fieldWidth = tester.getSize(find.byType(TextField).first).width;

    expect(saveWidth, closeTo(fieldWidth, 1));
  });

  testWidgets('there is no way to skip creating the password from the profile', (tester) async {
    await tester.pumpWidget(_wrap(FakeUserAuthRepository()));
    await _open(tester);

    expect(find.text('Skip for now'), findsNothing);
    expect(find.text('Create a password'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
  });

  testWidgets('saving a new password closes the screen and reports success', (tester) async {
    bool? result;
    await tester.pumpWidget(_wrap(FakeUserAuthRepository(), onResult: (value) => result = value));
    await _open(tester);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'a-strong-password');
    await tester.enterText(fields.at(1), 'a-strong-password');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.byType(SetPasswordScreen), findsNothing);
    expect(result, isTrue);
  });

  testWidgets('changing a password asks for the current one and sends both passwords', (tester) async {
    final repository = FakeUserAuthRepository();
    bool? result;
    await tester.pumpWidget(_wrap(repository, changing: true, onResult: (value) => result = value));
    await _open(tester);

    expect(find.text('Change password'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(3));
    expect(find.text('Skip for now'), findsNothing);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'the-old-password');
    await tester.enterText(fields.at(1), 'the-new-password');
    await tester.enterText(fields.at(2), 'the-new-password');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(repository.changedFromPassword, 'the-old-password');
    expect(repository.changedToPassword, 'the-new-password');
    expect(find.byType(SetPasswordScreen), findsNothing);
    expect(result, isTrue);
  });

  testWidgets('a wrong current password is reported under the current password field', (tester) async {
    final repository = FakeUserAuthRepository()
      ..changePasswordError = ApiException(kind: ApiErrorKind.invalidCredentials);
    await tester.pumpWidget(_wrap(repository, changing: true));
    await _open(tester);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'not-the-password');
    await tester.enterText(fields.at(1), 'the-new-password');
    await tester.enterText(fields.at(2), 'the-new-password');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Your current password is incorrect'), findsOneWidget);
    expect(find.byType(SetPasswordScreen), findsOneWidget);
  });

  testWidgets('changing a password still validates the new one locally', (tester) async {
    final repository = FakeUserAuthRepository();
    await tester.pumpWidget(_wrap(repository, changing: true));
    await _open(tester);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'the-old-password');
    await tester.enterText(fields.at(1), 'short');
    await tester.enterText(fields.at(2), 'short');
    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(find.text('Password must be at least 8 characters'), findsOneWidget);
    expect(repository.changedToPassword, isNull);
  });
}
