import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/account/data/business_status.dart';
import 'package:vendor_app/features/account/data/vendor_account.dart';
import 'package:vendor_app/features/account/data/vendor_permission.dart';
import 'package:vendor_app/features/restaurant/data/location_status.dart';
import 'package:vendor_app/features/restaurant/data/restaurant_location.dart';

import '../../support/vendor_test_app.dart';

void main() {
  late VendorTestApp app;
  const bothPlatforms = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});

  setUp(() => app = VendorTestApp(signedIn: true));

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('the short name lines up with the tabs', (tester) async {
    app.account.account = const VendorAccount(
      staffId: 'awa',
      businessName: 'Pizza Express Bamako',
      status: BusinessStatus.active,
    );
    await app.open(tester);

    expect(tester.getTopLeft(find.text('Pizza…')).dx, tester.getTopLeft(find.byType(AmansiTabBar)).dx);
  }, variant: bothPlatforms);

  testWidgets('going offline is confirmed, going back online is not', (tester) async {
    await app.open(tester);
    await tap(tester, 'En ligne');
    expect(find.text('Mettre Badalabougou hors ligne ?'), findsOneWidget);
    await tap(tester, 'Annuler');
    expect(app.locations.changes, isEmpty);

    await tap(tester, 'En ligne');
    await tap(tester, 'Passer hors ligne');
    expect(find.text('Hors ligne'), findsOneWidget);

    await tap(tester, 'Hors ligne');
    expect(find.text('En ligne'), findsOneWidget);
    expect(app.locations.changes, ['closed badalabougou', 'open badalabougou']);
  }, variant: bothPlatforms);

  testWidgets('with several locations the person chooses which one', (tester) async {
    app.locations.locations = const [
      RestaurantLocation(id: 'badala', name: 'Badala', status: LocationStatus.open),
      RestaurantLocation(id: 'aci', name: 'ACI 2000', status: LocationStatus.closed),
    ];
    await app.open(tester);
    await tap(tester, 'En ligne');
    await tap(tester, 'ACI 2000 : hors ligne');

    expect(app.locations.changes, ['open aci']);
  }, variant: bothPlatforms);

  testWidgets('staff see the state and cannot change it', (tester) async {
    app.account.account = const VendorAccount(
      staffId: 'awa',
      businessName: 'Chez Awa',
      status: BusinessStatus.active,
      permissions: {VendorPermission.orderUpdate},
    );
    await app.open(tester);
    await tap(tester, 'En ligne');

    expect(find.text('Mettre Badalabougou hors ligne ?'), findsNothing);
    expect(app.locations.changes, isEmpty);
  });

  testWidgets('a refused change keeps the state and says why', (tester) async {
    app.locations.failure = const ApiException(kind: ApiErrorKind.network);
    await app.open(tester);
    await tap(tester, 'En ligne');
    await tester.tap(find.text('Passer hors ligne'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('En ligne'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a change made on the web panel shows within 30 seconds', (tester) async {
    await app.open(tester);
    await app.locations.setStatus('badalabougou', LocationStatus.closed);
    await tester.pump(const Duration(seconds: 31));
    await tester.pump();

    expect(find.text('Hors ligne'), findsOneWidget);
  });
}
