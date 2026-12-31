import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/core/widgets/action_button.dart';
import 'package:vendor_app/features/bookings/presentation/screens/booking_setup_screen.dart';
import 'package:vendor_app/features/bookings/presentation/widgets/bookings_start.dart';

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
    await tap(tester, find.byType(AmansiIconButton).last);
    expect(find.byType(BookingSetupScreen), findsOneWidget);
  }

  Future<void> letMessageGo(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  }

  Finder more(int seats) =>
      find.descendant(of: find.byKey(ValueKey(seats)), matching: find.byKey(AmansiQuantityStepper.incrementKey));

  testWidgets('a restaurant without tables is guided, then sees its bookings', (tester) async {
    app.bookingSetup.tables = [];
    await openBookings(tester);
    expect(find.byType(BookingsStart), findsOneWidget);
    expect(find.text('Fait'), findsOneWidget);
    await tap(tester, find.text('Ajouter mes tables'));
    await tap(tester, more(2));
    await tap(tester, more(4));
    await tap(tester, more(4));
    expect(find.text('3 tables, 10 places'), findsOneWidget);
    await tap(tester, find.text('Enregistrer'));

    expect(app.bookingSetup.changes, ['start badalabougou 1 2 0']);
    expect(find.byType(BookingsStart), findsNothing);
    expect(find.text('Aucune demande'), findsOneWidget);
    await letMessageGo(tester);
  }, variant: phones);

  testWidgets('with several addresses, only the one without tables is guided', (tester) async {
    app.bookingSetup.tables = [];
    app.locations.locations = [testLocation(), testLocation(id: 'aci', name: 'ACI 2000', bookingSeats: 20)];
    await openBookings(tester);
    expect(find.byType(BookingsStart), findsNothing);
    await tap(tester, find.text('Agenda'));
    expect(find.byType(BookingsStart), findsOneWidget);
    await tap(tester, find.text('ACI 2000'));
    expect(find.byType(BookingsStart), findsNothing);
  });

  testWidgets('the rules are changed and saved together', (tester) async {
    await openSetup(tester);
    expect(tester.widget<ActionButton>(find.byType(ActionButton)).onPressed, isNull);
    await tap(tester, find.text('2 h avant'));
    await tap(tester, find.text('24 h avant'));
    await tap(tester, find.text('2 h'));
    await tap(tester, find.text('1 h 30'));
    await tap(tester, find.byType(AmansiSwitch));
    expect(find.text('Les clients ne peuvent pas réserver.'), findsOneWidget);
    await tap(tester, find.text('Enregistrer'));

    final saved = app.bookingSetup.settings;
    expect((saved.acceptsBookings, saved.visitMinutes, saved.minNoticeHours, saved.largestParty), (false, 90, 24, 20));
    expect(find.byType(BookingSetupScreen), findsNothing);
    await letMessageGo(tester);
  }, variant: phones);

  testWidgets('a day without bookings is added and removed', (tester) async {
    app.bookingSetup.settings = app.bookingSetup.settings.copyWith(closedDays: [DateTime(2027, 2, 14)]);
    await openSetup(tester);
    await tap(tester, find.text('Ajouter un jour'));
    await tap(tester, find.text('OK'));
    expect(find.byIcon(AmansiIcons.close.icon), findsNWidgets(2));
    await tap(tester, find.byIcon(AmansiIcons.close.icon).last);
    await tap(tester, find.text('Enregistrer'));

    expect(app.bookingSetup.settings.closedDays, [DateTime(app.now.year, app.now.month, app.now.day)]);
    await letMessageGo(tester);
  });

  testWidgets('tables that were created are not created twice when the rules fail', (tester) async {
    app.bookingSetup
      ..tables = []
      ..settingsFailure = const ApiException(kind: ApiErrorKind.network);
    await openBookings(tester);
    await tap(tester, find.text('Ajouter mes tables'));
    await tap(tester, more(8));
    await tap(tester, find.byType(AmansiSwitch));
    await tap(tester, find.text('Enregistrer'));
    expect(find.byType(BookingSetupScreen), findsOneWidget);
    expect(find.text('Table 1'), findsOneWidget);
    await letMessageGo(tester);
    app.bookingSetup.settingsFailure = null;
    await tap(tester, find.text('Enregistrer'));

    expect(app.bookingSetup.changes.where((change) => change.startsWith('start')), hasLength(1));
    expect(app.bookingSetup.settings.acceptsBookings, isFalse);
    await letMessageGo(tester);
  });

  testWidgets('a table is added, and a number already used is explained', (tester) async {
    await openSetup(tester);
    expect(find.text('1 table, 4 places'), findsOneWidget);
    expect(find.text('Non utilisée'), findsOneWidget);
    await tap(tester, find.text('Ajouter une table'));
    await tester.enterText(find.byType(EditableText).first, '1');
    await tester.enterText(find.byType(EditableText).last, 'Étage');
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(AmansiQuantityStepper.incrementKey));
    app.bookingSetup.failure = const ApiException(kind: ApiErrorKind.conflict, code: 'TABLE_NUMBER_TAKEN');
    await tester.tap(find.text('Enregistrer'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Une autre table porte déjà ce numéro.'), findsOneWidget);
    await letMessageGo(tester);

    app.bookingSetup.failure = null;
    await tester.enterText(find.byType(EditableText).first, '3');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Enregistrer'));
    expect(app.bookingSetup.changes, ['add 3 5 Étage']);
    expect(find.text('5 places · Étage'), findsOneWidget);
    await letMessageGo(tester);
  }, variant: phones);

  testWidgets('a table with bookings cannot be stopped, a free one can', (tester) async {
    await openSetup(tester);
    await tap(tester, find.text('Table 1'));
    app.bookingSetup.failure = const ApiException(kind: ApiErrorKind.conflict, code: 'TABLE_HAS_BOOKINGS');
    await tester.tap(find.text('Ne plus utiliser cette table'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('Cette table a des réservations à venir'), findsOneWidget);
    await letMessageGo(tester);

    app.bookingSetup.failure = null;
    await tap(tester, find.text('Ne plus utiliser cette table'));
    expect(app.bookingSetup.changes, ['stop table-1']);
    expect(find.text('Non utilisée'), findsNWidgets(2));
    await letMessageGo(tester);
  });
}
