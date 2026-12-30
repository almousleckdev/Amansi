import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/account/data/business_status.dart';
import 'package:vendor_app/features/account/data/vendor_account.dart';
import 'package:vendor_app/features/account/data/vendor_permission.dart';
import 'package:vendor_app/features/bookings/presentation/screens/booking_details_screen.dart';

import '../../support/test_bookings.dart';
import '../../support/vendor_test_app.dart';

void main() {
  const phones = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});
  const messageStays = Duration(seconds: 3);
  late VendorTestApp app;

  setUp(() => app = VendorTestApp(signedIn: true));

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Finder button(String label) => find.widgetWithText(AmansiButton, label).last;

  Future<void> openBookings(WidgetTester tester) async {
    await app.open(tester);
    await tap(tester, find.text('Restaurant'));
    await tap(tester, find.text('Réservations'));
  }

  testWidgets('the tile counts the requests, and each tab has its own bookings', (tester) async {
    app.bookings.bookings = [
      testBooking('b1', note: 'Près de la fenêtre'),
      testBooking('b2', status: BookingStatus.accepted, guests: 2),
      testBooking('b3', status: BookingStatus.declined, guests: 7, reason: 'Complet'),
    ];
    await app.open(tester);
    await tap(tester, find.text('Restaurant'));
    final tile = find.ancestor(of: find.text('Réservations'), matching: find.byType(AmansiFeatureTile));
    expect(find.descendant(of: tile, matching: find.text('1')), findsOneWidget);

    await tap(tester, find.text('Réservations'));
    expect(find.text('4 personnes · Anniversaire'), findsOneWidget);
    expect(find.text('Près de la fenêtre'), findsOneWidget);
    expect(find.text('2 personnes · Anniversaire'), findsNothing);

    await tap(tester, find.text('À venir'));
    expect(find.text('2 personnes · Anniversaire'), findsOneWidget);
    await tap(tester, find.text('Historique'));
    expect(find.text('Motif : Complet'), findsOneWidget);
  }, variant: phones);

  testWidgets('accepting a request moves it to the upcoming bookings', (tester) async {
    app.bookings.bookings = [testBooking('b1')];
    await openBookings(tester);
    await tap(tester, button('Accepter'));

    expect(app.bookings.actions, ['accept b1']);
    expect(find.text('Aucune demande'), findsOneWidget);
    await tap(tester, find.text('À venir'));
    expect(find.text('Acceptée'), findsOneWidget);
    await tester.pump(messageStays);
  }, variant: phones);

  testWidgets('refusing asks for a reason the customer will read', (tester) async {
    app.bookings.bookings = [testBooking('b1')];
    await openBookings(tester);
    await tap(tester, button('Refuser'));
    expect(app.bookings.actions, isEmpty);
    await tap(tester, find.text('Nous sommes complets'));
    await tap(tester, button('Refuser la demande'));

    expect(app.bookings.actions, ['decline b1 Nous sommes complets']);
    expect(find.text('Aucune demande'), findsOneWidget);
    await tester.pump(messageStays);
  }, variant: phones);

  testWidgets('the details show the dishes and call the customer', (tester) async {
    app.bookings.bookings = [testBooking('b1', withDishes: true, note: 'Un gâteau')];
    await openBookings(tester);
    await tap(tester, find.text('4 personnes · Anniversaire'));

    expect(find.byType(BookingDetailsScreen), findsOneWidget);
    expect(find.text('Riz au gras'), findsOneWidget);
    expect(find.text('Sauce à part'), findsOneWidget);
    expect(find.text('Rien n\'est payé d\'avance.'), findsOneWidget);
    await tap(tester, find.text('+22370000001'));
    expect(app.openedLinks, [Uri.parse('tel:+22370000001')]);

    await tap(tester, button('Accepter'));
    expect(find.byType(BookingDetailsScreen), findsNothing);
    await tester.pump(messageStays);
  }, variant: phones);

  testWidgets('an accepted booking can be cancelled from its details', (tester) async {
    app.bookings.bookings = [testBooking('b1', status: BookingStatus.accepted)];
    await openBookings(tester);
    await tap(tester, find.text('À venir'));
    expect(find.widgetWithText(AmansiButton, 'Annuler la réservation'), findsNothing);
    await tap(tester, find.text('4 personnes · Anniversaire'));
    await tap(tester, button('Annuler la réservation'));
    await tap(tester, find.text('Nous serons fermés'));
    await tap(tester, button('Annuler la réservation'));

    expect(app.bookings.actions, ['cancel b1 Nous serons fermés']);
    expect(find.byType(BookingDetailsScreen), findsNothing);
  });

  testWidgets('a booking whose time has passed cannot be answered', (tester) async {
    app.bookings.bookings = [testBooking('b1', startsIn: const Duration(hours: -2))];
    await openBookings(tester);
    await tap(tester, find.text('Historique'));

    expect(find.text('4 personnes · Anniversaire'), findsOneWidget);
    expect(find.widgetWithText(AmansiButton, 'Accepter'), findsNothing);
  });

  for (final (code, message) in [
    ('BOOKING_SLOT_FULL', 'Il ne reste pas assez de places à cette heure.'),
    ('BOOKING_PASSED', "L'heure de cette réservation est passée."),
  ]) {
    testWidgets('$code is explained and the request stays', (tester) async {
      app.bookings.bookings = [testBooking('b1')];
      app.bookings.actionFailure = ApiException(kind: ApiErrorKind.domainRuleViolated, code: code);
      await openBookings(tester);
      await tester.tap(button('Accepter'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text(message), findsOneWidget);
      expect(find.text('4 personnes · Anniversaire'), findsOneWidget);
      await tester.pump(messageStays);
    });
  }

  testWidgets('a booking changed by the customer reloads the list', (tester) async {
    app.bookings.bookings = [testBooking('b1')];
    await openBookings(tester);
    app.bookings
      ..actionFailure = const ApiException(kind: ApiErrorKind.conflict)
      ..bookings = [testBooking('b1', guests: 9)];
    await tap(tester, button('Accepter'));

    expect(find.text('9 personnes · Anniversaire'), findsOneWidget);
  });

  testWidgets('someone who may only read sees no buttons', (tester) async {
    app.account.account = const VendorAccount(
      staffId: 'fanta',
      businessName: 'Chez Awa',
      status: BusinessStatus.active,
      permissions: {VendorPermission.bookingRead},
    );
    app.bookings.bookings = [testBooking('b1')];
    await openBookings(tester);

    expect(find.text('4 personnes · Anniversaire'), findsOneWidget);
    expect(find.byType(AmansiButton), findsNothing);
  });

  testWidgets('a new request appears while the list is open', (tester) async {
    await openBookings(tester);
    expect(find.text('Aucune demande'), findsOneWidget);
    app.bookings.bookings = [testBooking('b1')];
    app.push.arrivalController.add(const PushTap(type: 'NEW_BOOKING_REQUEST'));
    await tester.pumpAndSettle();
    expect(find.text('4 personnes · Anniversaire'), findsOneWidget);

    app.bookings.bookings = [testBooking('b1'), testBooking('b2', guests: 3)];
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(find.text('3 personnes · Anniversaire'), findsOneWidget);
  });

  testWidgets('older bookings come while scrolling', (tester) async {
    app.bookings.bookings = [
      for (var i = 1; i <= 25; i++) testBooking('b$i', status: BookingStatus.declined, guests: i),
    ];
    await openBookings(tester);
    await tap(tester, find.text('Historique'));
    await tester.scrollUntilVisible(
      find.text('25 personnes · Anniversaire'),
      400,
      scrollable: find.descendant(of: find.byType(AmansiRefreshableList).last, matching: find.byType(Scrollable)).first,
    );

    expect(find.text('25 personnes · Anniversaire'), findsOneWidget);
  });

  testWidgets('without network the list can be tried again', (tester) async {
    app.bookings.listFailure = const ApiException(kind: ApiErrorKind.network);
    await openBookings(tester);
    app.bookings
      ..listFailure = null
      ..bookings = [testBooking('b1')];
    await tap(tester, find.text('Réessayer'));

    expect(find.text('4 personnes · Anniversaire'), findsOneWidget);
  });
}
