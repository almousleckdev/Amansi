import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/notifications/data/notification_type.dart';
import 'package:vendor_app/features/notifications/presentation/screens/notification_detail_screen.dart';
import 'package:vendor_app/features/orders/presentation/screens/order_details_screen.dart';
import 'package:vendor_app/features/table_service/presentation/screens/table_visit_screen.dart';

import '../../support/test_orders.dart';
import '../../support/test_visits.dart';
import '../../support/vendor_test_app.dart';

void main() {
  late VendorTestApp app;

  setUp(() => app = VendorTestApp(signedIn: true));

  InboxNotification<NotificationType> notice(NotificationType? type, [Map<String, String> params = const {}]) =>
      InboxNotification(
        id: type?.name ?? 'unknown',
        type: type,
        params: params,
        createdAt: noon.subtract(const Duration(minutes: 5)),
        read: false,
      );

  Future<void> openList(WidgetTester tester) async {
    await app.open(tester);
    await tester.tap(find.byType(AmansiNotificationBell));
    await tester.pumpAndSettle();
  }

  testWidgets('a table request that still waits is explained', (tester) async {
    app.notifications.items = [notice(NotificationType.bookingStillWaiting)];
    await openList(tester);

    expect(find.text('Une réservation attend votre réponse'), findsOneWidget);
    expect(find.text('Répondez au client avant que sa demande ne se ferme.'), findsOneWidget);
  });

  for (final (type, title) in [
    (NotificationType.tableCashAsked, 'Table 6 veut payer en espèces'),
    (NotificationType.tableBillPaid, 'Table 6 a payé'),
  ]) {
    testWidgets('the alert ${type.name} is explained and opens the table', (tester) async {
      app.tables.visits = [testVisit(6)];
      app.notifications.items = [
        notice(type, {'visitId': 'visit6', 'tableNumber': '6'}),
      ];
      await openList(tester);
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();

      expect(find.byType(TableVisitScreen), findsOneWidget);
    });
  }

  testWidgets('the reminders of the day are explained', (tester) async {
    const booking = {'locationName': 'Badala', 'startsAt': '2026-10-10T20:00:00Z', 'partySize': '4'};
    app.notifications.items = [
      notice(NotificationType.bookingConfirmed, booking),
      notice(NotificationType.bookingDaySummary, {...booking, 'bookings': '2'}),
      notice(NotificationType.bookingInOneHour, booking),
      notice(NotificationType.bookingAttendanceDue, booking),
    ];
    await openList(tester);

    expect(find.text('Un client confirme sa venue'), findsOneWidget);
    expect(find.textContaining('2 réservations, la première'), findsOneWidget);
    expect(find.text('Réservation dans une heure'), findsOneWidget);
    expect(find.text('Le client est-il arrivé ?'), findsOneWidget);
    expect(find.textContaining('4 personnes'), findsNWidgets(3));
  });

  testWidgets('the bell next to the orders counts what is unread, and opening the list clears it', (tester) async {
    app.notifications
      ..items = [
        notice(NotificationType.riderAssigned, {'orderReference': 'AMS-1'}),
      ]
      ..unread = 2;
    await app.open(tester);
    final badge = find.descendant(of: find.byKey(AmansiNotificationBell.defaultBadgeKey), matching: find.text('2'));
    expect(badge, findsOneWidget);
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.byType(AmansiNotificationBell));
    await tester.pumpAndSettle();
    expect(find.text('Un livreur vient chercher la commande AMS-1.'), findsOneWidget);
    expect(app.notifications.calls, contains('markAllRead'));

    await tester.tap(find.byType(AmansiBackButton));
    await tester.pumpAndSettle();
    expect(badge, findsNothing);
  });

  testWidgets('every kind of notification has its own words', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 4000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    app.notifications.items = [
      for (final type in NotificationType.values)
        notice(type, {
          'orderReference': 'AMS-1',
          'rating': '4',
          'months': '1',
          'dueAt': '2026-10-10T12:00:00Z',
          'suspendedAt': '2026-10-13T12:00:00Z',
          'offerName': 'Midi',
        }),
    ].take(20).toList();

    await openList(tester);

    final titles = tester.widgetList<AmansiNoticeTile>(find.byType(AmansiNoticeTile)).map((tile) => tile.title);
    expect(titles, hasLength(20));
    expect(titles.toSet(), hasLength(20));
    expect(titles, isNot(contains('Nouvelle notification')));
  });

  testWidgets('a notification about an order opens that order', (tester) async {
    app.orders.orders = [testOrder('NEW1')];
    app.notifications.items = [
      notice(NotificationType.riderAtRestaurant, {'orderReference': 'NEW1', 'orderId': 'id-NEW1'}),
    ];
    await openList(tester);

    await tester.tap(find.text('Le livreur est là'));
    await tester.pumpAndSettle();

    expect(find.byType(OrderDetailsScreen), findsOneWidget);
  });

  testWidgets('a new order at a table opens the table, although it carries the order too', (tester) async {
    app.notifications.items = [
      notice(NotificationType.newTableOrder, {'tableNumber': '4', 'visitId': 'visit-1', 'orderId': 'id-TABLE'}),
    ];
    await openList(tester);

    await tester.tap(find.byType(AmansiNoticeTile));
    await tester.pumpAndSettle();

    expect(find.byType(TableVisitScreen), findsOneWidget);
  });

  testWidgets('the whole team is warned before the list is cleared', (tester) async {
    app.notifications.items = [
      notice(NotificationType.riderAssigned, {'orderReference': 'AMS-1'}),
    ];
    await openList(tester);

    await tester.tap(find.byTooltip('Tout effacer'));
    await tester.pumpAndSettle();
    expect(find.textContaining('toute votre équipe'), findsOneWidget);
    await tester.tap(find.text('Tout effacer'));
    await tester.pumpAndSettle();

    expect(app.notifications.calls, contains('clear'));
    expect(find.text('Aucune notification pour le moment.'), findsOneWidget);
    expect(find.byTooltip('Tout effacer'), findsNothing);
  });

  testWidgets('any other notification opens its details with the reason', (tester) async {
    app.notifications.items = [
      notice(NotificationType.offerRejected, {'offerName': 'Midi', 'reason': 'Trop généreuse'}),
    ];
    await openList(tester);

    await tester.tap(find.text('Offre refusée'));
    await tester.pumpAndSettle();

    expect(find.byType(NotificationDetailScreen), findsOneWidget);
    expect(find.text('Trop généreuse'), findsOneWidget);
  });

  testWidgets('an offer Naddina paused is explained', (tester) async {
    app.notifications.items = [
      notice(NotificationType.offerPaused, {'offerName': 'Midi', 'reason': 'Photo trompeuse'}),
    ];
    await openList(tester);

    await tester.tap(find.text('Offre mise en pause'));
    await tester.pumpAndSettle();

    expect(find.text('Photo trompeuse'), findsOneWidget);
  });

  testWidgets('an empty list and a notification from a newer version are both explained', (tester) async {
    await openList(tester);
    expect(find.text('Aucune notification pour le moment.'), findsOneWidget);

    app.notifications.items = [notice(null)];
    app.push.arrivalController.add(const PushTap(type: 'REVIEW_RECEIVED'));
    await tester.pumpAndSettle();
    expect(find.text('Nouvelle notification'), findsOneWidget);
  });

  testWidgets('without network the list can be tried again', (tester) async {
    app.notifications.failure = const ApiException(kind: ApiErrorKind.network);
    await openList(tester);
    expect(find.byType(AmansiErrorRetry), findsWidgets);

    app.notifications
      ..failure = null
      ..items = [
        notice(NotificationType.reviewReceived, {'rating': '5'}),
      ];
    await tester.tap(find.text('Réessayer').last);
    await tester.pumpAndSettle();

    expect(find.text('Un client vous a donné 5 sur 5.'), findsOneWidget);
  });
}
