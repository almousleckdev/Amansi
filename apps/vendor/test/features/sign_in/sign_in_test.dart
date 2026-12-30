import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/app/vendor_shell.dart';
import 'package:vendor_app/features/registration/presentation/restaurant_application_screen.dart';
import 'package:vendor_app/features/sign_in/presentation/code_sign_in_screen.dart';
import 'package:vendor_app/features/sign_in/presentation/not_registered_screen.dart';
import 'package:vendor_app/features/sign_in/presentation/phone_sign_in_screen.dart';

import '../../support/vendor_test_app.dart';

void main() {
  late VendorTestApp app;

  setUp(() => app = VendorTestApp());

  Future<void> letScreensChange(WidgetTester tester) async {
    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> askForCode(WidgetTester tester) async {
    await app.open(tester);
    await tester.enterText(find.byType(TextField), '70000001');
    await tester.pump();
    await tester.tap(find.text('Envoyer le code'));
    await letScreensChange(tester);
  }

  Future<void> enterCode(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField), '1234');
    await letScreensChange(tester);
  }

  Future<void> signInWithPassword(WidgetTester tester) async {
    await app.open(tester);
    await tester.tap(find.text('Connexion par mot de passe'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), '70000001');
    await tester.enterText(find.byType(TextField).at(1), 'un-mot-de-passe');
    await tester.pump();
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();
  }

  testWidgets('a signed-out phone opens on the restaurant login, without terms to tick', (tester) async {
    await app.open(tester);

    expect(find.text('Naddina Restaurant'), findsOneWidget);
    expect(find.text('Votre cuisine, dans votre poche'), findsOneWidget);
    expect(find.byType(Checkbox), findsNothing);
    expect(app.account.fetches, 0);
  });

  testWidgets('the right code opens the restaurant and keeps the session', (tester) async {
    await askForCode(tester);
    expect(app.auth.codeRequests, ['+22370000001']);

    await enterCode(tester);

    expect(app.auth.attempts, [('+22370000001', '1234')]);
    expect(app.tokens.accessToken, 'access');
    expect(app.tokens.refreshToken, 'refresh');
    expect(find.byType(VendorShell), findsOneWidget);
    expect(find.byType(CodeSignInScreen), findsNothing);
  });

  testWidgets('a wrong code is explained and the boxes are emptied', (tester) async {
    await askForCode(tester);
    app.auth.failure = const ApiException(kind: ApiErrorKind.invalidCredentials);
    await tester.enterText(find.byType(TextField), '9999');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Code incorrect'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
    expect(app.tokens.accessToken, isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a code that cannot be sent keeps the person on the first screen', (tester) async {
    app.auth.failure = const ApiException(kind: ApiErrorKind.rateLimited);
    await askForCode(tester);

    expect(find.byType(CodeSignInScreen), findsNothing);
    expect(find.byType(PhoneSignInScreen), findsOneWidget);
  });

  testWidgets('a password opens the restaurant', (tester) async {
    await signInWithPassword(tester);

    expect(app.auth.attempts, [('+22370000001', 'un-mot-de-passe')]);
    expect(find.byType(VendorShell), findsOneWidget);
  });

  for (final (failure, message) in [
    (const ApiException(kind: ApiErrorKind.invalidCredentials), 'Numéro de téléphone ou mot de passe incorrect'),
    (
      const ApiException(kind: ApiErrorKind.passwordNotSet),
      "Ce compte n'a pas encore de mot de passe. Connectez-vous avec un code.",
    ),
    (
      const ApiException(kind: ApiErrorKind.forbidden, code: 'ACCOUNT_LOCKED', detail: 'why'),
      "Ce compte n'a plus accès au restaurant. Contactez votre responsable ou Naddina.",
    ),
  ]) {
    testWidgets('a refused password says: $message', (tester) async {
      app.auth.failure = failure;
      await app.open(tester);
      await tester.tap(find.text('Connexion par mot de passe'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), '70000001');
      await tester.enterText(find.byType(TextField).at(1), 'un-mot-de-passe');
      await tester.pump();
      await tester.tap(find.text('Se connecter'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text(message), findsOneWidget);
      expect(app.tokens.accessToken, isNull);
      await tester.pumpAndSettle();
    });
  }

  testWidgets('a number without a restaurant can register it here and is never signed in', (tester) async {
    app.auth.linked = false;
    await askForCode(tester);
    await enterCode(tester);

    expect(find.byType(NotRegisteredScreen), findsOneWidget);
    expect(app.tokens.accessToken, isNull);
    await tester.tap(find.widgetWithText(AmansiButton, 'Inscrire mon restaurant'));
    await tester.pumpAndSettle();
    expect(find.byType(RestaurantApplicationScreen), findsOneWidget);
    expect(app.openedLinks, isEmpty);
    await tester.tap(find.byType(AmansiBackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Utiliser un autre numéro'));
    await tester.pumpAndSettle();
    expect(find.byType(PhoneSignInScreen), findsOneWidget);
    expect(find.byType(NotRegisteredScreen), findsNothing);
  });
}
