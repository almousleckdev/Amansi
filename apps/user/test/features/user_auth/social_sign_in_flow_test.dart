import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_network/testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/user_auth/data/oauth_result.dart';
import 'package:user_app/features/user_auth/data/social_provider.dart';
import 'package:user_app/features/user_auth/data/social_sign_in_cancelled_exception.dart';
import 'package:user_app/features/user_auth/data/social_sign_in_failed_exception.dart';
import 'package:user_app/features/user_auth/presentation/guest/require_sign_in.dart';
import 'package:user_app/features/user_auth/presentation/screens/otp_verify_screen.dart';
import 'package:user_app/features/user_auth/presentation/screens/phone_entry_screen.dart';
import 'package:user_app/features/user_auth/presentation/screens/set_password_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import 'support/fake_social_sign_in_service.dart';
import 'support/fakes.dart';

void main() {
  late FakeUserAuthRepository repository;
  late FakeAuthTokenStore tokenStore;
  bool? signedIn;

  setUp(() {
    repository = FakeUserAuthRepository();
    tokenStore = FakeAuthTokenStore();
    signedIn = null;
  });

  Future<void> openSignIn(WidgetTester tester, {Object? socialError}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userAuthRepositoryProvider.overrideWithValue(repository),
          authTokenStoreProvider.overrideWithValue(tokenStore),
          socialSignInServiceProvider.overrideWithValue(FakeSocialSignInService(error: socialError)),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Consumer(
            builder: (context, ref, _) => Scaffold(
              body: TextButton(
                onPressed: () async => signedIn = await requireSignIn(context, ref),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> continueWithGoogle(WidgetTester tester) async {
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.ensureVisible(find.text('Continue with Google'));
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
  }

  Future<void> finishTransition(WidgetTester tester) async {
    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> verifyPhone(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField), '70000001');
    await tester.pump();
    await tester.tap(find.text('Send code'));
    await finishTransition(tester);
    expect(find.byType(OtpVerifyScreen), findsOneWidget);
    await tester.enterText(find.byType(TextField), '1234');
    await finishTransition(tester);
  }

  Future<void> choosePassword(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField).at(0), 'a-strong-password');
    await tester.enterText(find.byType(TextField).at(1), 'a-strong-password');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
  }

  testWidgets('a first Google sign-in asks for the phone, then a password, then signs in', (tester) async {
    repository
      ..socialResult = const OAuthPhoneVerificationRequired('verification-token')
      ..passwordIsSet = false;
    await openSignIn(tester);
    await continueWithGoogle(tester);

    expect(find.text('Verify your number'), findsOneWidget);
    expect(find.byType(Checkbox), findsNothing);
    await verifyPhone(tester);

    expect(repository.lastLinkedPhone, '+22370000001');
    expect(find.byType(SetPasswordScreen), findsOneWidget);
    expect(await tokenStore.readAccessToken(), isNull);
    await choosePassword(tester);

    expect(repository.firstPassword, 'a-strong-password');
    expect(repository.firstPasswordToken, 'linked-token');
    expect(await tokenStore.readAccessToken(), 'linked-token');
    expect(signedIn, isTrue);
  });

  testWidgets('a phone that already has a password signs in without asking for another', (tester) async {
    repository.socialResult = const OAuthPhoneVerificationRequired('verification-token');
    await openSignIn(tester);
    await continueWithGoogle(tester);
    await verifyPhone(tester);

    expect(find.byType(SetPasswordScreen), findsNothing);
    expect(await tokenStore.readAccessToken(), 'linked-token');
    expect(signedIn, isTrue);
  });

  testWidgets('a returning customer signs in directly', (tester) async {
    await openSignIn(tester);
    await continueWithGoogle(tester);

    expect(repository.lastSocialIdToken, 'google-id-token');
    expect(await tokenStore.readAccessToken(), 'access-token');
    expect(signedIn, isTrue);
  });

  testWidgets('a returning customer who never chose a password is asked for one', (tester) async {
    repository.passwordIsSet = false;
    await openSignIn(tester);
    await continueWithGoogle(tester);

    expect(find.byType(SetPasswordScreen), findsOneWidget);
    expect(await tokenStore.readAccessToken(), isNull);
  });

  testWidgets('leaving the password step returns to sign-in without a session', (tester) async {
    repository.passwordIsSet = false;
    await openSignIn(tester);
    await continueWithGoogle(tester);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.byType(PhoneEntryScreen), findsOneWidget);
    expect(await tokenStore.readAccessToken(), isNull);
  });

  testWidgets('a profile that cannot be read does not lock the customer out', (tester) async {
    repository.profileError = const ApiException(kind: ApiErrorKind.network);
    await openSignIn(tester);
    await continueWithGoogle(tester);

    expect(signedIn, isTrue);
  });

  testWidgets('a wrong code in the link step shows a red message and stays there', (tester) async {
    repository
      ..socialResult = const OAuthPhoneVerificationRequired('verification-token')
      ..completeLinkError = const ApiException(kind: ApiErrorKind.invalidCredentials);
    await openSignIn(tester);
    await continueWithGoogle(tester);
    await verifyPhone(tester);

    expect(find.text('Incorrect code'), findsOneWidget);
    expect(tester.widget<SnackBar>(find.byType(SnackBar)).backgroundColor, AmansiColors.messageError);
    expect(find.byType(OtpVerifyScreen), findsOneWidget);
  });

  testWidgets('closing the Google window shows no error', (tester) async {
    await openSignIn(tester, socialError: const SocialSignInCancelledException());
    await continueWithGoogle(tester);

    expect(find.byType(SnackBar), findsNothing);
    expect(find.byType(PhoneEntryScreen), findsOneWidget);
  });

  testWidgets('a Google failure names Google and offers the phone number', (tester) async {
    await openSignIn(tester, socialError: const SocialSignInFailedException(SocialProvider.google, 'misconfigured'));
    await continueWithGoogle(tester);

    expect(find.text("Google sign-in isn't available right now. Use your phone number instead."), findsOneWidget);
  });

  testWidgets('a sign-in the server refuses without a reason also offers the phone number', (tester) async {
    repository.socialError = const ApiException(kind: ApiErrorKind.forbidden);
    await openSignIn(tester);
    await continueWithGoogle(tester);

    expect(find.text("Google sign-in isn't available right now. Use your phone number instead."), findsOneWidget);
  });

  testWidgets('being offline is reported as a connection problem', (tester) async {
    await openSignIn(tester, socialError: const ApiException(kind: ApiErrorKind.network));
    await continueWithGoogle(tester);

    expect(find.text("Couldn't connect. Check your internet connection."), findsOneWidget);
  });

  testWidgets('a blocked account is told so', (tester) async {
    repository.socialError = const ApiException(kind: ApiErrorKind.accountBlocked);
    await openSignIn(tester);
    await continueWithGoogle(tester);

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.textContaining("isn't available right now"), findsNothing);
  });
}
