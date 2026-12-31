import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sign_in_test_app.dart';

void main() {
  const bothPhones = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});

  Future<void> ask(WidgetTester tester, Widget button) async {
    await pumpSignIn(tester, Scaffold(body: button));
    await tester.tap(find.text('Supprimer le compte'));
    await tester.pumpAndSettle();
  }

  testWidgets('it asks for the password, hands it over and shows that it is working', (tester) async {
    final deleted = Completer<void>();
    final passwords = <String>[];
    await ask(
      tester,
      DeleteAccountButton(
        onDelete: (password) {
          passwords.add(password);
          return deleted.future;
        },
      ),
    );
    expect(find.text('Supprimer votre compte ?'), findsOneWidget);

    await tester.tap(find.text('Supprimer le compte').last);
    await tester.pumpAndSettle();
    expect(passwords, isEmpty);

    await tester.enterText(find.byType(EditableText), 'mon-secret');
    await tester.pump();
    await tester.tap(find.text('Supprimer le compte').last);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(passwords, ['mon-secret']);
    expect(tester.widget<AmansiButton>(find.byType(AmansiButton)).loading, isTrue);

    deleted.complete();
    await tester.pumpAndSettle();
    expect(tester.widget<AmansiButton>(find.byType(AmansiButton)).loading, isFalse);
  }, variant: bothPhones);

  testWidgets('the app can say what else is lost', (tester) async {
    await ask(tester, DeleteAccountButton(title: 'Fermer ?', explanation: 'Tout est effacé.', onDelete: (_) async {}));

    expect(find.text('Fermer ?'), findsOneWidget);
    expect(find.text('Tout est effacé.'), findsOneWidget);
  });

  testWidgets('an account without a password is deleted after a confirmation', (tester) async {
    var deletions = 0;
    await ask(
      tester,
      DeleteAccountButton.withoutPassword(
        explanation: 'Votre numéro est effacé.',
        onConfirmed: () async => deletions++,
      ),
    );
    expect(find.text('Supprimer votre compte ?'), findsOneWidget);
    expect(find.text('Votre numéro est effacé.'), findsOneWidget);
    expect(find.byType(EditableText), findsNothing);

    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(deletions, 0);

    await tester.tap(find.text('Supprimer le compte'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer le compte').last);
    await tester.pumpAndSettle();
    expect(deletions, 1);
  }, variant: bothPhones);
}
