import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sign_in_test_app.dart';

void main() {
  const bothPhones = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});

  Future<void> ask(WidgetTester tester, Future<void> Function() onSignOut) async {
    await pumpSignIn(tester, Scaffold(body: SignOutButton(onSignOut: onSignOut)));
    await tester.tap(find.text('Se déconnecter'));
    await tester.pumpAndSettle();
  }

  AmansiButton button(WidgetTester tester) =>
      tester.widget<AmansiButton>(find.descendant(of: find.byType(SignOutButton), matching: find.byType(AmansiButton)));

  testWidgets('it is the red button and shows that it is working', (tester) async {
    final ended = Completer<void>();
    await ask(tester, () => ended.future);
    expect(find.text('Voulez-vous vraiment vous déconnecter ?'), findsOneWidget);

    await tester.tap(find.text('Se déconnecter').last);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(button(tester).backgroundColor, AmansiColors.danger);
    expect(button(tester).loading, isTrue);

    ended.complete();
    await tester.pumpAndSettle();
    expect(button(tester).loading, isFalse);
  }, variant: bothPhones);

  testWidgets('nothing happens when the person changes their mind', (tester) async {
    var signedOut = 0;
    await ask(tester, () async => signedOut++);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    expect(signedOut, 0);
  }, variant: bothPhones);
}
