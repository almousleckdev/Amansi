import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/restaurant/presentation/screens/restaurant_page.dart';
import 'package:vendor_app/features/sign_in/presentation/phone_sign_in_screen.dart';

import '../support/vendor_test_app.dart';

void main() {
  const bothPhones = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});
  late VendorTestApp app;

  setUp(() => app = VendorTestApp(signedIn: true));

  Future<void> askToSignOut(WidgetTester tester) async {
    await app.open(tester);
    await tester.tap(find.text('Restaurant'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Réglages'),
      100,
      scrollable: find.descendant(of: find.byType(RestaurantPage), matching: find.byType(Scrollable)).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Réglages'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Se déconnecter'));
    await tester.pumpAndSettle();
  }

  testWidgets('the settings sign the person out after a confirmation', (tester) async {
    await askToSignOut(tester);
    expect(find.text('Voulez-vous vraiment vous déconnecter ?'), findsOneWidget);

    await tester.tap(find.text('Se déconnecter').last);
    await tester.pumpAndSettle();

    expect(find.byType(PhoneSignInScreen), findsOneWidget);
    expect(await app.tokens.readAccessToken(), isNull);
    expect(app.pushTokens.calls.last, 'unregister');
  }, variant: bothPhones);

  testWidgets('refusing the confirmation keeps the person signed in', (tester) async {
    await askToSignOut(tester);

    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    expect(find.byType(PhoneSignInScreen), findsNothing);
    expect(await app.tokens.readAccessToken(), isNotNull);
  }, variant: bothPhones);
}
