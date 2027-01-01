import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/core/widgets/error_retry_view.dart';
import 'package:user_app/features/notifications/data/notification_type.dart';
import 'package:user_app/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import 'support/fake_notifications_repository.dart';

Future<void> _pump(WidgetTester tester, FakeNotificationsRepository repository) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [notificationsRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const NotificationsScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('explains an order the restaurant never answered, a change of rider and a blocked account', (
    tester,
  ) async {
    const order = {'orderReference': 'AMS-1', 'businessName': 'Chez Awa'};
    final repository = FakeNotificationsRepository()
      ..items = [
        buildNotification(id: 'a', type: NotificationType.orderCancelledNoAnswer, params: order),
        buildNotification(id: 'b', type: NotificationType.riderChanged, params: order),
        buildNotification(id: 'c', type: NotificationType.accountBlocked, params: const {'reason': 'Fraude'}),
        buildNotification(id: 'd', type: NotificationType.accountUnblocked, params: const {}),
      ];
    await _pump(tester, repository);

    expect(find.text("Chez Awa n'a pas répondu à la commande AMS-1. Vous serez remboursé."), findsOneWidget);
    expect(find.text('Nous cherchons un autre livreur pour la commande AMS-1.'), findsOneWidget);
    expect(find.text('Fraude'), findsOneWidget);
    expect(find.text('Compte débloqué'), findsOneWidget);
  });

  testWidgets('the reminder of the evening before leads to the booking', (tester) async {
    final repository = FakeNotificationsRepository()
      ..items = [
        buildNotification(
          id: 'a',
          type: NotificationType.bookingTomorrow,
          params: {'businessName': 'Chez Awa', 'bookingId': 'b-1', 'startsAt': '2026-12-31T20:00:00Z'},
        ),
      ];
    await _pump(tester, repository);

    await tester.tap(find.text('Votre table demain'));
    await tester.pumpAndSettle();

    expect(find.text('Voir la réservation'), findsOneWidget);
  });

  testWidgets('another table is told with every table number', (tester) async {
    final repository = FakeNotificationsRepository()
      ..items = [
        buildNotification(
          id: 'a',
          type: NotificationType.bookingTableChanged,
          params: const {'businessName': 'Chez Awa', 'bookingId': 'b-1', 'tables': '8, 9'},
        ),
      ];
    await _pump(tester, repository);

    expect(find.text('Votre table a changé'), findsOneWidget);
    expect(find.text('Nouvelle table chez Chez Awa : 8, 9.'), findsOneWidget);
  });

  testWidgets('a promotion and a new restaurant nearby lead to the restaurant', (tester) async {
    final repository = FakeNotificationsRepository()
      ..items = [
        buildNotification(
          id: 'a',
          type: NotificationType.promotionNearby,
          params: const {'businessName': 'Chez Awa', 'promotionName': 'Ramadan', 'locationId': 'loc-1'},
        ),
        buildNotification(
          id: 'b',
          type: NotificationType.restaurantOpenedNearby,
          params: const {'businessName': 'Chez Bakary', 'locationId': 'loc-2'},
        ),
      ];
    await _pump(tester, repository);
    expect(find.text('Chez Bakary livre chez vous.'), findsOneWidget);

    await tester.tap(find.text('Chez Awa : Ramadan'));
    await tester.pumpAndSettle();

    expect(find.text('Voir le restaurant'), findsOneWidget);
  });

  testWidgets('explains a table request the restaurant never answered', (tester) async {
    final repository = FakeNotificationsRepository()
      ..items = [
        buildNotification(id: 'a', type: NotificationType.bookingUnanswered, params: {'businessName': 'Chez Awa'}),
      ];
    await _pump(tester, repository);

    expect(find.text('Demande de table sans réponse'), findsOneWidget);
    expect(find.textContaining("Chez Awa n'a pas répondu à temps."), findsOneWidget);
  });

  testWidgets('tells the customer what the restaurant did with the order', (tester) async {
    final repository = FakeNotificationsRepository()
      ..items = [
        buildNotification(id: 'a'),
        buildNotification(
          id: 'b',
          type: NotificationType.orderRejected,
          params: {'orderReference': 'AMS-2', 'businessName': 'Chez Awa', 'reason': 'Plus de riz'},
        ),
        buildNotification(
          id: 'c',
          type: NotificationType.orderDelivered,
          params: {'orderReference': 'AMS-3', 'businessName': 'Chez Awa'},
        ),
      ];
    await _pump(tester, repository);

    expect(find.text('Commande acceptée'), findsOneWidget);
    expect(find.text('Chez Awa a accepté la commande AMS-1.'), findsOneWidget);
    expect(find.text('Commande refusée'), findsOneWidget);
    expect(find.text('Chez Awa : Plus de riz'), findsOneWidget);
    expect(find.text('La commande AMS-3 a été livrée. Bon appétit !'), findsOneWidget);
  });

  testWidgets('follows the delivery: rider assigned, order picked up, rider arrived', (tester) async {
    final repository = FakeNotificationsRepository()
      ..items = [
        buildNotification(id: 'a', type: NotificationType.riderAssigned, params: {'orderReference': 'AMS-7'}),
        buildNotification(id: 'b', type: NotificationType.orderPickedUp, params: {'orderReference': 'AMS-7'}),
        buildNotification(id: 'r', type: NotificationType.riderAtRestaurant, params: {'orderReference': 'AMS-7'}),
        buildNotification(id: 'c', type: NotificationType.riderArrived, params: {'orderReference': 'AMS-7'}),
      ];
    await _pump(tester, repository);

    expect(find.text('Un livreur a votre commande'), findsOneWidget);
    expect(find.text('Un livreur est en route pour récupérer la commande AMS-7.'), findsOneWidget);
    expect(find.text('Votre commande est en route'), findsOneWidget);
    expect(find.text('Votre livreur a récupéré la commande AMS-7.'), findsOneWidget);
    expect(find.text('Votre commande est arrivée'), findsOneWidget);
    expect(find.text('Donnez le code de livraison à votre livreur pour la commande AMS-7.'), findsOneWidget);
  });

  testWidgets('tells the customer a refund was sent, with the amount', (tester) async {
    final repository = FakeNotificationsRepository()
      ..items = [
        buildNotification(
          id: 'r',
          type: NotificationType.orderRefunded,
          params: {'orderId': 'o-1', 'amountMinorUnits': '6890', 'currency': 'XOF'},
        ),
      ];
    await _pump(tester, repository);

    expect(find.text('Remboursement envoyé'), findsOneWidget);
    expect(find.textContaining('6'), findsWidgets);
    expect(find.textContaining('vous ont été remboursés'), findsOneWidget);
  });

  testWidgets('tells the customer about invitations: unlocked, a friend joined, a reward earned', (tester) async {
    final repository = FakeNotificationsRepository()
      ..items = [
        buildNotification(id: 'u', type: NotificationType.referralUnlocked),
        buildNotification(id: 'j', type: NotificationType.referralJoined),
        buildNotification(id: 'r', type: NotificationType.referralRewarded, params: {'couponCode': 'RFAB12CD34'}),
      ];
    await _pump(tester, repository);

    expect(find.text('Invitez vos amis'), findsOneWidget);
    expect(find.text('Un ami vous a rejoint'), findsOneWidget);
    expect(find.text('Réduction gagnée'), findsOneWidget);
    expect(find.textContaining('première commande est livrée'), findsOneWidget);
  });

  testWidgets('answers a booking with the time that was asked for', (tester) async {
    final repository = FakeNotificationsRepository()
      ..items = [
        buildNotification(
          type: NotificationType.bookingAccepted,
          params: {'businessName': 'Chez Awa', 'locationName': 'Hamdallaye', 'startsAt': '2026-10-20T18:30:00Z'},
        ),
      ];
    await _pump(tester, repository);

    expect(find.text('Table confirmée'), findsOneWidget);
    expect(find.textContaining('Chez Awa, '), findsOneWidget);
  });

  testWidgets('shows a notification of a type this version does not know without breaking', (tester) async {
    final repository = FakeNotificationsRepository()..items = [buildNotification(type: null, params: const {})];
    await _pump(tester, repository);

    expect(find.text('Notification'), findsOneWidget);
  });

  testWidgets('opening the screen marks everything as read', (tester) async {
    final repository = FakeNotificationsRepository();
    await _pump(tester, repository);

    expect(repository.markAllReadCalls, 1);
  });

  testWidgets('tapping a notification opens its details', (tester) async {
    final repository = FakeNotificationsRepository()
      ..items = [
        buildNotification(
          type: NotificationType.orderRejected,
          params: {'orderReference': 'AMS-2', 'businessName': 'Chez Awa', 'reason': 'Plus de riz'},
        ),
      ];
    await _pump(tester, repository);

    await tester.tap(find.text('Commande refusée'));
    await tester.pumpAndSettle();

    expect(find.text('Détail'), findsOneWidget);
    expect(find.text('AMS-2'), findsOneWidget);
    expect(find.text('Plus de riz'), findsOneWidget);
    expect(find.text('Voir la commande'), findsNothing);
  });

  testWidgets('the details lead to the order when it is known', (tester) async {
    final repository = FakeNotificationsRepository()
      ..items = [
        buildNotification(type: NotificationType.orderPickedUp, params: {'orderReference': 'AMS-7', 'orderId': 'o-7'}),
      ];
    await _pump(tester, repository);

    await tester.tap(find.text('Votre commande est en route'));
    await tester.pumpAndSettle();

    expect(find.text('Voir la commande'), findsOneWidget);
  });

  testWidgets('clears everything only after the customer confirms', (tester) async {
    final repository = FakeNotificationsRepository();
    await _pump(tester, repository);

    await tester.tap(find.byTooltip('Tout effacer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(repository.clearCalls, 0);

    await tester.tap(find.byTooltip('Tout effacer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tout effacer'));
    await tester.pumpAndSettle();

    expect(repository.clearCalls, 1);
    expect(find.text('Aucune notification pour le moment'), findsOneWidget);
    expect(find.byTooltip('Tout effacer'), findsNothing);
  });

  testWidgets('keeps the list and says so when clearing fails', (tester) async {
    final repository = FakeNotificationsRepository()..clearError = const ApiException(kind: ApiErrorKind.network);
    await _pump(tester, repository);

    await tester.tap(find.byTooltip('Tout effacer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tout effacer'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    expect(find.text('Commande acceptée'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 1));
  });

  testWidgets('says so when there is nothing yet', (tester) async {
    final repository = FakeNotificationsRepository()..items = [];
    await _pump(tester, repository);

    expect(find.text('Aucune notification pour le moment'), findsOneWidget);
  });

  testWidgets('offers a retry when the list cannot be loaded', (tester) async {
    final repository = FakeNotificationsRepository()..error = const ApiException(kind: ApiErrorKind.domainRuleViolated);
    await _pump(tester, repository);

    expect(find.byType(ErrorRetryView), findsOneWidget);
  });

  testWidgets('leaving before the notifications are marked as read does not fail', (tester) async {
    final repository = FakeNotificationsRepository()..markLatency = const Duration(milliseconds: 300);
    await _pump(tester, repository);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
  });

  testWidgets('being unable to mark the notifications as read does not fail the screen', (tester) async {
    final repository = FakeNotificationsRepository()..markError = const ApiException(kind: ApiErrorKind.network);
    await _pump(tester, repository);

    expect(tester.takeException(), isNull);
    expect(find.text('Commande acceptée'), findsOneWidget);
  });

  testWidgets('an unread notification is marked until it is opened', (tester) async {
    final repository = FakeNotificationsRepository()
      ..items = [buildNotification(id: 'a'), buildNotification(id: 'b', type: NotificationType.orderReady, read: true)];
    await _pump(tester, repository);
    expect(find.byKey(AmansiNoticeTile.unreadKey), findsOneWidget);

    await tester.tap(find.text('Commande acceptée'));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();

    expect(find.byKey(AmansiNoticeTile.unreadKey), findsNothing);
  });
}
