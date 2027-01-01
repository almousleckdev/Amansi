import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/account/data/business_status.dart';
import 'package:vendor_app/features/account/data/vendor_account.dart';
import 'package:vendor_app/features/account/data/vendor_permission.dart';
import 'package:vendor_app/features/bookings/data/table_choice.dart';
import 'package:vendor_app/features/bookings/presentation/screens/add_booking_screen.dart';
import 'package:vendor_app/features/bookings/presentation/widgets/agenda_day_bar.dart';

import '../../support/test_bookings.dart';
import '../../support/vendor_test_app.dart';

void main() {
  Finder contact(String label) =>
      find.byWidgetPredicate((widget) => widget is AmansiContactButton && widget.label == label);

  const phones = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});
  const messageStays = Duration(seconds: 3);
  late VendorTestApp app;

  SlotDto time(int day, int hour, {bool available = true}) =>
      SlotDto(startsAt: DateTime.utc(2026, 12, day, hour), available: available, remainingSeats: available ? 8 : 0);

  setUp(() {
    app = VendorTestApp(signedIn: true);
    app.bookings
      ..times = [time(29, 19), time(29, 20, available: false), time(30, 13)]
      ..choices = [
        TableChoice(table: testTable(1, seats: 2), free: true, proposed: true),
        TableChoice(table: testTable(2), free: true, proposed: false),
      ];
  });

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> openBookings(WidgetTester tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 1600);
    addTearDown(tester.view.reset);
    await app.open(tester);
    await tap(tester, find.text('Restaurant'));
    await tap(tester, find.text('Réservations'));
  }

  final addButton = find.widgetWithText(AmansiButton, 'Ajouter une réservation');

  Future<void> openForm(WidgetTester tester) async {
    await openBookings(tester);
    await tap(tester, addButton);
  }

  Future<void> scrollTo(WidgetTester tester, Finder target) async {
    await tester.scrollUntilVisible(
      target,
      100,
      scrollable: find.descendant(of: find.byType(AddBookingScreen), matching: find.byType(Scrollable)).first,
    );
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, String time) async {
    await scrollTo(tester, find.byType(BookingHourRow));
    await tap(tester, find.byType(BookingHourRow));
    final wheel = find.byType(CupertinoPicker).evaluate().isNotEmpty;
    expect(find.text(time), findsOneWidget);
    await tap(tester, find.text(wheel ? 'OK' : time));
  }

  final save = find.widgetWithText(AmansiButton, 'Enregistrer');

  bool canSave(WidgetTester tester) => tester.widget<AmansiButton>(save).onPressed != null;

  Future<void> fill(WidgetTester tester, {String phone = '70000042'}) async {
    await tester.enterText(find.byType(EditableText).at(0), 'Moussa Keita');
    await tester.enterText(find.byType(EditableText).at(1), phone);
    await tester.pumpAndSettle();
  }

  testWidgets('a customer who calls is added and appears in the agenda', (tester) async {
    await openForm(tester);
    expect(find.textContaining('effacés 30 jours après'), findsOneWidget);
    await fill(tester);
    expect(canSave(tester), isFalse);
    await choose(tester, '19:00');
    await scrollTo(tester, find.text('Table 1'));
    await tap(tester, save);

    final sent = app.bookings.added.single;
    expect(sent.remove('requestId'), isNotEmpty);
    expect(sent, {
      'locationId': app.locations.locations.first.id,
      'date': '2026-12-29',
      'time': '19:00',
      'partySize': 2,
      'name': 'Moussa Keita',
      'contactPhone': '+22370000042',
    });
    expect(find.byType(AddBookingScreen), findsNothing);
    expect(find.text('Moussa Keita'), findsOneWidget);
    expect(find.text('2 personnes, Ajoutée par le restaurant'), findsOneWidget);
    await tester.pump(messageStays);
  }, variant: phones);

  testWidgets('the restaurant can choose another table', (tester) async {
    await openForm(tester);
    await fill(tester);
    await choose(tester, '19:00');
    await scrollTo(tester, find.text('Changer'));
    await tap(tester, find.text('Changer'));
    await tap(tester, find.byKey(const ValueKey('table-2')));
    await tap(tester, find.widgetWithText(AmansiButton, 'Mettre à la table 2'));
    await tap(tester, save);

    expect(app.bookings.added.single['tableIds'], ['table-2']);
    await tester.pump(messageStays);
  });

  testWidgets('a full time is not offered, and more guests ask for the times again', (tester) async {
    await openForm(tester);
    await fill(tester);
    await scrollTo(tester, find.byType(BookingHourRow));
    await tap(tester, find.byType(BookingHourRow));
    expect(find.text('19:00'), findsOneWidget);
    expect(find.text('20:00'), findsNothing);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(canSave(tester), isFalse);
    tester.widget<AmansiQuantityStepper>(find.byType(AmansiQuantityStepper)).onIncrement!();
    await tester.pumpAndSettle();

    expect(app.bookings.timesAsked.last, endsWith(' 2026-12-29 3'));
  });

  testWidgets('a wrong phone number is explained', (tester) async {
    await openForm(tester);
    await fill(tester, phone: '7000');
    expect(find.text('Le numéro doit avoir 8 chiffres'), findsOneWidget);
    await choose(tester, '19:00');
    expect(canSave(tester), isFalse);
  });

  testWidgets('a refusal keeps the form, and trying again sends the same request', (tester) async {
    await openForm(tester);
    await fill(tester);
    await choose(tester, '19:00');
    app.bookings.actionFailure = const ApiException(kind: ApiErrorKind.conflict, code: 'BOOKING_TABLE_TAKEN');
    await tester.tap(save);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining("Cette table vient d'être prise"), findsOneWidget);
    await tester.pump(messageStays);
    app.bookings.actionFailure = null;
    await tap(tester, save);

    expect(app.bookings.added, hasLength(2));
    expect(app.bookings.added.map((sent) => sent['requestId']).toSet(), hasLength(1));
    await tester.pump(messageStays);
  });

  testWidgets('someone who may only read cannot add', (tester) async {
    app.account.account = const VendorAccount(
      staffId: 'fanta',
      businessName: 'Chez Awa',
      status: BusinessStatus.active,
      permissions: {VendorPermission.bookingRead},
    );
    await openBookings(tester);

    expect(addButton, findsNothing);
  });

  testWidgets('cancelling says that the customer must be called', (tester) async {
    app.bookings.bookings = [
      testBooking('b1', status: BookingStatus.accepted, client: 'Moussa Keita', addedByRestaurant: true),
    ];
    await openBookings(tester);
    await tap(tester, find.byKey(AgendaDayBar.nextKey));
    await tap(tester, find.text('Moussa Keita'));
    await tap(tester, find.widgetWithText(AmansiButton, 'Annuler la réservation'));

    expect(find.text('Naddina ne prévient pas ce client. Appelez-le.'), findsOneWidget);
  });

  testWidgets('erased details are explained and cannot be called', (tester) async {
    app.bookings.bookings = [
      testBooking('b1', status: BookingStatus.accepted, startsIn: const Duration(days: -31), addedByRestaurant: true),
    ];
    await openBookings(tester);
    await tap(tester, find.text('Historique'));
    await tap(tester, find.text('4 personnes, Ajoutée par le restaurant'));

    expect(find.text('Nom et numéro effacés après 30 jours'), findsOneWidget);
    expect(contact('Appeler le client'), findsNothing);
  });
}
