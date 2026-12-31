import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/core/widgets/action_button.dart';
import 'package:vendor_app/features/account/data/business_status.dart';
import 'package:vendor_app/features/account/data/vendor_account.dart';
import 'package:vendor_app/features/account/data/vendor_permission.dart';
import 'package:vendor_app/features/restaurant/data/location_status.dart';
import 'package:vendor_app/features/restaurant/presentation/screens/addresses_screen.dart';
import 'package:vendor_app/features/restaurant/presentation/screens/booking_seats_screen.dart';
import 'package:vendor_app/features/restaurant/presentation/screens/opening_hours_screen.dart';

import '../../support/fixed_location_service.dart';
import '../../support/test_location.dart';
import '../../support/vendor_test_app.dart';

void main() {
  late VendorTestApp app;
  const bothPlatforms = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});

  setUp(() => app = VendorTestApp(signedIn: true));

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 1600);
    addTearDown(tester.view.reset);
    await app.open(tester);
    await tap(tester, 'Restaurant');
    await tap(tester, 'Adresses');
  }

  Future<void> write(WidgetTester tester, int field, String text) async {
    await tester.enterText(find.byType(EditableText).at(field), text);
    await tester.pumpAndSettle();
  }

  Future<void> letMessageGo(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  }

  bool canSave(WidgetTester tester) => tester.widget<ActionButton>(find.byType(ActionButton)).onPressed != null;

  testWidgets('every address shows where it is, its state and its places', (tester) async {
    app.locations.locations = [
      testLocation(bookingSeats: 20),
      testLocation(id: 'aci', name: 'ACI 2000', status: LocationStatus.closed),
    ];
    await open(tester);

    expect(find.text('Rue 12, Badalabougou, Bamako'), findsOneWidget);
    expect(find.text('Rue 12, ACI 2000, Bamako'), findsOneWidget);
    expect(find.text('En ligne'), findsOneWidget);
    expect(find.text('Hors ligne'), findsOneWidget);
    expect(find.text('20 en même temps'), findsOneWidget);
    expect(find.text('Pas de réservation'), findsOneWidget);
  }, variant: bothPlatforms);

  testWidgets('an address is corrected', (tester) async {
    await open(tester);
    await tap(tester, "Modifier l'adresse");
    expect(canSave(tester), isFalse);
    await write(tester, 0, 'Hippodrome');
    await tap(tester, 'Enregistrer');

    expect(app.locations.changes, ['address badalabougou']);
    expect(app.locations.locations.single.address.address, 'Rue 12, Hippodrome');
    expect(find.byType(AddressesScreen), findsOneWidget);
    expect(find.text('Rue 12, Hippodrome, Bamako'), findsOneWidget);
    await letMessageGo(tester);
  }, variant: bothPlatforms);

  testWidgets('a failed save keeps what was typed', (tester) async {
    await open(tester);
    await tap(tester, "Modifier l'adresse");
    await write(tester, 0, 'Hippodrome');
    app.locations.failure = const ApiException(kind: ApiErrorKind.network);
    await tap(tester, 'Enregistrer');

    expect(find.text('Hippodrome'), findsOneWidget);
    expect(canSave(tester), isTrue);
    await letMessageGo(tester);
  });

  testWidgets('a new address is added with its place and its hours', (tester) async {
    await open(tester);
    await tap(tester, 'Ajouter une adresse');
    expect(canSave(tester), isFalse);
    await tap(tester, 'Rechercher votre adresse sur la carte');
    await tap(tester, 'Utiliser cette position');
    await write(tester, 0, 'ACI 2000');
    await write(tester, 1, 'Bamako');
    await tap(tester, 'Enregistrer');

    final added = app.locations.added.single;
    expect((added.address.name, added.address.latitude), ('ACI 2000', FixedLocationService.position.latitude));
    expect(added.openingDays.where((day) => day.isOpen), isNotEmpty);
    expect(find.text('ACI 2000, Bamako'), findsOneWidget);
    expect(find.textContaining('Ouvrez-la'), findsOneWidget);
    await letMessageGo(tester);
  }, variant: bothPlatforms);

  testWidgets('leaving an untouched new address asks nothing', (tester) async {
    await open(tester);
    await tap(tester, 'Ajouter une adresse');
    await tester.tap(find.byType(AmansiBackButton));
    await tester.pumpAndSettle();

    expect(find.byType(AddressesScreen), findsOneWidget);
  });

  testWidgets('the places for bookings are limited to what the server takes', (tester) async {
    await open(tester);
    await tap(tester, 'Places pour les réservations');
    expect(find.byType(BookingSeatsScreen), findsOneWidget);
    await write(tester, 0, '501');
    expect(canSave(tester), isFalse);
    await write(tester, 0, '');
    expect(canSave(tester), isFalse);
    await write(tester, 0, '40');
    await tap(tester, 'Enregistrer');

    expect(app.locations.changes, ['seats 40 badalabougou']);
    expect(find.text('40 en même temps'), findsOneWidget);
    await letMessageGo(tester);
  }, variant: bothPlatforms);

  testWidgets('the hours of one address open from its card', (tester) async {
    app.locations.locations = [testLocation(), testLocation(id: 'aci', name: 'ACI 2000')];
    await open(tester);
    await tester.tap(find.text('Horaires').last);
    await tester.pumpAndSettle();

    expect(tester.widget<OpeningHoursScreen>(find.byType(OpeningHoursScreen)).location.id, 'aci');
  });

  testWidgets('staff see the addresses and change nothing', (tester) async {
    app.account.account = const VendorAccount(
      staffId: 'fanta',
      businessName: 'Chez Awa',
      status: BusinessStatus.active,
      permissions: {VendorPermission.orderUpdate, VendorPermission.locationRead},
    );
    await open(tester);

    expect(find.text('Rue 12, Badalabougou, Bamako'), findsOneWidget);
    expect(find.text('Pas de réservation'), findsOneWidget);
    expect(find.byType(AmansiMenuRow), findsNothing);
    for (final change in ["Modifier l'adresse", 'Horaires', 'Ajouter une adresse']) {
      expect(find.text(change), findsNothing, reason: change);
    }
  });
}
