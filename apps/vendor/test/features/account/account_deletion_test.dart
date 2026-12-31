import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/account/data/business_status.dart';
import 'package:vendor_app/features/account/data/vendor_account.dart';
import 'package:vendor_app/features/settings/presentation/screens/settings_screen.dart';
import 'package:vendor_app/features/sign_in/presentation/phone_sign_in_screen.dart';

import '../../support/vendor_test_app.dart';

void main() {
  late VendorTestApp app;
  const bothPlatforms = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});

  setUp(() => app = VendorTestApp(signedIn: true));

  void personIs({required bool owner, BusinessStatus status = BusinessStatus.active}) =>
      app.account.account = VendorAccount(staffId: 'awa', businessName: 'Chez Awa', status: status, isOwner: owner);

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 1600);
    addTearDown(tester.view.reset);
    await app.open(tester);
  }

  Future<void> openSettings(WidgetTester tester) async {
    await open(tester);
    await tap(tester, 'Restaurant');
    await tap(tester, 'Réglages');
  }

  Future<void> confirmWith(WidgetTester tester, String password) async {
    await tester.enterText(find.byType(EditableText).last, password);
    await tester.pump();
    await tap(tester, 'Supprimer le compte');
  }

  testWidgets('an owner is told the restaurant closes, then is signed out', (tester) async {
    personIs(owner: true);
    await openSettings(tester);
    await tap(tester, 'Supprimer le compte');

    expect(find.text('Fermer le restaurant et supprimer votre compte ?'), findsOneWidget);
    expect(find.textContaining("tous les comptes de l'équipe sont supprimés"), findsOneWidget);
    expect(app.account.deletions, isEmpty);

    await confirmWith(tester, 'mon-secret');

    expect(app.account.deletions, ['mon-secret']);
    expect(app.tokens.accessToken, isNull);
    expect(app.pushTokens.calls.last, 'unregister');
    expect(find.byType(PhoneSignInScreen), findsOneWidget);
    expect(find.byType(SettingsScreen), findsNothing);
  }, variant: bothPlatforms);

  testWidgets('a team member is told the restaurant stays open', (tester) async {
    personIs(owner: false);
    await openSettings(tester);
    await tap(tester, 'Supprimer le compte');

    expect(find.text('Supprimer votre compte ?'), findsOneWidget);
    expect(find.textContaining("Le restaurant et le reste de l'équipe ne sont pas concernés"), findsOneWidget);
  });

  testWidgets('changing their mind deletes nothing', (tester) async {
    personIs(owner: true);
    await openSettings(tester);
    await tap(tester, 'Supprimer le compte');
    await tap(tester, 'Annuler');

    expect(app.account.deletions, isEmpty);
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  for (final (code, explanation) in [
    ('PASSWORD_CONFIRMATION_FAILED', 'Votre mot de passe actuel est incorrect'),
    ('ACCOUNT_DELETION_BLOCKED_BUSINESS_ACTIVE_ORDERS', 'des commandes sont en cours'),
    ('ACCOUNT_DELETION_BLOCKED_BUSINESS_OPEN_BOOKINGS', 'des réservations sont en attente ou acceptées'),
  ]) {
    testWidgets('a refused deletion keeps the session and says why: $code', (tester) async {
      personIs(owner: true);
      app.account.deletionFailure = ApiException(kind: ApiErrorKind.conflict, code: code);
      await openSettings(tester);
      await tap(tester, 'Supprimer le compte');
      await confirmWith(tester, 'mon-secret');

      expect(find.textContaining(explanation), findsOneWidget);
      expect(app.tokens.accessToken, 'access');
      expect(app.pushTokens.calls, isNot(contains('unregister')));
      expect(find.byType(SettingsScreen), findsOneWidget);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
    });
  }

  for (final status in [
    BusinessStatus.pendingReview,
    BusinessStatus.rejected,
    BusinessStatus.suspended,
    BusinessStatus.deactivated,
  ]) {
    testWidgets('the account can be deleted while the restaurant is ${status.name}', (tester) async {
      personIs(owner: true, status: status);
      await open(tester);
      await tap(tester, 'Supprimer le compte');
      await confirmWith(tester, 'mon-secret');

      expect(app.account.deletions, ['mon-secret']);
      expect(find.byType(PhoneSignInScreen), findsOneWidget);
    });
  }

  testWidgets('a removed restaurant has nothing left to delete', (tester) async {
    personIs(owner: true, status: BusinessStatus.deleted);
    await open(tester);

    expect(find.text('Supprimer le compte'), findsNothing);
    expect(find.byType(AmansiButton), findsWidgets);
  });
}
