import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/app/vendor_shell.dart';
import 'package:vendor_app/features/account/data/business_status.dart';
import 'package:vendor_app/features/account/data/vendor_account.dart';
import 'package:vendor_app/features/account/presentation/first_password_screen.dart';
import 'package:vendor_app/features/sign_in/presentation/phone_sign_in_screen.dart';

import '../../support/vendor_test_app.dart';

void main() {
  late VendorTestApp app;

  setUp(() => app = VendorTestApp(signedIn: true));

  void restaurantIs(BusinessStatus status, {String? reason, bool canResubmit = false}) =>
      app.account.account = VendorAccount(
        staffId: 'awa',
        businessName: 'Chez Awa',
        status: status,
        canResubmit: canResubmit,
        rejectionReason: status == BusinessStatus.rejected ? reason : null,
        statusReason: status == BusinessStatus.rejected ? null : reason,
      );

  Future<void> comeBack(WidgetTester tester) async {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
  }

  testWidgets('an active restaurant opens on its tabs', (tester) async {
    await app.open(tester);

    expect(find.byType(VendorShell), findsOneWidget);
  });

  testWidgets('a restaurant under review waits, then opens once accepted', (tester) async {
    restaurantIs(BusinessStatus.pendingReview);
    await app.open(tester);
    expect(find.text('Dossier en cours de vérification'), findsOneWidget);
    expect(find.byType(VendorShell), findsNothing);

    await tester.tap(find.text('Vérifier maintenant'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Votre dossier est toujours en cours de vérification.'), findsOneWidget);
    await tester.pumpAndSettle();

    restaurantIs(BusinessStatus.active);
    await tester.tap(find.text('Vérifier maintenant'));
    await tester.pumpAndSettle();
    expect(find.byType(VendorShell), findsOneWidget);
  });

  for (final (canResubmit, next) in [(true, 'Corrigez votre dossier'), (false, 'Cette décision est définitive')]) {
    testWidgets('a refused restaurant reads the reason and what is next: $next', (tester) async {
      restaurantIs(BusinessStatus.rejected, reason: 'Pièce illisible', canResubmit: canResubmit);
      await app.open(tester);

      expect(find.text('Dossier refusé'), findsOneWidget);
      expect(find.text('Pièce illisible'), findsOneWidget);
      expect(find.textContaining(next), findsOneWidget);
      expect(find.byType(VendorShell), findsNothing);
    });
  }

  for (final (status, title) in [
    (BusinessStatus.suspended, 'Restaurant suspendu'),
    (BusinessStatus.deactivated, 'Restaurant désactivé'),
  ]) {
    testWidgets('$title: the reason is shown and the tabs stay closed', (tester) async {
      restaurantIs(status, reason: 'Hygiène');
      await app.open(tester);

      expect(find.text(title), findsOneWidget);
      expect(find.text('Hygiène'), findsOneWidget);
      expect(find.byType(VendorShell), findsNothing);
    });
  }

  testWidgets('a removed restaurant never shows an internal reason', (tester) async {
    restaurantIs(BusinessStatus.deleted, reason: 'note interne');
    await app.open(tester);

    expect(find.text('Restaurant supprimé'), findsOneWidget);
    expect(find.text('note interne'), findsNothing);
  });

  testWidgets('a restaurant suspended while the app was away is stopped on return', (tester) async {
    await app.open(tester);
    restaurantIs(BusinessStatus.suspended);
    await comeBack(tester);

    expect(find.text('Restaurant suspendu'), findsOneWidget);
  });

  testWidgets('coming back without a connection keeps the restaurant open', (tester) async {
    await app.open(tester);
    app.account.fetchFailure = const ApiException(kind: ApiErrorKind.network);
    await comeBack(tester);

    expect(app.account.fetches, 2);
    expect(find.byType(VendorShell), findsOneWidget);
  });

  testWidgets('a failed start can be tried again', (tester) async {
    app.account.fetchFailure = const ApiException(kind: ApiErrorKind.network);
    await app.open(tester);
    expect(find.text('Impossible de se connecter. Vérifiez votre connexion internet.'), findsOneWidget);

    app.account.fetchFailure = null;
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(find.byType(VendorShell), findsOneWidget);
  });

  testWidgets('support can be reached from a suspended restaurant', (tester) async {
    restaurantIs(BusinessStatus.suspended);
    await app.open(tester);
    await tester.tap(find.text('Contacter Naddina'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Appeler Naddina'));
    await tester.pump();

    expect(app.openedLinks.single.scheme, 'tel');
  });

  testWidgets('logging out asks first, ends the session and forgets the restaurant', (tester) async {
    restaurantIs(BusinessStatus.suspended);
    await app.open(tester);
    await tester.tap(find.text('Se déconnecter'));
    await tester.pumpAndSettle();
    expect(app.auth.loggedOut, isEmpty);

    await tester.tap(find.text('Se déconnecter').last);
    await tester.pumpAndSettle();

    expect(app.auth.loggedOut, ['access']);
    expect(app.tokens.accessToken, isNull);
    expect(find.byType(PhoneSignInScreen), findsOneWidget);
  });

  testWidgets('logging out works without a connection', (tester) async {
    restaurantIs(BusinessStatus.suspended);
    app.auth.failure = const ApiException(kind: ApiErrorKind.network);
    await app.open(tester);
    await tester.tap(find.text('Se déconnecter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Se déconnecter').last);
    await tester.pumpAndSettle();

    expect(app.tokens.accessToken, isNull);
    expect(find.byType(PhoneSignInScreen), findsOneWidget);
  });

  group('a temporary password', () {
    setUp(
      () => app.account.account = const VendorAccount(
        staffId: 'awa',
        businessName: 'Chez Awa',
        status: BusinessStatus.active,
        mustChangePassword: true,
      ),
    );

    Future<void> choose(WidgetTester tester, String next) async {
      await tester.enterText(find.byType(TextField).at(0), 'provisoire');
      await tester.enterText(find.byType(TextField).at(1), next);
      await tester.enterText(find.byType(TextField).at(2), next);
      await tester.tap(find.widgetWithText(AmansiButton, 'Enregistrer'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
    }

    testWidgets('must be replaced before anything else opens', (tester) async {
      await app.open(tester);
      expect(find.byType(FirstPasswordScreen), findsOneWidget);
      expect(find.byType(VendorShell), findsNothing);

      await choose(tester, 'mon-nouveau-passe');
      await tester.pumpAndSettle();

      expect(app.account.passwordChanges, [('provisoire', 'mon-nouveau-passe')]);
      expect(find.byType(VendorShell), findsOneWidget);
    });

    testWidgets('cannot be chosen again', (tester) async {
      await app.open(tester);
      await choose(tester, 'provisoire');

      expect(find.text("Choisissez un mot de passe différent de l'actuel"), findsOneWidget);
      expect(app.account.passwordChanges, isEmpty);
      await tester.pumpAndSettle();
    });

    testWidgets('typed wrong keeps the person signed in', (tester) async {
      app.account.passwordFailure = const ApiException(
        kind: ApiErrorKind.domainRuleViolated,
        code: 'PASSWORD_CONFIRMATION_FAILED',
        detail: 'why',
      );
      await app.open(tester);
      await choose(tester, 'mon-nouveau-passe');

      expect(find.text('Votre mot de passe actuel est incorrect'), findsOneWidget);
      expect(find.byType(FirstPasswordScreen), findsOneWidget);
      expect(app.tokens.accessToken, 'access');
      await tester.pumpAndSettle();
    });
  });
}
