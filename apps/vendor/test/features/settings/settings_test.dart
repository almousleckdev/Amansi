import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vendor_app/features/settings/presentation/screens/change_password_screen.dart';
import 'package:vendor_app/features/settings/presentation/screens/settings_screen.dart';

import '../../support/vendor_test_app.dart';

void main() {
  late VendorTestApp app;
  const bothPlatforms = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});

  setUp(() => app = VendorTestApp(signedIn: true));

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
    await tap(tester, 'Restaurant');
    await tap(tester, 'Réglages');
  }

  Future<void> letMessageGo(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  }

  testWidgets('choosing English changes the whole app, is remembered and is told to the server', (tester) async {
    await open(tester);
    expect(find.text('Français'), findsOneWidget);
    await tap(tester, 'Langue');
    await tap(tester, 'English');

    expect(find.text('Settings'), findsOneWidget);
    expect((await SharedPreferences.getInstance()).getString('amansi.vendor.locale'), 'en');
    expect(app.pushTokens.calls.first, endsWith(':fr'));
    expect(app.pushTokens.calls.last, endsWith(':en'));
  }, variant: bothPlatforms);

  testWidgets('the saved language is used from the start', (tester) async {
    app.preferences = {'amansi.vendor.locale': 'en'};
    await app.open(tester);

    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).locale, const Locale('en'));
  });

  testWidgets('turning notifications off removes this phone and warns about missed orders', (tester) async {
    await open(tester);
    await tap(tester, 'Notifications');
    await tester.tap(find.byType(AmansiSwitch));
    await tester.pumpAndSettle();

    expect(app.pushTokens.calls.last, 'unregister');
    expect(find.textContaining('nouvelles commandes'), findsWidgets);

    await tester.tap(find.byType(AmansiSwitch));
    await tester.pumpAndSettle();
    expect(app.pushTokens.calls.last, startsWith('register'));
  }, variant: bothPlatforms);

  testWidgets('blocked notifications lead to the settings of the phone', (tester) async {
    app.push.permission = false;
    await open(tester);
    await tap(tester, 'Notifications');
    await tap(tester, 'Ouvrir les réglages du téléphone');

    expect(app.phoneLocation.settingsOpened, 1);
  });

  Future<void> writePasswords(WidgetTester tester, String current, String next) async {
    await tap(tester, 'Changer le mot de passe');
    for (final (field, text) in [current, next, next].indexed) {
      await tester.enterText(find.byType(EditableText).at(field), text);
    }
    await tap(tester, 'Enregistrer');
  }

  testWidgets('the password is changed and the person stays signed in', (tester) async {
    await open(tester);
    await writePasswords(tester, 'ancien-secret', 'nouveau-secret');

    expect(app.account.passwordChanges, [('ancien-secret', 'nouveau-secret')]);
    expect(find.byType(ChangePasswordScreen), findsNothing);
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text('Mot de passe changé'), findsOneWidget);
    await letMessageGo(tester);
  }, variant: bothPlatforms);

  testWidgets('a wrong current password is explained and the form stays', (tester) async {
    app.account.passwordFailure = const ApiException(
      kind: ApiErrorKind.domainRuleViolated,
      code: 'PASSWORD_CONFIRMATION_FAILED',
    );
    await open(tester);
    await writePasswords(tester, 'faux-secret', 'nouveau-secret');

    expect(find.text('Votre mot de passe actuel est incorrect'), findsOneWidget);
    expect(find.byType(ChangePasswordScreen), findsOneWidget);
    await letMessageGo(tester);
  });

  testWidgets('the terms and the privacy policy open in the browser', (tester) async {
    await open(tester);
    await tap(tester, "Conditions d'utilisation");
    await tap(tester, 'Politique de confidentialité');

    expect(app.openedLinks.map((link) => link.path), ['/fr/legal/terms', '/fr/legal/privacy']);
  });

  testWidgets('the contact sheet is the one of the other apps', (tester) async {
    await open(tester);
    await tap(tester, 'Contacter Naddina');

    expect(find.byType(AmansiHelpSheet), findsOneWidget);
  });
}
