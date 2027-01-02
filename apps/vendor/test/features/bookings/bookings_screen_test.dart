import 'dart:async';

import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_chat/testing.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/account/data/business_status.dart';
import 'package:vendor_app/features/account/data/vendor_account.dart';
import 'package:vendor_app/features/account/data/vendor_permission.dart';
import 'package:vendor_app/features/bookings/data/attendance_action.dart';
import 'package:vendor_app/features/bookings/data/table_choice.dart';
import 'package:vendor_app/features/bookings/presentation/screens/booking_details_screen.dart';
import 'package:vendor_app/features/bookings/presentation/screens/booking_page_screen.dart';
import 'package:vendor_app/features/bookings/presentation/widgets/agenda_day_bar.dart';

import '../../support/test_bookings.dart';
import '../../support/test_location.dart';
import '../../support/vendor_test_app.dart';

void main() {
  Finder contact(String label) =>
      find.byWidgetPredicate((widget) => widget is AmansiContactButton && widget.label == label);

  const phones = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});
  const messageStays = Duration(seconds: 3);
  late VendorTestApp app;

  setUp(() => app = VendorTestApp(signedIn: true));

  Future<void> tap(WidgetTester tester, Finder target) async {
    if (target.hitTestable().evaluate().isEmpty) await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Finder button(String label) => find.widgetWithText(AmansiButton, label).last;

  Finder tile(int table) => find.byKey(ValueKey('table-$table'));

  void useTallPhone(WidgetTester tester) {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 1600);
    addTearDown(tester.view.reset);
  }

  Future<void> openBookings(WidgetTester tester) async {
    useTallPhone(tester);
    await app.open(tester);
    await tap(tester, find.text('Restaurant'));
    await tap(tester, find.text('Réservations'));
  }

  Future<void> openRequests(WidgetTester tester) async {
    await openBookings(tester);
    await tap(tester, find.text('À répondre'));
  }

  Future<void> openHistory(WidgetTester tester) => tap(tester, find.text('Historique'));

  Future<void> goBack(WidgetTester tester) => tap(tester, find.byType(AmansiBackButton).last);

  Future<void> openTomorrow(WidgetTester tester) async {
    await tap(tester, find.byKey(AgendaDayBar.nextKey));
  }

  testWidgets('the tile counts the requests, and each list has its own bookings', (tester) async {
    app.bookings.bookings = [
      testBooking('b1', note: 'Près de la fenêtre'),
      testBooking('b2', status: BookingStatus.accepted, guests: 2),
      testBooking('b3', status: BookingStatus.declined, guests: 7, reason: 'Complet'),
    ];
    useTallPhone(tester);
    await app.open(tester);
    await tap(tester, find.text('Restaurant'));
    final tile = find.ancestor(of: find.text('Réservations'), matching: find.byType(AmansiFeatureTile));
    expect(find.descendant(of: tile, matching: find.text('1')), findsOneWidget);

    await tap(tester, find.text('Réservations'));
    expect(find.text('1 sur 1'), findsOneWidget);
    await tap(tester, find.text('À répondre'));
    expect(find.text('4 personnes, Anniversaire'), findsOneWidget);
    expect(find.text('Près de la fenêtre'), findsOneWidget);
    expect(find.text('2 personnes, Anniversaire'), findsNothing);

    await goBack(tester);
    await openTomorrow(tester);
    expect(find.text('2 personnes, Anniversaire'), findsOneWidget);
    await openHistory(tester);
    expect(find.text('Motif : Complet'), findsOneWidget);
  }, variant: phones);

  testWidgets('accepting a request puts it in the agenda', (tester) async {
    app.bookings.bookings = [testBooking('b1')];
    await openRequests(tester);
    await tap(tester, button('Accepter'));

    expect(app.bookings.actions, ['accept b1']);
    expect(find.text('Aucune demande'), findsOneWidget);
    await goBack(tester);
    expect(find.text('À répondre'), findsNothing);
    await openTomorrow(tester);
    expect(find.text('Attendu'), findsOneWidget);
    await tester.pump(messageStays);
  }, variant: phones);

  testWidgets('refusing asks for a reason the customer will read', (tester) async {
    app.bookings.bookings = [testBooking('b1')];
    await openRequests(tester);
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
    await openRequests(tester);
    await tap(tester, find.text('4 personnes, Anniversaire'));

    expect(find.byType(BookingDetailsScreen), findsOneWidget);
    expect(find.text('Riz au gras'), findsOneWidget);
    expect(find.text('Sauce à part'), findsOneWidget);
    expect(find.text('Rien n\'est payé d\'avance.'), findsOneWidget);
    await tap(tester, contact('Appeler le client'));
    expect(app.openedLinks, [Uri.parse('tel:+22370000001')]);

    await tap(tester, button('Accepter'));
    expect(find.byType(BookingDetailsScreen), findsNothing);
    await tester.pump(messageStays);
  }, variant: phones);

  testWidgets('an accepted booking can be cancelled from its details', (tester) async {
    app.bookings.bookings = [testBooking('b1', status: BookingStatus.accepted)];
    await openBookings(tester);
    await openTomorrow(tester);
    expect(find.widgetWithText(AmansiButton, 'Annuler la réservation'), findsNothing);
    await tap(tester, find.text('4 personnes, Anniversaire'));
    await tap(tester, button('Annuler la réservation'));
    await tap(tester, find.text('Nous serons fermés'));
    await tap(tester, button('Annuler la réservation'));

    expect(app.bookings.actions, ['cancel b1 Nous serons fermés']);
    expect(find.byType(BookingDetailsScreen), findsNothing);
  });

  testWidgets('a booking whose time has passed cannot be answered', (tester) async {
    app.bookings.bookings = [testBooking('b1', startsIn: const Duration(hours: -2))];
    await openBookings(tester);
    await openHistory(tester);

    expect(find.text('4 personnes, Anniversaire'), findsOneWidget);
    expect(find.widgetWithText(AmansiButton, 'Accepter'), findsNothing);
  });

  for (final (code, message) in [
    ('BOOKING_SLOT_FULL', 'Il ne reste pas assez de places à cette heure.'),
    ('BOOKING_PASSED', "L'heure de cette réservation est passée."),
  ]) {
    testWidgets('$code is explained and the request stays', (tester) async {
      app.bookings.bookings = [testBooking('b1')];
      app.bookings.actionFailure = ApiException(kind: ApiErrorKind.domainRuleViolated, code: code);
      await openRequests(tester);
      await tester.tap(button('Accepter'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text(message), findsOneWidget);
      expect(find.text('4 personnes, Anniversaire'), findsOneWidget);
      await tester.pump(messageStays);
    });
  }

  testWidgets('a booking changed by the customer reloads the list', (tester) async {
    app.bookings.bookings = [testBooking('b1')];
    await openRequests(tester);
    app.bookings
      ..actionFailure = const ApiException(kind: ApiErrorKind.conflict)
      ..bookings = [testBooking('b1', guests: 9)];
    await tap(tester, button('Accepter'));

    expect(find.text('9 personnes, Anniversaire'), findsOneWidget);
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
    expect(find.text('4 personnes, Anniversaire'), findsOneWidget);
    expect(find.byType(AmansiButton), findsNothing);
    await tap(tester, find.text('À répondre'));

    expect(find.text('4 personnes, Anniversaire'), findsOneWidget);
    expect(find.byType(AmansiButton), findsNothing);
  });

  testWidgets('a new request appears while the day and the list are open', (tester) async {
    await openBookings(tester);
    expect(find.text('À répondre'), findsNothing);
    app.bookings.bookings = [testBooking('b1')];
    app.push.arrivalController.add(const PushTap(type: 'NEW_BOOKING_REQUEST'));
    await tester.pumpAndSettle();
    expect(find.text('1 sur 1'), findsOneWidget);
    await tap(tester, find.text('À répondre'));
    expect(find.text('4 personnes, Anniversaire'), findsOneWidget);

    app.bookings.bookings = [testBooking('b1'), testBooking('b2', guests: 3)];
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(find.text('3 personnes, Anniversaire'), findsOneWidget);
  });

  testWidgets('older bookings come while scrolling', (tester) async {
    app.bookings.bookings = [
      for (var i = 1; i <= 25; i++) testBooking('b$i', status: BookingStatus.declined, guests: i),
    ];
    await openBookings(tester);
    await openHistory(tester);
    await tester.scrollUntilVisible(
      find.text('25 personnes, Anniversaire'),
      400,
      scrollable: find.descendant(of: find.byType(AmansiRefreshableList).last, matching: find.byType(Scrollable)).first,
    );

    expect(find.text('25 personnes, Anniversaire'), findsOneWidget);
  });

  testWidgets('without network the list can be tried again', (tester) async {
    await openBookings(tester);
    app.bookings.listFailure = const ApiException(kind: ApiErrorKind.network);
    await openHistory(tester);
    app.bookings
      ..listFailure = null
      ..bookings = [testBooking('b1', status: BookingStatus.declined)];
    await tap(tester, find.text('Réessayer'));

    expect(find.text('4 personnes, Anniversaire'), findsOneWidget);
  });

  testWidgets('the agenda shows who comes, their table and the busiest hour', (tester) async {
    app.bookings.bookings = [
      testBooking('b1', status: BookingStatus.accepted, client: 'Aminata Diallo', tables: [testTable(5)]),
      testBooking('b2', status: BookingStatus.accepted, guests: 8, startsIn: const Duration(hours: 25)),
    ];
    await openBookings(tester);
    expect(find.text('Aucune réservation ce jour'), findsOneWidget);
    await tap(tester, find.textContaining('Prochain jour réservé'));
    expect(find.textContaining('Prochain jour réservé'), findsNothing);

    expect(find.text('Aminata Diallo'), findsOneWidget);
    expect(find.text('Table 5'), findsOneWidget);
    expect(tester.widget<AmansiFactTiles>(find.byType(AmansiFactTiles)).facts.map((fact) => fact.value), [
      '2',
      '12',
      '9',
    ]);
    expect(find.text('Midi'), findsOneWidget);
    expect(find.text('Soir'), findsNothing);
    await tester.ensureVisible(find.byKey(AmansiBarChart.barKey(0)));
    await tester.pumpAndSettle();
    expect(find.text('À 13:00 : 12 personnes pour 40 places'), findsOneWidget);
    await tester.tap(find.byKey(AmansiBarChart.barKey(0)), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('À 12:00 : 4 personnes pour 40 places'), findsOneWidget);
  }, variant: phones);

  testWidgets('the day is chosen in the date picker of the phone, never before today', (tester) async {
    await openBookings(tester);
    expect(tester.widget<AmansiIconButton>(find.byKey(AgendaDayBar.previousKey)).onPressed, isNull);
    await openTomorrow(tester);
    expect(tester.widget<AmansiIconButton>(find.byKey(AgendaDayBar.previousKey)).onPressed, isNotNull);
    await tap(tester, find.byKey(AgendaDayBar.dayKey));
    final onIphone = debugDefaultTargetPlatformOverride == TargetPlatform.iOS;
    expect(find.byType(CupertinoDatePicker), onIphone ? findsOneWidget : findsNothing);
    expect(find.byType(DatePickerDialog), onIphone ? findsNothing : findsOneWidget);
    await tap(tester, find.text('OK'));
    expect(find.byKey(AgendaDayBar.dayKey), findsOneWidget);
  }, variant: phones);

  testWidgets('each address has its own agenda', (tester) async {
    app.locations.locations = [testLocation(), testLocation(id: 'aci', name: 'ACI 2000')];
    await openBookings(tester);
    await tap(tester, find.text('ACI 2000'));

    expect(app.bookings.agendas.map((agenda) => agenda.split(' ').first).toSet(), {'badalabougou', 'aci'});
  });

  testWidgets('a request is accepted with the tables the restaurant chose', (tester) async {
    app.bookings
      ..bookings = [testBooking('b1', guests: 6)]
      ..choices = [
        TableChoice(table: testTable(1, seats: 8), free: true, proposed: true),
        TableChoice(table: testTable(2), free: true, proposed: false),
        TableChoice(table: testTable(3), free: false, proposed: false),
        TableChoice(table: testTable(4, area: 'Terrasse'), free: true, proposed: false),
      ];
    await openRequests(tester);
    await tap(tester, find.text('6 personnes, Anniversaire'));
    expect(button('Accepter, table 1'), findsOneWidget);
    await tap(tester, button('Changer de table'));
    expect(find.text('Terrasse'), findsOneWidget);
    expect(find.text('Le client sera prévenu du changement.'), findsNothing);
    await tap(tester, tile(1));
    await tap(tester, tile(3));
    await tap(tester, tile(2));
    expect(find.text('4 places pour 6 personnes'), findsOneWidget);
    expect(tester.widget<AmansiButton>(button('Mettre à la table 2')).onPressed, isNull);
    await tap(tester, tile(4));
    await tap(tester, button('Mettre aux tables 2, 4'));
    await tap(tester, button('Accepter, tables 2, 4'));

    expect(app.bookings.actions, ['accept b1 table-2 table-4']);
    await tester.pump(messageStays);
  }, variant: phones);

  testWidgets('a bigger table replaces the one chosen before', (tester) async {
    app.bookings
      ..bookings = [testBooking('b1')]
      ..choices = [
        TableChoice(table: testTable(1), free: true, proposed: true),
        TableChoice(table: testTable(2), free: true, proposed: false),
      ];
    await openBookings(tester);
    await tap(tester, find.text('4 personnes, Anniversaire'));
    await tap(tester, button('Changer de table'));
    await tap(tester, tile(2));

    expect(button('Mettre à la table 2'), findsOneWidget);
  });

  testWidgets('an accepted booking moves to another table at once, with a word for the guest', (tester) async {
    app.bookings
      ..bookings = [
        testBooking('b1', status: BookingStatus.accepted, tables: [testTable(1)]),
      ]
      ..choices = [
        TableChoice(table: testTable(1), free: true, proposed: true),
        TableChoice(table: testTable(2), free: true, proposed: false),
      ];
    await openBookings(tester);
    await openTomorrow(tester);
    await tap(tester, find.text('4 personnes, Anniversaire'));
    await tap(tester, button('Changer de table'));
    expect(find.text('Le client sera prévenu du changement.'), findsOneWidget);
    expect(tester.widget<AmansiButton>(button('Mettre à la table 1')).onPressed, isNull);
    await tap(tester, tile(2));
    await tester.enterText(find.byType(AmansiTextField).last, ' Plus au calme ');
    await tap(tester, button('Mettre à la table 2'));

    expect(app.bookings.actions, ['move b1 table-2 Plus au calme']);
    expect(tester.widget<AmansiFactTiles>(find.byType(AmansiFactTiles)).facts.last.value, '2');
  }, variant: phones);

  testWidgets('the day answers the first request with the proposed table', (tester) async {
    app.bookings
      ..bookings = [testBooking('b1', client: 'Awa Keita', withDishes: true), testBooking('b2', guests: 2)]
      ..choices = [TableChoice(table: testTable(6), free: true, proposed: true)];
    await openBookings(tester);
    expect(find.text('1 sur 2'), findsOneWidget);
    expect(find.text('Awa Keita'), findsOneWidget);
    expect(find.text('4 personnes, Anniversaire, 2 plats'), findsOneWidget);
    await tap(tester, button('Accepter, table 6'));

    expect(app.bookings.actions, ['accept b1 table-6']);
    expect(find.text('1 sur 1'), findsOneWidget);
    expect(find.text('2 personnes, Anniversaire'), findsOneWidget);
    await tester.pump(messageStays);
  }, variant: phones);

  testWidgets('the details say how often the client came, and open the chat', (tester) async {
    app.bookings.bookings = [testBooking('b1', status: BookingStatus.accepted, client: 'Awa Keita', earlierVisits: 2)];
    await openBookings(tester);
    await openTomorrow(tester);
    app.chat.detail = chatConversation(id: 'chat-1', name: 'Awa Keita', orderReference: null);
    await tap(tester, find.text('Awa Keita'));
    expect(find.text('3e visite chez vous'), findsOneWidget);
    await tap(tester, contact('Écrire au client'));

    expect(app.chat.calls, contains('booking:b1'));
  }, variant: phones);

  testWidgets('a booking added by the restaurant has no chat and nobody is told', (tester) async {
    app.bookings
      ..bookings = [
        testBooking(
          'b1',
          status: BookingStatus.accepted,
          client: 'Moussa',
          addedByRestaurant: true,
          tables: [testTable(1)],
        ),
      ]
      ..choices = [
        TableChoice(table: testTable(1), free: true, proposed: true),
        TableChoice(table: testTable(2), free: true, proposed: false),
      ];
    await openBookings(tester);
    await openTomorrow(tester);
    await tap(tester, find.text('Moussa'));
    expect(contact('Écrire au client'), findsNothing);
    await tap(tester, button('Changer de table'));

    expect(find.text('Le client sera prévenu du changement.'), findsNothing);
  });

  testWidgets('the chat opens the booking by its number', (tester) async {
    app.bookings.bookings = [testBooking('b1', client: 'Awa Keita')];
    await app.open(tester);
    final context = tester.element(find.byType(AmansiNavBar));
    unawaited(
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const BookingPageScreen(bookingId: 'b1'))),
    );
    await tester.pumpAndSettle();

    expect(find.byType(BookingDetailsScreen), findsOneWidget);
    expect(find.text('Awa Keita'), findsOneWidget);
  });

  testWidgets('the arrival, the departure and a mistake are recorded', (tester) async {
    app.bookings.bookings = [
      testBooking(
        'b1',
        status: BookingStatus.accepted,
        startsIn: const Duration(minutes: -20),
        actions: const [AttendanceAction.arrived, AttendanceAction.noShow],
      ),
    ];
    await openBookings(tester);
    await tap(tester, find.text('4 personnes, Anniversaire'));
    expect(find.text('Annuler la réservation'), findsNothing);
    await tap(tester, button('Le client est arrivé'));
    expect(find.text('À table'), findsOneWidget);
    await tap(tester, button('Libérer la table'));
    expect(find.text('Parti'), findsOneWidget);
    await tap(tester, button('Corriger'));
    await tap(tester, button('Pas venu'));
    expect(find.text('Pas venu'), findsOneWidget);

    expect(app.bookings.actions, ['arrived b1', 'left b1', 'clear b1', 'noShow b1']);
  }, variant: phones);

  testWidgets('an arrival recorded too early is explained', (tester) async {
    app.bookings
      ..bookings = [
        testBooking(
          'b1',
          status: BookingStatus.accepted,
          startsIn: const Duration(hours: 1),
          actions: const [AttendanceAction.arrived],
        ),
      ]
      ..actionFailure = const ApiException(kind: ApiErrorKind.domainRuleViolated, code: 'BOOKING_TOO_EARLY');
    await openBookings(tester);
    await tap(tester, find.text('4 personnes, Anniversaire'));
    await tester.tap(button('Le client est arrivé'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text("C'est encore trop tôt pour cela."), findsOneWidget);
    expect(find.text('Attendu'), findsOneWidget);
    await tester.pump(messageStays);
  });

  testWidgets('the day says how many people wait for a table', (tester) async {
    app.bookings.waiting = 3;
    await openBookings(tester);

    expect(find.text('3 personnes attendent une table ce jour-là.'), findsOneWidget);
  });
}
