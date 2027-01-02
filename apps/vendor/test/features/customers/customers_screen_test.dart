import '../../support/open_restaurant_tile.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/account/data/business_status.dart';
import 'package:vendor_app/features/account/data/vendor_account.dart';
import 'package:vendor_app/features/account/data/vendor_permission.dart';
import 'package:vendor_app/features/customers/data/restaurant_customer.dart';

import '../../support/vendor_test_app.dart';

void main() {
  const phones = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});
  late VendorTestApp app;

  setUp(() {
    app = VendorTestApp(signedIn: true)..now = DateTime.utc(2027, 1, 2, 12);
    app.customers
      ..regulars = [
        RestaurantCustomer(id: 'a', firstName: 'Awa', visits: 14, lastVisitAt: DateTime.utc(2027, 1, 1, 20)),
        RestaurantCustomer(
          id: 'm',
          firstName: 'Moussa',
          visits: 9,
          lastVisitAt: DateTime.utc(2026, 12, 28),
          giftReady: true,
        ),
      ]
      ..others = [RestaurantCustomer(id: 'f', firstName: 'Fanta', visits: 1, lastVisitAt: DateTime.utc(2027, 1, 2, 9))];
  });

  testWidgets('lists the regulars, then everyone', (tester) async {
    await app.openTile(tester, 'Mes clients');

    expect(find.text('2 habitués'), findsOneWidget);
    expect(find.text('14 visites, la dernière hier'), findsOneWidget);
    expect(find.text('9 visites, la dernière le 28 déc.'), findsOneWidget);
    expect(find.text('Cadeau prêt'), findsOneWidget);
    expect(find.text('Fanta'), findsNothing);

    await app.tap(tester, find.text('Tous'));
    expect(find.text('3 clients'), findsOneWidget);
    expect(find.text("1 visite, la dernière aujourd'hui"), findsOneWidget);
  }, variant: phones);

  testWidgets('opens one customer with what they do here', (tester) async {
    await app.openTile(tester, 'Mes clients');
    await app.tap(tester, find.text('Awa'));

    expect(find.text('Chez vous, en 12 mois'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
    expect(find.text('1 janvier'), findsOneWidget);
    expect(find.text('Riz au gras'), findsOneWidget);
    expect(find.text('7 sur 10'), findsOneWidget);
  });

  testWidgets('an employee does not see the page', (tester) async {
    app.account.account = const VendorAccount(
      staffId: 'moussa',
      businessName: 'Chez Awa',
      status: BusinessStatus.active,
      permissions: {VendorPermission.orderRead},
    );
    await app.open(tester);
    await app.tap(tester, find.text('Restaurant'));
    expect(find.text('Mes clients'), findsNothing);
  });

  testWidgets('fits a small phone with large letters', (tester) async {
    await app.openTile(tester, 'Mes clients', size: const Size(320, 568), textScale: 2);
    expect(tester.takeException(), isNull);
  });
}
