import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/features/earnings/data/payout_account_dto.dart';
import 'package:rider_app/features/profile/data/driver_me_dto.dart';
import 'package:rider_app/features/profile/presentation/screens/profile_screen.dart';

import '../../support/dispatch_json.dart';
import '../../support/fake_auth_token_store.dart';
import '../../support/rider_test_app.dart';

void main() {
  late RiderTestApp app;

  setUp(() => app = RiderTestApp());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester, {RiderTestApp? using}) async {
    await (using ?? app).pump(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () =>
                  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ProfileScreen())),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await settle(tester);
    await settle(tester);
  }

  testWidgets('shows the driver, the vehicle, the documents and the availability', (tester) async {
    await open(tester);

    expect(find.text('Mon profil'), findsOneWidget);
    expect(find.text('Moussa Diarra'), findsOneWidget);
    expect(find.text('+22376123456'), findsOneWidget);
    expect(find.text('Mon véhicule'), findsOneWidget);
    expect(find.text('Voiture • Plaque BL 1234 MD'), findsOneWidget);
    expect(find.text('Documents'), findsOneWidget);
    expect(find.text('Vérifiés'), findsOneWidget);
    expect(find.text('Disponibilité'), findsOneWidget);
    expect(find.text('En ligne'), findsNWidgets(2));
    expect(find.text('Compte de paiement'), findsOneWidget);
    expect(find.text('Stripe'), findsOneWidget);
    expect(find.text('Langue'), findsOneWidget);
    expect(find.text('Français'), findsOneWidget);
    expect(find.text('Aide et support'), findsOneWidget);
    expect(find.text('Conditions d\'utilisation'), findsOneWidget);
    expect(find.text('Se déconnecter'), findsOneWidget);
  });

  testWidgets('a driver not approved yet sees documents under review and no vehicle row without data', (tester) async {
    app.profile.profile = DriverMeDto.fromJson(
      driverMeJson(status: 'PENDING_APPROVAL', availability: 'OFFLINE', withVehicle: false),
    );
    await open(tester);

    expect(find.text('En vérification'), findsOneWidget);
    expect(find.text('Hors ligne'), findsNWidgets(2));
    expect(find.text('Mon véhicule'), findsNothing);
  });

  testWidgets('falls back to the phone number when the driver has no name yet', (tester) async {
    app.profile.profile = DriverMeDto.fromJson({...driverMeJson(), 'firstName': null, 'lastName': null});
    await open(tester);

    expect(find.text('+22376123456'), findsNWidgets(2));
  });

  testWidgets('opens the payout account, the notifications, the language, the support and the terms', (tester) async {
    app.earnings.account = PayoutAccountDto.fromJson(payoutAccountJson());
    final targets = {
      'Compte de paiement': 'Mode test : aucun vrai paiement n\'est effectué.',
      'Notifications': 'Vous êtes à jour.',
      'Langue': 'English',
      'Aide et support': 'Questions fréquentes',
      'Conditions d\'utilisation': '1. Acceptation des conditions',
    };
    for (final entry in targets.entries) {
      await open(tester);

      await tester.tap(find.text(entry.key).first);
      await settle(tester);
      await settle(tester);

      expect(find.text(entry.value), findsWidgets, reason: entry.key);

      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('the gear opens the language screen', (tester) async {
    await open(tester);

    await tester.tap(find.descendant(of: find.byType(ProfileScreen), matching: find.byType(IconButton)));
    await settle(tester);
    await settle(tester);

    expect(find.text('English'), findsOneWidget);
  });

  testWidgets('logging out asks first and then forgets the session', (tester) async {
    await open(tester);

    await tester.tap(find.text('Se déconnecter'));
    await settle(tester);
    expect(find.text('Se déconnecter ?'), findsOneWidget);
    expect(find.text('Voulez-vous vraiment vous déconnecter ?'), findsOneWidget);

    await tester.tap(find.text('Annuler'));
    await settle(tester);
    expect((app.tokenStore as FakeAuthTokenStore).accessToken, 'access');

    await tester.tap(find.text('Se déconnecter'));
    await settle(tester);
    await tester.tap(find.widgetWithText(TextButton, 'Se déconnecter'));
    await settle(tester);

    expect((app.tokenStore as FakeAuthTokenStore).accessToken, isNull);
  });

  testWidgets('on iOS the confirmation is a Cupertino dialog', (tester) async {
    final ios = RiderTestApp(platform: TargetPlatform.iOS);
    await open(tester, using: ios);

    await tester.tap(find.text('Se déconnecter'));
    await settle(tester);

    expect(find.byType(CupertinoAlertDialog), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });
}
