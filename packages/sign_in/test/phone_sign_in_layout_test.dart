import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sign_in_test_app.dart';

void main() {
  testWidgets('a full number is sent with the country code', (tester) async {
    final sent = <String>[];
    await pumpSignIn(tester, PhoneSignInLayout(title: 'Bienvenue', onSendCode: sent.add, onHelp: () {}));

    await tester.enterText(find.byType(TextField), '7000');
    await tester.pump();
    expect(tester.widget<AmansiButton>(find.byType(AmansiButton)).onPressed, isNull);

    await tester.enterText(find.byType(TextField), '70000001');
    await tester.pump();
    await tester.tap(find.text('Envoyer le code'));

    expect(sent, ['+22370000001']);
  });

  testWidgets('an app without terms to accept shows no box to tick', (tester) async {
    await pumpSignIn(tester, PhoneSignInLayout(title: 'Bienvenue', onSendCode: (_) {}, onHelp: () {}));

    expect(find.byType(Checkbox), findsNothing);
    expect(find.text('Connexion par mot de passe'), findsNothing);
  });

  testWidgets('no code is sent before the terms are accepted', (tester) async {
    final sent = <String>[];
    final consent = SignInConsentController();
    addTearDown(consent.dispose);
    await pumpSignIn(
      tester,
      PhoneSignInLayout(title: 'Bienvenue', consent: consent, onOpenPage: (_) {}, onSendCode: sent.add, onHelp: () {}),
    );
    await tester.enterText(find.byType(TextField), '70000001');
    await tester.pump();
    await tester.tap(find.text('Envoyer le code'));
    await tester.pump();
    expect(sent, isEmpty);
    expect(find.text("Veuillez d'abord accepter les conditions"), findsOneWidget);

    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.tap(find.text('Envoyer le code'));
    expect(sent, ['+22370000001']);
  });
}
