import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/account/data/business_status.dart';
import 'package:vendor_app/features/account/data/vendor_account.dart';
import 'package:vendor_app/features/account/presentation/business_status_screen.dart';
import 'package:vendor_app/features/registration/data/business_type.dart';
import 'package:vendor_app/features/registration/data/owner_id_type.dart';
import 'package:vendor_app/features/registration/data/registration_document.dart';
import 'package:vendor_app/features/registration/presentation/registration_password_screen.dart';
import 'package:vendor_app/features/registration/presentation/restaurant_application_screen.dart';

import '../../support/fixed_location_service.dart';
import '../../support/vendor_test_app.dart';

void main() {
  late VendorTestApp app;

  setUp(() {
    app = VendorTestApp()..auth.linked = false;
    app.account.account = const VendorAccount(
      staffId: 'awa',
      businessName: 'Chez Awa',
      status: BusinessStatus.pendingReview,
      permissions: {},
    );
  });

  Future<void> openForm(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 3200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await app.open(tester);
    await tester.tap(find.text('Inscrire mon restaurant'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '70000001');
    await tester.pump();
    await tester.tap(find.text('Envoyer le code'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.enterText(find.byType(TextField), '1234');
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, String field, String choice) async {
    await tester.tap(find.text(field));
    await tester.pumpAndSettle();
    await tester.tap(find.text(choice).last);
    await tester.pumpAndSettle();
  }

  Future<void> write(WidgetTester tester, String hint, String text) =>
      tester.enterText(find.widgetWithText(TextField, hint), text);

  Future<void> addDocument(WidgetTester tester, RegistrationDocument document) async {
    await tester.tap(find.byKey(ValueKey(document)));
    await tester.pumpAndSettle();
  }

  Future<void> fillForm(WidgetTester tester) async {
    await write(tester, 'Nom affiché aux clients', 'Chez Awa');
    await write(tester, "Nom légal de l'entreprise", 'Chez Awa SARL');
    await write(tester, 'E-mail du restaurant', 'awa@example.com');
    await choose(tester, "Type d'établissement", 'Restaurant');
    await tester.tap(find.text('Pizza'));
    await write(tester, 'Quartier (ex. Badalabougou)', 'Badalabougou');
    await choose(tester, 'Rechercher votre adresse sur la carte', 'Utiliser cette position');
    await write(tester, 'Ville', 'Bamako');
    await write(tester, 'Nom complet du propriétaire', 'Awa Traoré');
    await choose(tester, "Pièce d'identité", 'Passeport');
    for (final document in [
      RegistrationDocument.certificate,
      RegistrationDocument.ownerIdFront,
      RegistrationDocument.ownerIdBack,
    ]) {
      await addDocument(tester, document);
    }
  }

  Future<void> expectHeldBack(WidgetTester tester) async {
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    expect(find.byType(RegistrationPasswordScreen), findsNothing);
  }

  Future<void> goToPassword(WidgetTester tester) async {
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'un-mot-de-passe');
    await tester.enterText(find.byType(TextField).at(1), 'un-mot-de-passe');
  }

  Future<void> send(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(AmansiButton, label));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('a restaurant registers from the phone and waits for the answer', (tester) async {
    await openForm(tester);
    expect(find.byType(RestaurantApplicationScreen), findsOneWidget);

    await fillForm(tester);
    expect(find.text('Ajouté'), findsNWidgets(3));
    await goToPassword(tester);
    await tester.tap(find.byType(Checkbox));
    await send(tester, 'Envoyer ma candidature');
    await tester.pumpAndSettle();

    final (application, password, onboardingToken) = app.registration.applications.single;
    expect((password, onboardingToken), ('un-mot-de-passe', 'onboarding'));
    expect(application.phoneNumber, '+22370000001');
    expect(application.type, BusinessType.restaurant);
    expect(application.primaryCategoryId, 'meals');
    expect(application.otherCategoryIds, ['pizza']);
    expect(application.ownerIdType, OwnerIdType.passport);
    expect(application.documents.keys, isNot(contains(RegistrationDocument.logo)));
    final (location, accessToken) = app.registration.addresses.single;
    expect(accessToken, 'registered');
    expect(location.address.latitude, FixedLocationService.position.latitude);
    expect(location.address.name, 'Badalabougou');
    expect(location.address.address, isNotEmpty);
    expect(location.address.province, isNotEmpty);
    expect(app.tokens.accessToken, 'registered');
    expect(find.byType(BusinessStatusScreen), findsOneWidget);
    expect(find.text('Candidature envoyée'), findsOneWidget);
  });

  testWidgets('nothing is sent before the terms are accepted', (tester) async {
    await openForm(tester);
    await fillForm(tester);
    await goToPassword(tester);
    await send(tester, 'Envoyer ma candidature');

    expect(app.registration.applications, isEmpty);
    await tester.pumpAndSettle();
  });

  testWidgets('an address that could not be saved is retried without registering twice', (tester) async {
    app.registration.addressFailure = const ApiException(kind: ApiErrorKind.network);
    await openForm(tester);
    await fillForm(tester);
    await goToPassword(tester);
    await tester.tap(find.byType(Checkbox));
    await send(tester, 'Envoyer ma candidature');
    await tester.pumpAndSettle();

    expect(find.byType(RegistrationPasswordScreen), findsOneWidget);
    expect(app.tokens.accessToken, isNull);

    app.registration.addressFailure = null;
    await send(tester, "Enregistrer l'adresse");
    await tester.pumpAndSettle();

    expect(app.registration.applications, hasLength(1));
    expect(app.registration.addresses, hasLength(1));
    expect(app.tokens.accessToken, 'registered');
  });

  testWidgets('an expired verification is explained', (tester) async {
    app.registration.registrationFailure = const ApiException(kind: ApiErrorKind.invalidCredentials);
    await openForm(tester);
    await fillForm(tester);
    await goToPassword(tester);
    await tester.tap(find.byType(Checkbox));
    await send(tester, 'Envoyer ma candidature');

    expect(find.text('Votre vérification a expiré. Recommencez avec votre numéro.'), findsOneWidget);
    expect(app.tokens.accessToken, isNull);
    await tester.pumpAndSettle();
  });

  testWidgets('wrong details are pointed out and hold the form back', (tester) async {
    await openForm(tester);
    await fillForm(tester);
    await write(tester, 'E-mail du restaurant', 'awa@');
    await tester.pump();

    expect(find.text('Adresse e-mail incorrecte'), findsOneWidget);
    await expectHeldBack(tester);
  });

  testWidgets('continuing with an empty form says what is missing everywhere', (tester) async {
    await openForm(tester);
    expect(find.text('Champ obligatoire'), findsNothing);

    await expectHeldBack(tester);

    expect(find.text('Champ obligatoire'), findsNWidgets(6));
    expect(find.text('Choix obligatoire'), findsNWidgets(3));
    expect(find.text('Document obligatoire, à ajouter'), findsNWidgets(3));

    await fillForm(tester);
    expect(find.text('Champ obligatoire'), findsNothing);
    expect(find.text('Choix obligatoire'), findsNothing);
    expect(find.text('Document obligatoire, à ajouter'), findsNothing);
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    expect(find.byType(RegistrationPasswordScreen), findsOneWidget);
  });

  testWidgets('an owner name written in figures is refused', (tester) async {
    await openForm(tester);
    await fillForm(tester);
    await write(tester, 'Nom complet du propriétaire', '70000001');
    await tester.pump();

    await expectHeldBack(tester);
    expect(find.text('Écrivez le nom en lettres'), findsOneWidget);
  });

  testWidgets('files that are too heavy are refused', (tester) async {
    await openForm(tester);
    app.documents.bytes = 15 * 1024 * 1024;
    await tester.tap(find.byKey(const ValueKey(RegistrationDocument.certificate)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Vos fichiers dépassent 14 Mo au total. Choisissez un fichier plus léger.'), findsOneWidget);
    expect(find.text('Ajouté'), findsNothing);
    await tester.pumpAndSettle();
  });

  testWidgets('a logo is a picture, never a PDF', (tester) async {
    await openForm(tester);
    await addDocument(tester, RegistrationDocument.logo);
    await addDocument(tester, RegistrationDocument.certificate);

    expect(app.documents.pdfAllowed, [false, true]);
  });

  testWidgets('categories that did not load can be asked again', (tester) async {
    app.registration.categoriesFailure = const ApiException(kind: ApiErrorKind.network);
    await openForm(tester);
    expect(find.text('Catégories indisponibles. Touchez pour réessayer.'), findsOneWidget);

    app.registration.categoriesFailure = null;
    await tester.tap(find.text('Catégorie principale'));
    await tester.pumpAndSettle();
    await choose(tester, "Type d'établissement", 'Autre');
    await choose(tester, 'Catégorie principale', 'Boissons');

    expect(find.text('Boissons'), findsOneWidget);
  });

  testWidgets('a type that leaves no doubt asks what is sold, not for a category', (tester) async {
    await openForm(tester);
    expect(find.text('Catégorie principale'), findsNothing);

    await choose(tester, "Type d'établissement", 'Restaurant');

    expect(find.text('Catégorie principale'), findsNothing);
    expect(find.text('Repas'), findsNothing);
    expect(find.text('Que proposez-vous ? Touchez tout ce qui correspond.'), findsOneWidget);
    expect(find.widgetWithText(AmansiFilterChip, 'Pizza'), findsOneWidget);
  });

  testWidgets('searching a place gives the position, the neighbourhood and the city', (tester) async {
    await openForm(tester);
    await tester.tap(find.text('Rechercher votre adresse sur la carte'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Badala');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Badalabougou, Bamako'));
    await tester.pumpAndSettle();

    expect(find.text('Position choisie'), findsOneWidget);
    expect(find.text('Badalabougou'), findsOneWidget);
    expect(find.text('Bamako'), findsOneWidget);
  });

  testWidgets('a day can be closed and all days closed holds the form back', (tester) async {
    await openForm(tester);
    await fillForm(tester);
    for (var day = 0; day < 7; day++) {
      await tester.tap(find.byType(Switch).at(day));
      await tester.pump();
    }

    expect(find.text('Fermé'), findsNWidgets(7));
    expect(find.text('Choisissez au moins un jour ouvert'), findsOneWidget);
    await expectHeldBack(tester);
  });
}
