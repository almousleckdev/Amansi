import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sign_in_test_app.dart';

void main() {
  Future<List<Uri>> open(
    WidgetTester tester, {
    required bool succeeds,
    VoidCallback? onUseCode,
    bool contactOnly = false,
  }) async {
    final links = <Uri>[];
    await pumpSignIn(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showSignInHelp(
              context,
              supportPhone: '+22370000001',
              supportEmail: 'aide@example.com',
              openLink: (uri) async {
                links.add(uri);
                return succeeds;
              },
              onUseCode: onUseCode,
              contactOnly: contactOnly,
            ),
            child: const Text('ouvrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ouvrir'));
    await tester.pumpAndSettle();
    return links;
  }

  testWidgets('the help offers the phone, WhatsApp and e-mail', (tester) async {
    final links = await open(tester, succeeds: true);

    for (final label in ['Appeler Naddina', 'Écrire sur WhatsApp', 'Envoyer un e-mail']) {
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await tester.pump();
    }

    expect(links.map((link) => link.toString()), [
      'tel:+22370000001',
      'https://wa.me/22370000001',
      'mailto:aide@example.com',
    ]);
  });

  testWidgets('a link that does not open is reported', (tester) async {
    await open(tester, succeeds: false);
    await tester.tap(find.text('Appeler Naddina'));
    await tester.pump();

    expect(find.text("Impossible d'ouvrir le lien."), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('a forgotten password leads back to the code', (tester) async {
    var usedCode = 0;
    await open(tester, succeeds: true, onUseCode: () => usedCode++);
    await tester.tap(find.text('Envoyer le code'));
    await tester.pumpAndSettle();

    expect(usedCode, 1);
    expect(find.byType(SignInHelpSheet), findsNothing);
  });

  testWidgets('outside the login only the ways to reach us are shown', (tester) async {
    await open(tester, succeeds: true, contactOnly: true);

    expect(find.text('Parlez-nous'), findsOneWidget);
    expect(find.text('Un problème pour vous connecter ?'), findsNothing);
    expect(find.text('Écrire sur WhatsApp'), findsOneWidget);
  });

  testWidgets('the contact sheet fills the width and shows the number and the address', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await open(tester, succeeds: true, contactOnly: true);

    expect(tester.getSize(find.byType(SignInHelpSheet)).width, tester.getSize(find.byType(MaterialApp)).width);
    expect(find.text('+22370000001'), findsNWidgets(2));
    expect(find.text('aide@example.com'), findsOneWidget);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android}));
}
