import 'package:user_app/core/network/api_error_kind.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/core/widgets/error_retry_view.dart';
import 'package:user_app/features/orders/presentation/widgets/order_tracking_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/orders/data/arrival_window_dto.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:user_app/features/orders/data/delivery_status.dart';
import 'package:user_app/features/orders/data/geo_position_dto.dart';
import 'package:user_app/features/orders/data/order_status.dart';
import 'package:user_app/features/orders/presentation/providers/order_tracking_provider.dart';
import 'package:user_app/features/orders/presentation/screens/order_tracking_screen.dart';
import 'package:user_app/features/orders/presentation/widgets/tracking_top_bar.dart';

import '../../../core/platform/support/fake_external_actions.dart';
import '../support/arrival_clock.dart';
import '../support/order_fixtures.dart';
import '../support/orders_harness.dart';
import 'package:amansi_calls/amansi_calls.dart';
import 'package:amansi_calls/testing.dart';
import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_chat/testing.dart';
import '../../../support/chat_test_overrides.dart';

void main() {
  setUp(() => TestWidgetsFlutterBinding.ensureInitialized());

  Future<OrdersHarness> open(
    WidgetTester tester, {
    OrderStatus status = OrderStatus.preparing,
    DeliveryStatus? delivery,
    FakeExternalActions? actions,
    TargetPlatform? platform,
    ArrivalWindowDto? estimatedArrival,
    DateTime? expediteRequestedAt,
    FakeChatApi? chat,
    FakeCallApi? calls,
  }) async {
    tester.view.physicalSize = const Size(1170, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final harness = OrdersHarness(actions: actions);
    harness.orders.orders = [
      buildTrackedOrder(status: status, estimatedArrival: estimatedArrival, expediteRequestedAt: expediteRequestedAt),
    ];
    if (delivery != null) harness.tracking.trackings['order-1'] = buildTracking(status: delivery);
    await tester.pumpWidget(
      harness.app(
        const OrderTrackingScreen(orderId: 'order-1'),
        platform: platform,
        overrides: [
          ...chatTestOverrides(api: chat),
          ...callTestOverrides(api: calls),
        ],
      ),
    );
    await tester.pumpAndSettle();
    return harness;
  }

  Future<void> expandSheet(WidgetTester tester) async {
    await tester.drag(find.byType(ListView).first, const Offset(0, -1200));
    await tester.pumpAndSettle();
  }

  testWidgets('shows that the restaurant is preparing the order and that no estimate exists yet', (tester) async {
    await open(tester);

    expect(find.text('Le restaurant prépare votre commande'), findsWidgets);
    expect(find.text("L'estimation s'affichera dès que le restaurant aura accepté votre commande"), findsOneWidget);
    expect(find.text('Code de livraison'), findsNothing);
  });

  testWidgets('shows the estimate from the restaurant preparation time before any rider is assigned', (tester) async {
    await open(
      tester,
      estimatedArrival: ArrivalWindowDto(
        earliest: DateTime.utc(2026, 10, 5, 12, 40),
        latest: DateTime.utc(2026, 10, 5, 12, 55),
      ),
    );

    expect(find.text('${arrivalClock(12, 40)}–${arrivalClock(12, 55)}'), findsWidgets);
    expect(find.text("L'estimation s'affichera dès que le restaurant aura accepté votre commande"), findsNothing);
  });

  testWidgets('prefers the rider based estimate once a rider is assigned', (tester) async {
    await open(
      tester,
      status: OrderStatus.readyForPickup,
      delivery: DeliveryStatus.enRouteToVendor,
      estimatedArrival: ArrivalWindowDto(
        earliest: DateTime.utc(2026, 10, 5, 12, 40),
        latest: DateTime.utc(2026, 10, 5, 12, 55),
      ),
    );

    expect(find.text('${arrivalClock(12, 29)}–${arrivalClock(12, 44)}'), findsWidgets);
    expect(find.text('${arrivalClock(12, 40)}–${arrivalClock(12, 55)}'), findsNothing);
  });

  testWidgets('keeps the map on screen and moves the rider each time the tracking refreshes', (tester) async {
    final harness = await open(tester, status: OrderStatus.readyForPickup, delivery: DeliveryStatus.enRouteToVendor);
    expect(harness.map.last!.rider!.latitude, 12.66);

    harness.tracking.trackings['order-1'] = buildTracking(
      status: DeliveryStatus.enRouteToVendor,
      riderPosition: const GeoPositionDto(latitude: 12.655, longitude: -8.015),
    );
    await tester.pump(trackingFallbackRefreshInterval);

    expect(find.byType(ShimmerCard), findsNothing);
    expect(find.byKey(const Key('tracking_map')), findsOneWidget);
    await tester.pump();
    expect(harness.map.last!.rider!.latitude, 12.655);
  });

  testWidgets('a slow refresh keeps the same map on screen so the rider glides instead of the map reloading', (
    tester,
  ) async {
    final harness = await open(tester, status: OrderStatus.readyForPickup, delivery: DeliveryStatus.enRouteToVendor);
    final mapBefore = tester.element(find.byKey(const Key('tracking_map')));
    harness.tracking.latency = const Duration(milliseconds: 800);
    harness.tracking.trackings['order-1'] = buildTracking(
      status: DeliveryStatus.enRouteToVendor,
      riderPosition: const GeoPositionDto(latitude: 12.655, longitude: -8.015),
    );

    await tester.pump(trackingFallbackRefreshInterval);
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(ShimmerCard), findsNothing);
    expect(tester.element(find.byKey(const Key('tracking_map'))), same(mapBefore));
    await tester.pump(const Duration(seconds: 1));
    expect(harness.map.last!.rider!.latitude, 12.655);
  });

  testWidgets('shows the arrival window, the rider and the delivery code once a rider is assigned', (tester) async {
    await open(tester, status: OrderStatus.readyForPickup, delivery: DeliveryStatus.enRouteToVendor);

    expect(find.text('Le livreur se rend au restaurant'), findsWidgets);
    expect(find.text('${arrivalClock(12, 29)}–${arrivalClock(12, 44)}'), findsWidgets);
    expect(find.text('Code de livraison'), findsOneWidget);
    expect(find.text('4 8 2 1'), findsOneWidget);
    expect(find.text('Moussa Diarra'), findsOneWidget);
    expect(find.text('À 1,4 km du restaurant · 6 min'), findsOneWidget);
  });

  testWidgets('hides the code until a rider has taken the delivery', (tester) async {
    await open(tester, status: OrderStatus.readyForPickup);

    expect(find.text('Recherche d\'un livreur'), findsWidgets);
    expect(find.text('Code de livraison'), findsNothing);
  });

  testWidgets('the map shows the restaurant, the customer and the rider heading to the customer', (tester) async {
    final harness = await open(tester, status: OrderStatus.readyForPickup, delivery: DeliveryStatus.enRouteToCustomer);

    final data = harness.map.last!;
    expect(data.restaurant, isNotNull);
    expect(data.rider, isNotNull);
    expect(data.riderHeadsToCustomer, isTrue);
    expect(data.route.last.latitude, 12.64);
  });

  testWidgets('without calls in the app, the rider is called by phone only once confirmed', (tester) async {
    final actions = FakeExternalActions();
    await open(
      tester,
      status: OrderStatus.readyForPickup,
      delivery: DeliveryStatus.pickedUp,
      actions: actions,
      calls: FakeCallApi()..available = false,
    );

    await tester.tap(find.text('Appeler le restaurant'));
    await tester.pump();
    await tester.tap(find.text('Message livreur'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Appeler le livreur'));
    await tester.pumpAndSettle();
    expect(actions.calls, ['+22370000009']);
    await tester.tap(find.text('Appeler'));
    await tester.pumpAndSettle();

    expect(actions.calls, ['+22370000009', '+22370000042']);
  });

  testWidgets('the rider is called inside the app and never by SMS', (tester) async {
    final actions = FakeExternalActions();
    final calls = FakeCallApi();
    final chat = FakeChatApi()..detail = chatConversation(id: 'rider-chat', counterpartRole: ChatRole.rider);
    await open(
      tester,
      status: OrderStatus.readyForPickup,
      delivery: DeliveryStatus.pickedUp,
      actions: actions,
      chat: chat,
      calls: calls,
    );
    final container = ProviderScope.containerOf(tester.element(find.byType(OrderTrackingScreen)));
    await container.read(callAvailabilityProvider.notifier).refresh();

    await tester.tap(find.text('Message livreur'));
    await tester.pumpAndSettle();
    expect(find.text('Envoyer un SMS'), findsNothing);
    await tester.tap(find.text('Appeler le livreur'));
    await tester.pumpAndSettle();

    expect(calls.requests, contains('start:rider-chat'));
    expect(actions.calls, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the rider can be chatted with inside the app', (tester) async {
    final chat = FakeChatApi()
      ..detail = chatConversation(id: 'rider-chat', counterpartRole: ChatRole.rider, name: 'Moussa');
    await open(tester, status: OrderStatus.readyForPickup, delivery: DeliveryStatus.pickedUp, chat: chat);

    await tester.tap(find.text('Message livreur'));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Discuter dans l'application"));
    await tester.pumpAndSettle();

    expect(chat.calls, contains('open:order-1:RIDER'));
    expect(find.byType(ChatConversationScreen), findsOneWidget);
    expect(find.text('Moussa'), findsOneWidget);
  });

  testWidgets('shows how many messages the rider sent on the message button', (tester) async {
    final chat = FakeChatApi()
      ..list = [chatConversation(id: 'rider-chat', counterpartRole: ChatRole.rider, unread: 2, orderId: 'order-1')];
    await open(tester, status: OrderStatus.readyForPickup, delivery: DeliveryStatus.pickedUp, chat: chat);

    expect(find.descendant(of: find.byType(AmansiCountBadge), matching: find.text('2')), findsOneWidget);
  });

  testWidgets('says so when the chat with the rider is not available', (tester) async {
    final chat = FakeChatApi()
      ..openFailure = const ChatApiException(
        status: 409,
        code: 'CHAT_RIDER_NOT_ASSIGNED',
        message: 'A rider has not accepted this order yet.',
      );
    await open(tester, status: OrderStatus.readyForPickup, delivery: DeliveryStatus.pickedUp, chat: chat);

    await tester.tap(find.text('Message livreur'));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Discuter dans l'application"));
    await tester.pumpAndSettle();

    expect(find.byType(ChatConversationScreen), findsNothing);
    expect(find.text("Cette conversation n'est pas disponible pour le moment."), findsOneWidget);
  });

  testWidgets('the rider cannot be contacted until the order has been picked up', (tester) async {
    for (final status in [DeliveryStatus.assigned, DeliveryStatus.enRouteToVendor, DeliveryStatus.arrivedAtVendor]) {
      await open(tester, status: OrderStatus.readyForPickup, delivery: status);

      await tester.tap(find.text('Message livreur'));
      await tester.pumpAndSettle();

      expect(find.text('Appeler le livreur'), findsNothing, reason: status.name);
      expect(find.text("Discuter dans l'application"), findsNothing, reason: status.name);

      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('the rider can be contacted from pickup until the delivery', (tester) async {
    for (final status in [
      DeliveryStatus.pickedUp,
      DeliveryStatus.enRouteToCustomer,
      DeliveryStatus.arrivedAtCustomer,
    ]) {
      await open(tester, status: OrderStatus.readyForPickup, delivery: status);

      await tester.tap(find.text('Message livreur'));
      await tester.pumpAndSettle();

      expect(find.text('Appeler le livreur'), findsOneWidget, reason: status.name);
      expect(find.text("Discuter dans l'application"), findsOneWidget, reason: status.name);

      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('shows the four quick actions of the design', (tester) async {
    await open(tester);

    for (final label in ['Modifier l\'adresse', 'Accélérer', 'Appeler le restaurant', 'Message livreur']) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('speed up tells the restaurant while it prepares the order', (tester) async {
    final harness = await open(tester);

    await tester.tap(find.text('Accélérer'));
    await tester.pumpAndSettle();

    expect(harness.orders.expedited, ['order-1']);
    expect(find.text('Le restaurant sait que vous êtes pressé'), findsOneWidget);
  });

  testWidgets('speed up is unavailable once the order is out of the kitchen', (tester) async {
    final harness = await open(tester, status: OrderStatus.readyForPickup);

    await tester.tap(find.text('Accélérer'));
    await tester.pumpAndSettle();

    expect(harness.orders.expedited, isEmpty);
  });

  testWidgets('speed up is unavailable once it has been asked', (tester) async {
    final harness = await open(tester, expediteRequestedAt: DateTime.utc(2026, 10, 5, 12, 5));

    await tester.tap(find.text('Accélérer'));
    await tester.pumpAndSettle();

    expect(harness.orders.expedited, isEmpty);
  });

  testWidgets('the delivery details can be edited before pickup', (tester) async {
    final harness = await open(tester);

    await tester.tap(find.text('Modifier l\'adresse'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Point de repère'), 'portail rouge');
    await tester.pump();
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(harness.orders.detailChanges.single.landmark, 'portail rouge');
    expect(find.text('Détails de livraison mis à jour'), findsOneWidget);
  });

  testWidgets('the delivery details cannot be edited once the rider picked the order up', (tester) async {
    final harness = await open(tester, status: OrderStatus.readyForPickup, delivery: DeliveryStatus.pickedUp);

    await tester.tap(find.text('Modifier l\'adresse'));
    await tester.pumpAndSettle();

    expect(find.text('Enregistrer'), findsNothing);
    expect(harness.orders.detailChanges, isEmpty);
  });

  testWidgets('the order can be cancelled with a full refund before pickup', (tester) async {
    final harness = await open(tester, status: OrderStatus.readyForPickup, delivery: DeliveryStatus.assigned);

    await expandSheet(tester);
    await tester.scrollUntilVisible(find.text('Annuler la commande'), 300, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('Annuler la commande'));
    await tester.pumpAndSettle();
    expect(find.text('Annuler cette commande ?'), findsOneWidget);
    expect(find.widgetWithText(AmansiButton, 'Oui, annuler'), findsOneWidget);
    await tester.tap(find.text('Trop long'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Oui, annuler'));
    await tester.pumpAndSettle();

    expect(harness.orders.cancelled, ['order-1']);
    expect(harness.orders.cancelReasons, ['Trop long']);
    expect(find.text('Commande annulée. Votre remboursement est en cours.'), findsOneWidget);
  });

  testWidgets('keeping the order does not cancel it', (tester) async {
    final harness = await open(tester);

    await expandSheet(tester);
    await tester.scrollUntilVisible(find.text('Annuler la commande'), 300, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('Annuler la commande'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Garder ma commande'));
    await tester.pumpAndSettle();

    expect(harness.orders.cancelled, isEmpty);
    expect(harness.orders.cancelReasons, isEmpty);
  });

  Finder topBarButtons() => find.descendant(
    of: find.byType(TrackingTopBar),
    matching: find.byWidgetPredicate((widget) => widget is AmansiCircleButton || widget is AmansiBackButton),
  );

  testWidgets('a cancel button is always in view in the top bar while the restaurant prepares', (tester) async {
    final harness = await open(tester);

    expect(topBarButtons(), findsNWidgets(3));
    await tester.tap(topBarButtons().at(1));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Mon propre motif');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Oui, annuler'));
    await tester.pumpAndSettle();

    expect(harness.orders.cancelled, ['order-1']);
    expect(harness.orders.cancelReasons, ['Mon propre motif']);
  });

  testWidgets('the cancel button is in the top bar before the rider picks the order up', (tester) async {
    await open(tester, status: OrderStatus.readyForPickup, delivery: DeliveryStatus.enRouteToVendor);

    expect(topBarButtons(), findsNWidgets(3));
  });

  testWidgets('the cancel button disappears from the top bar once the rider picked the order up', (tester) async {
    await open(tester, status: OrderStatus.readyForPickup, delivery: DeliveryStatus.pickedUp);

    expect(topBarButtons(), findsNWidgets(2));
  });

  testWidgets('the order cannot be cancelled once the rider picked it up', (tester) async {
    await open(tester, status: OrderStatus.readyForPickup, delivery: DeliveryStatus.pickedUp);

    expect(find.text('Annuler la commande'), findsNothing);
  });

  testWidgets('a delivered order can be reviewed once', (tester) async {
    final harness = await open(tester, status: OrderStatus.delivered, delivery: null);

    await expandSheet(tester);
    await tester.scrollUntilVisible(find.text('Laisser un avis'), 300, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('Laisser un avis'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.star_border).first);
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Très bon');
    await tester.pump();
    await tester.tap(find.text('Envoyer mon avis'));
    await tester.pumpAndSettle();

    expect(harness.reviews.submitted.single.rating, 1);
    expect(harness.reviews.submitted.single.comment, 'Très bon');
    expect(find.text('Avis donné'), findsOneWidget);
    expect(find.text('Laisser un avis'), findsNothing);
  });

  testWidgets('an order that is not delivered offers no review', (tester) async {
    await open(tester);

    expect(find.text('Laisser un avis'), findsNothing);
  });

  testWidgets('a delivered order offers to order again and hides the rider call', (tester) async {
    await open(tester, status: OrderStatus.delivered);

    expect(find.text('Commande livrée'), findsWidgets);
    await tester.scrollUntilVisible(find.text('Commander à nouveau'), 300, scrollable: find.byType(Scrollable).last);
    expect(find.text('Commander à nouveau'), findsOneWidget);
  });

  testWidgets('renders on iOS too', (tester) async {
    await open(tester, platform: TargetPlatform.iOS);

    expect(find.byKey(const Key('tracking_map')), findsOneWidget);
  });

  testWidgets('a failed update keeps the tracking on screen and tries again', (tester) async {
    final harness = await open(tester);
    harness.orders.getError = const ApiException(kind: ApiErrorKind.network);

    await tester.pump(trackingFallbackRefreshInterval);
    await tester.pump();
    expect(find.byType(OrderTrackingBody), findsOneWidget);
    expect(find.byType(ErrorRetryView), findsNothing);

    harness.orders.getError = null;
    harness.orders.orders = [buildTrackedOrder(status: OrderStatus.delivered)];
    await tester.pump(trackingFallbackRefreshInterval);
    await tester.pumpAndSettle();
    expect(find.text('Commande livrée'), findsWidgets);
  });
}
