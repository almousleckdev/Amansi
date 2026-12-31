import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/registration/presentation/registration_providers.dart';
import 'package:vendor_app/features/registration/presentation/restaurant_application_screen.dart';
import 'package:vendor_app/features/sign_in/presentation/not_registered_screen.dart';
import 'package:vendor_app/features/sign_in/presentation/phone_sign_in_screen.dart';

import '../../support/fake_vendor_auth_repository.dart';
import '../../support/vendor_test_app.dart';

void main() {
  late VendorTestApp app;
  const bothPlatforms = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});

  setUp(() => app = VendorTestApp()..auth.linked = false);

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  Future<void> enterWithCode(WidgetTester tester, {required bool registering}) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 3200);
    addTearDown(tester.view.reset);
    await app.open(tester);
    if (registering) await tap(tester, 'Inscrire mon restaurant');
    await tester.enterText(find.byType(EditableText), '70000001');
    await tester.pump();
    await tester.tap(find.text('Envoyer le code'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.enterText(find.byType(EditableText), '1234');
    await tester.pumpAndSettle();
  }

  for (final (screen, registering) in [(NotRegisteredScreen, false), (RestaurantApplicationScreen, true)]) {
    testWidgets('$screen: the account is deleted after a confirmation, then the app starts again', (tester) async {
      await enterWithCode(tester, registering: registering);
      expect(find.byType(screen), findsOneWidget);

      await tap(tester, 'Supprimer le compte');
      expect(find.textContaining('Votre numéro de téléphone est effacé'), findsOneWidget);
      await tap(tester, 'Annuler');
      expect(app.auth.deletions, isEmpty);

      await tap(tester, 'Supprimer le compte');
      await tap(tester, 'Supprimer le compte');

      expect(app.auth.deletions, [FakeVendorAuthRepository.onboardingToken]);
      expect(find.text('Votre compte est supprimé.'), findsOneWidget);
      expect(find.byType(screen), findsNothing);
      expect(find.byType(PhoneSignInScreen), findsOneWidget);
      await tester.pump(const Duration(seconds: 10));
    }, variant: bothPlatforms);
  }

  for (final (failure, message) in const [
    (ApiException(kind: ApiErrorKind.network), 'connexion'),
    (ApiException(kind: ApiErrorKind.invalidCredentials), 'Votre vérification a expiré'),
    (ApiException(kind: ApiErrorKind.conflict, code: 'ACCOUNT_ALREADY_REGISTERED'), 'Ce numéro a déjà un restaurant'),
  ]) {
    testWidgets('a deletion that fails keeps the person here and says: $message', (tester) async {
      await enterWithCode(tester, registering: false);
      app.auth.failure = failure;

      await tap(tester, 'Supprimer le compte');
      await tap(tester, 'Supprimer le compte');

      expect(find.textContaining(message), findsOneWidget);
      expect(find.byType(NotRegisteredScreen), findsOneWidget);
      expect(find.byType(DeleteAccountButton), findsOneWidget);
      await tester.pump(const Duration(seconds: 10));
    });
  }

  testWidgets('once the restaurant is registered, the form no longer offers this deletion', (tester) async {
    await enterWithCode(tester, registering: true);
    expect(find.byType(DeleteAccountButton), findsOneWidget);

    ProviderScope.containerOf(
          tester.element(find.byType(RestaurantApplicationScreen)),
        ).read(registeredSessionProvider(FakeVendorAuthRepository.onboardingToken).notifier).state =
        FakeVendorAuthRepository.tokens;
    await tester.pumpAndSettle();

    expect(find.byType(DeleteAccountButton), findsNothing);
  });
}
