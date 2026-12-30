import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sign_in_test_app.dart';

void main() {
  testWidgets('a number and a password sign in', (tester) async {
    final attempts = <(String, String)>[];
    await pumpSignIn(
      tester,
      PasswordSignInLayout(onSignIn: (phone, password) => attempts.add((phone, password)), onHelp: () {}),
    );
    expect(tester.widget<AmansiButton>(find.byType(AmansiButton)).onPressed, isNull);

    await tester.enterText(find.byType(TextField).at(0), '70000001');
    await tester.enterText(find.byType(TextField).at(1), 'un-mot-de-passe');
    await tester.pump();
    await tester.tap(find.text('Se connecter'));

    expect(attempts, [('+22370000001', 'un-mot-de-passe')]);
  });

  testWidgets('a short or different new password is refused before it is sent', (tester) async {
    final saved = <(String, String)>[];
    await pumpSignIn(
      tester,
      NewPasswordLayout(
        title: 'Titre',
        description: 'Texte',
        asksCurrent: true,
        onSave: (current, next) => saved.add((current, next)),
      ),
    );
    await tester.enterText(find.byType(TextField).at(0), 'provisoire');
    await tester.enterText(find.byType(TextField).at(1), 'court');
    await tester.enterText(find.byType(TextField).at(2), 'autre');
    await tester.tap(find.text('Enregistrer'));
    await tester.pump();

    expect(find.text('Le mot de passe doit contenir au moins 8 caractères'), findsOneWidget);
    expect(find.text('Les mots de passe ne correspondent pas'), findsOneWidget);
    expect(saved, isEmpty);

    await tester.enterText(find.byType(TextField).at(1), 'nouveau-passe');
    await tester.enterText(find.byType(TextField).at(2), 'nouveau-passe');
    await tester.tap(find.text('Enregistrer'));
    expect(saved, [('provisoire', 'nouveau-passe')]);
  });

  testWidgets('a password waits for the agreements and uses the label of the screen', (tester) async {
    Widget layout({required bool agreed}) => NewPasswordLayout(
      title: 'Titre',
      description: 'Texte',
      saveLabel: 'Envoyer',
      agreements: const [Text('Accord')],
      agreed: agreed,
      onSave: (_, _) {},
    );

    await pumpSignIn(tester, layout(agreed: false));
    expect(find.text('Accord'), findsOneWidget);
    expect(tester.widget<AmansiButton>(find.widgetWithText(AmansiButton, 'Envoyer')).onPressed, isNull);

    await pumpSignIn(tester, layout(agreed: true));
    expect(tester.widget<AmansiButton>(find.widgetWithText(AmansiButton, 'Envoyer')).onPressed, isNotNull);
  });
}
