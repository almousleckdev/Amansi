import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rider_app/app/rider_tab.dart';
import 'package:rider_app/app/rider_tab_provider.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/features/notifications/data/notification_page_dto.dart';
import 'package:rider_app/features/notifications/data/notification_type.dart';
import 'package:rider_app/features/notifications/presentation/screens/notification_detail_screen.dart';
import 'package:rider_app/features/notifications/presentation/screens/notifications_screen.dart';

import '../../support/dispatch_json.dart';
import '../../support/rider_test_app.dart';
import '../../support/test_formats.dart';

void main() {
  late RiderTestApp app;

  setUp(() => app = RiderTestApp());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester) async {
    await app.pump(tester, const NotificationsScreen());
    await settle(tester);
  }

  testWidgets('says the driver is all caught up when there is nothing', (tester) async {
    await open(tester);

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Vous êtes à jour.'), findsOneWidget);
  });

  testWidgets('explains what Naddina decided about the account or a help request', (tester) async {
    app.notifications.pages[0] = NotificationPageDto.fromJson(
      notificationPageJson([
        notificationJson(id: 'a', type: 'DRIVER_SUSPENDED', params: {'reason': 'Plaintes'}),
        notificationJson(id: 'b', type: 'DRIVER_REACTIVATED', params: {}),
        notificationJson(id: 'c', type: 'DRIVER_DEACTIVATED', params: {'reason': 'Fraude'}),
        notificationJson(id: 'd', type: 'SUPPORT_REQUEST_RESOLVED', params: {'requestId': 'r-1'}),
      ]),
      NotificationType.tryParse,
    );
    await open(tester);

    for (final text in ['Compte suspendu', 'Plaintes', 'Compte réactivé', 'Compte désactivé', 'Fraude']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text("Votre demande d'aide a été traitée."), findsOneWidget);
  });

  testWidgets('describes each kind of notification with its details and how long ago it happened', (tester) async {
    app.notifications.pages[0] = NotificationPageDto.fromJson(
      notificationPageJson([
        notificationJson(id: 'a'),
        notificationJson(
          id: 'b',
          type: 'EARNING_ADDED',
          params: {'orderReference': 'AMS-4587', 'amountMinorUnits': '1850', 'currency': 'XOF'},
          at: '2026-09-26T10:00:00Z',
        ),
        notificationJson(
          id: 'c',
          type: 'WITHDRAWAL_PAID',
          params: {'amountMinorUnits': '5000', 'currency': 'XOF'},
          at: '2026-09-25T10:00:00Z',
          read: true,
        ),
        notificationJson(
          id: 'd',
          type: 'WITHDRAWAL_REJECTED',
          params: {'amountMinorUnits': '1000', 'currency': 'XOF', 'reason': 'Compte invalide'},
          at: '2026-09-26T11:59:30Z',
        ),
        notificationJson(id: 'e', type: 'SOMETHING_NEW', params: {}, at: '2026-09-23T12:00:00Z'),
      ]),
      NotificationType.tryParse,
    );
    await open(tester);

    expect(find.text('Nouvelle livraison disponible'), findsOneWidget);
    expect(find.text('Restaurant Le Jardin • 2,4 km'), findsOneWidget);
    expect(find.text('Gain ajouté'), findsOneWidget);
    expect(find.text('Livraison #AMS-4587 • ${frenchAmount(1850)}'), findsOneWidget);
    expect(find.text('Paiement reçu'), findsOneWidget);
    expect(find.text('${frenchAmount(5000)} envoyé sur votre compte'), findsOneWidget);
    expect(find.text('Retrait refusé'), findsOneWidget);
    expect(find.text('Compte invalide'), findsOneWidget);
    expect(find.text('Notification'), findsOneWidget);
  });

  testWidgets('tells the driver when Naddina assigned a delivery or unlocked a delivery code', (tester) async {
    app.notifications.pages[0] = NotificationPageDto.fromJson(
      notificationPageJson([
        notificationJson(id: 'a', type: 'DELIVERY_ASSIGNED_BY_ADMIN', params: {'orderReference': 'AMS-9'}),
        notificationJson(id: 'b', type: 'DELIVERY_CODE_UNLOCKED', params: {'orderReference': 'AMS-9'}),
      ]),
      NotificationType.tryParse,
    );
    await open(tester);

    expect(find.text('Livraison assignée'), findsOneWidget);
    expect(find.text('Naddina vous a assigné la commande AMS-9.'), findsOneWidget);
    expect(find.text('Code de livraison débloqué'), findsOneWidget);
    expect(find.text('Vous pouvez saisir de nouveau le code de la commande AMS-9.'), findsOneWidget);
  });

  testWidgets('tells the driver when the app stopped sending the position and they were set offline', (tester) async {
    app.notifications.pages[0] = NotificationPageDto.fromJson(
      notificationPageJson([notificationJson(id: 'c', type: 'DRIVER_SET_OFFLINE', params: {})]),
      NotificationType.tryParse,
    );
    await open(tester);

    expect(find.text('Vous êtes hors ligne'), findsOneWidget);
    expect(find.text('Ouvrez l\'app pour recevoir des commandes.'), findsOneWidget);
  });

  testWidgets('the rider clears the list once they confirm', (tester) async {
    app.notifications.pages[0] = NotificationPageDto.fromJson(
      notificationPageJson([notificationJson()]),
      NotificationType.tryParse,
    );
    await open(tester);

    await tester.tap(find.byTooltip('Tout effacer'));
    await settle(tester);
    await tester.tap(find.text('Tout effacer'));
    await settle(tester);
    await settle(tester);

    expect(app.notifications.calls, contains('clear'));
    expect(find.text('Nouvelle livraison disponible'), findsNothing);
    expect(find.byTooltip('Tout effacer'), findsNothing);
  });

  testWidgets('opening the screen marks everything as read', (tester) async {
    app.notifications.unread = 3;
    app.notifications.pages[0] = NotificationPageDto.fromJson(
      notificationPageJson([notificationJson()]),
      NotificationType.tryParse,
    );
    await open(tester);

    expect(app.notifications.calls, contains('markAllRead'));
    expect(app.notifications.unread, 0);
  });

  testWidgets('loads the next page when the driver scrolls down', (tester) async {
    app.notifications.pages
      ..clear()
      ..addAll([
        NotificationPageDto.fromJson(
          notificationPageJson([for (var i = 0; i < 20; i++) notificationJson(id: 'p$i')], size: 20, total: 25),
          NotificationType.tryParse,
        ),
        NotificationPageDto.fromJson(
          notificationPageJson([for (var i = 0; i < 5; i++) notificationJson(id: 'q$i')], page: 1, size: 20, total: 25),
          NotificationType.tryParse,
        ),
      ]);
    await open(tester);

    await tester.drag(find.byType(InboxList<NotificationType>), const Offset(0, -9000));
    await settle(tester);
    await settle(tester);

    expect(app.notifications.calls, contains('page:1'));
  });

  testWidgets('English wording is available', (tester) async {
    final english = RiderTestApp(locale: const Locale('en'));
    english.notifications.pages[0] = NotificationPageDto.fromJson(
      notificationPageJson([notificationJson()]),
      NotificationType.tryParse,
    );
    await english.pump(tester, const NotificationsScreen());
    await settle(tester);

    expect(find.text('New delivery available'), findsOneWidget);
  });

  testWidgets('leaving before the notifications are marked as read does not fail', (tester) async {
    app.notifications.markLatency = const Duration(milliseconds: 600);
    await open(tester);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 700));

    expect(tester.takeException(), isNull);
  });

  testWidgets('being unable to mark the notifications as read does not fail the screen', (tester) async {
    app.notifications.markError = const ApiException(kind: ApiErrorKind.network);
    await open(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Notifications'), findsOneWidget);
  });

  group('details', () {
    Future<void> openEarning(WidgetTester tester) async {
      app.notifications.pages[0] = NotificationPageDto.fromJson(
        notificationPageJson([
          notificationJson(
            id: 'b',
            type: 'EARNING_ADDED',
            params: {'orderReference': 'AMS-4587', 'amountMinorUnits': '1850', 'currency': 'XOF'},
          ),
        ]),
        NotificationType.tryParse,
      );
      await open(tester);
      await tester.tap(find.text('Gain ajouté'));
      await settle(tester);
      await settle(tester);
    }

    testWidgets('a notification opens its own screen with the facts', (tester) async {
      await openEarning(tester);

      expect(find.byType(NotificationDetailScreen), findsOneWidget);
      expect(find.text('AMS-4587'), findsOneWidget);
      expect(find.text(frenchAmount(1850)), findsOneWidget);
      expect(find.text('Raison'), findsNothing);
    });

    testWidgets('an earning leads to the earnings tab', (tester) async {
      await openEarning(tester);
      final container = ProviderScope.containerOf(tester.element(find.byType(NotificationDetailScreen)));

      await tester.tap(find.text('Voir mes gains'));
      await settle(tester);

      expect(container.read(riderTabProvider), RiderTab.earnings);
    });

    testWidgets('an unread notification is marked until it is opened', (tester) async {
      await openEarning(tester);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await settle(tester);
      await settle(tester);

      expect(find.text('Gain ajouté'), findsOneWidget);
      expect(find.byKey(AmansiNoticeTile.unreadKey), findsNothing);
    });

    testWidgets('only the unread ones carry the mark', (tester) async {
      app.notifications.pages[0] = NotificationPageDto.fromJson(
        notificationPageJson([notificationJson(id: 'a'), notificationJson(id: 'b', read: true)]),
        NotificationType.tryParse,
      );
      await open(tester);

      expect(find.byKey(AmansiNoticeTile.unreadKey), findsOneWidget);
    });
  });
}
