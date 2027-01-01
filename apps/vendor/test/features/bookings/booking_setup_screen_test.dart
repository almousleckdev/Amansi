import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:vendor_app/features/bookings/presentation/screens/booking_setup_screen.dart';
import 'package:vendor_app/features/bookings/presentation/screens/dining_tables_screen.dart';
import 'package:vendor_app/features/bookings/presentation/widgets/bookings_start.dart';

import '../../support/test_bookings.dart';
import '../../support/test_location.dart';
import '../../support/vendor_test_app.dart';

void main() {
  const phones = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});
  late VendorTestApp app;

  setUp(() => app = VendorTestApp(signedIn: true));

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

  Future<void> openSetup(WidgetTester tester) async {
    await openBookings(tester);
    await tap(tester, find.text('Réglages'));
    expect(find.byType(BookingSetupScreen), findsOneWidget);
  }

  Future<void> openRow(WidgetTester tester, String title) async {
    await openSetup(tester);
    await tap(tester, find.text(title));
  }

  Future<void> letMessageGo(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  }

  Finder more(int seats) =>
      find.descendant(of: find.byKey(ValueKey(seats)), matching: find.byKey(AmansiQuantityStepper.incrementKey));

  testWidgets('a restaurant without tables is told what is missing, then sees its day', (tester) async {
    app.bookingSetup.tables = [];
    await openBookings(tester);
    expect(find.byType(BookingsStart), findsOneWidget);
    expect(find.text('Encore une étape'), findsOneWidget);
    expect(find.textContaining('ne prend pas de réservation en ligne'), findsOneWidget);
    await tap(tester, find.text('Vos tables'));
    await tap(tester, more(2));
    await tap(tester, more(4));
    await tap(tester, more(4));
    expect(find.text('3 tables, 10 places'), findsOneWidget);
    await tap(tester, find.text('Enregistrer'));

    expect(app.bookingSetup.changes, ['start badalabougou 1 2 0']);
    expect(find.byType(BookingsStart), findsNothing);
    expect(find.text('Vos clients peuvent réserver'), findsOneWidget);
    await letMessageGo(tester);
  }, variant: phones);

  testWidgets('with several addresses, only the one without tables is guided', (tester) async {
    app.bookingSetup.tables = [];
    app.locations.locations = [testLocation(), testLocation(id: 'aci', name: 'ACI 2000', bookingSeats: 20)];
    await openBookings(tester);
    expect(find.byType(BookingsStart), findsOneWidget);
    await tap(tester, find.text('ACI 2000'));
    expect(find.byType(BookingsStart), findsNothing);
  });

  testWidgets('bookings are closed and opened at once, and the reason is shown on the day', (tester) async {
    await openSetup(tester);
    await tap(tester, find.byType(AmansiSwitch));
    expect(app.bookingSetup.settings.acceptsBookings, isFalse);
    expect(find.text('Vous avez fermé les réservations.'), findsOneWidget);
    await tap(tester, find.byType(AmansiBackButton).last);
    expect(find.text('Vos clients ne peuvent pas réserver'), findsOneWidget);
    expect(find.text('Vous avez fermé les réservations.'), findsOneWidget);
  }, variant: phones);

  testWidgets('a change the server refuses comes back to what it was', (tester) async {
    await openSetup(tester);
    app.bookingSetup.settingsFailure = const ApiException(kind: ApiErrorKind.network);
    await tap(tester, find.byType(AmansiSwitch));
    expect(tester.widget<AmansiSwitch>(find.byType(AmansiSwitch)).value, isTrue);
    expect(app.bookingSetup.settings.acceptsBookings, isTrue);
    await letMessageGo(tester);
  });

  testWidgets('each rule is a question, saved at once, with its example', (tester) async {
    await openRow(tester, 'Les règles');
    expect(find.text('Exemple : arrivé à 19:00, la table est libre à 21:00.'), findsOneWidget);
    await tap(tester, find.text('1 h 30'));
    expect(find.text('Exemple : arrivé à 19:00, la table est libre à 20:30.'), findsOneWidget);
    await tap(tester, find.text('24 h'));
    expect(find.text('Exemple : pour 19:00, il faut réserver avant 19:00 la veille.'), findsOneWidget);
    await tap(tester, find.text('8'));

    final saved = app.bookingSetup.settings;
    expect((saved.acceptsBookings, saved.visitMinutes, saved.minNoticeHours, saved.largestParty), (true, 90, 24, 8));
    await tap(tester, find.byType(AmansiBackButton).last);
    expect(find.text('1 h 30 par table, 24 h avant, 8 personnes au plus'), findsOneWidget);
  }, variant: phones);

  testWidgets('a rule saved before that is not in the short list stays shown', (tester) async {
    app.bookingSetup.settings = app.bookingSetup.settings.copyWith(visitMinutes: 150, largestParty: 10);
    await openRow(tester, 'Les règles');
    bool chosen(String label) => tester.widget<AmansiFilterChip>(find.widgetWithText(AmansiFilterChip, label)).selected;
    expect(chosen('2 h 30'), isTrue);
    expect(chosen('10'), isTrue);
  });

  testWidgets('a day without bookings is added and removed', (tester) async {
    app.bookingSetup.settings = app.bookingSetup.settings.copyWith(closedDays: [DateTime(2027, 2, 14)]);
    await openRow(tester, 'Les règles');
    await tap(tester, find.text('Ajouter un jour'));
    await tap(tester, find.text('OK'));
    expect(app.bookingSetup.settings.closedDays, hasLength(2));
    await tap(tester, find.byIcon(AmansiIcons.close.icon).last);

    expect(app.bookingSetup.settings.closedDays, [DateTime(app.now.year, app.now.month, app.now.day)]);
  });

  Future<void> fail(WidgetTester tester, String code, Finder target, String message) async {
    app.bookingSetup.failure = ApiException(kind: ApiErrorKind.conflict, code: code);
    await tester.tap(target);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining(message), findsOneWidget);
    await letMessageGo(tester);
    app.bookingSetup.failure = null;
  }

  Finder tile(int number) => find.byKey(ValueKey('table-$number'));

  testWidgets('the tables are shown by area, those not in use apart and without their QR code', (tester) async {
    app.bookingSetup.tables = [
      testDiningTable(1, seats: 2),
      testDiningTable(2, area: 'Terrasse'),
      testDiningTable(4, seats: 6, active: false),
    ];
    await openRow(tester, 'Tables et QR codes');
    expect(find.text('1 table, 2 places'), findsOneWidget);
    expect(find.text('Terrasse'), findsOneWidget);
    expect(find.text('1 table, 4 places'), findsOneWidget);
    expect(find.text('Non utilisées'), findsOneWidget);
    await tap(tester, tile(2));
    expect(find.byType(AmansiQrCode), findsOneWidget);
    await tap(tester, find.text('Modifier la table'));
    await tap(tester, find.byType(AmansiBackButton).last);
    await tap(tester, tile(4));
    expect(find.byType(AmansiQrCode), findsNothing);
    expect(find.text('Utiliser cette table'), findsOneWidget);
  }, variant: phones);

  testWidgets('a hundred tables stay a short page', (tester) async {
    app.bookingSetup.tables = [for (var number = 1; number <= 100; number++) testDiningTable(number)];
    await openRow(tester, 'Tables et QR codes');
    final page = find.descendant(of: find.byType(DiningTablesScreen), matching: find.byType(Scrollable)).first;
    expect(tester.state<ScrollableState>(page).position.maxScrollExtent, lessThan(800));
  });

  testWidgets('a table with bookings cannot be stopped, a free one can, and comes back', (tester) async {
    await openRow(tester, 'Tables et QR codes');
    await tap(tester, tile(1));
    await fail(tester, 'TABLE_HAS_BOOKINGS', find.text('Ne plus utiliser'), 'Cette table a des réservations à venir');
    await tap(tester, tile(1));
    await tap(tester, find.text('Ne plus utiliser'));
    expect(find.text('0 table, 0 place'), findsNothing);
    await tap(tester, tile(2));
    await tap(tester, find.text('Utiliser cette table'));

    expect(app.bookingSetup.changes, ['stop table-1', 'use table-2']);
  }, variant: phones);

  testWidgets('a table is changed, and a number already used is explained', (tester) async {
    await openRow(tester, 'Tables et QR codes');
    await tap(tester, tile(1));
    expect(find.text('4 places, Terrasse'), findsOneWidget);
    await tap(tester, find.text('Modifier la table'));
    await tester.enterText(find.byType(EditableText).first, '9');
    await tester.pumpAndSettle();
    await fail(tester, 'TABLE_NUMBER_TAKEN', find.text('Enregistrer'), 'Une autre table porte déjà ce numéro.');
    await tap(tester, find.text('Enregistrer'));

    expect(app.bookingSetup.changes, ['change table-1 9 4 Terrasse']);
    expect(find.descendant(of: tile(1), matching: find.text('9')), findsOneWidget);
    await letMessageGo(tester);
  });

  testWidgets('the view of a customer shows the times customers get', (tester) async {
    app.bookings.clientTimes = [SlotDto(startsAt: DateTime.utc(2026, 12, 29, 19), available: true, remainingSeats: 8)];
    await openRow(tester, 'Voir comme un client');
    await tap(tester, find.byType(BookingHourRow));
    expect(find.text('19:00'), findsOneWidget);
    expect(app.bookings.clientTimesAsked.single, endsWith(' 2'));
    expect(app.bookings.timesAsked, isEmpty);
  }, variant: phones);

  testWidgets('the view of a customer says when booking is closed', (tester) async {
    app.bookingSetup.settings = app.bookingSetup.settings.copyWith(acceptsBookings: false);
    await openRow(tester, 'Voir comme un client');
    expect(find.text('Ce restaurant ne prend pas de réservation en ligne pour le moment.'), findsOneWidget);
    expect(app.bookings.clientTimesAsked, isEmpty);
  });
}
