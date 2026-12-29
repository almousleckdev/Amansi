import 'package:amansi_calls/amansi_calls.dart';
import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_chat/testing.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/network/api_exception.dart';
import 'package:rider_app/core/platform/map_destination.dart';
import 'package:rider_app/features/dispatch/data/delivery_dto.dart';
import 'package:rider_app/features/dispatch/data/presence_dto.dart';
import 'package:rider_app/features/dispatch/presentation/screens/active_delivery_screen.dart';
import 'package:rider_app/features/dispatch/presentation/widgets/delivery_route_map.dart';
import 'package:rider_app/features/dispatch/presentation/widgets/navigation_party_card.dart';

import '../../../support/dispatch_json.dart';
import '../../../support/fake_driver_map.dart';
import '../../../support/rider_test_app.dart';
import '../../../support/test_formats.dart';

Finder _contact(String label) =>
    find.byWidgetPredicate((widget) => widget is AmansiCircleButton && widget.tooltip == label);

void main() {
  late RiderTestApp app;

  setUp(() {
    app = RiderTestApp();
    app.repository.delivery = DeliveryDto.fromJson(deliveryJson());
    app.repository.presenceState = PresenceDto.fromJson(presenceJson(availability: 'ON_DELIVERY'));
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> openScreen(WidgetTester tester, {RiderTestApp? using}) async {
    await (using ?? app).pump(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () =>
                  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ActiveDeliveryScreen())),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await settle(tester);
    await settle(tester);
  }

  void atStatus(String status) {
    app.repository.delivery = DeliveryDto.fromJson(deliveryJson(status: status));
  }

  Future<void> lockTheDelivery(WidgetTester tester) async {
    atStatus('ARRIVED_AT_CUSTOMER');
    await openScreen(tester);
    await tester.tap(find.text('Terminer la livraison'));
    await settle(tester);
    app.repository.failNextWith = const ApiException(kind: ApiErrorKind.conflict, code: 'DELIVERY_CODE_LOCKED');
    await tester.enterText(find.byType(EditableText), '0000');
    await tester.pump();
    await tester.tap(find.text('Confirmer'));
    await settle(tester);
  }

  testWidgets('shows the header, the stepper, the restaurant, the customer and the instructions', (tester) async {
    await openScreen(tester);

    expect(find.text('Livraison en cours'), findsOneWidget);
    expect(find.text('#AMS-4587ABCD'), findsOneWidget);
    expect(find.text('En cours'), findsOneWidget);
    for (final step in ['En route', 'Ramassage', 'En livraison', 'Terminé']) {
      expect(find.text(step), findsOneWidget);
    }
    expect(find.text('Restaurant'), findsOneWidget);
    expect(find.text('Le Jardin – Restaurant'), findsOneWidget);
    expect(find.text('2,4 km • 10 min'), findsOneWidget);
    expect(find.text('Client'), findsOneWidget);
    expect(find.text('M. Diallo'), findsOneWidget);
    expect(find.text('4,8 km • 18 min'), findsOneWidget);
    expect(find.text('Instructions de livraison'), findsOneWidget);
    expect(find.text('Appeler avant d\'arriver.'), findsOneWidget);
    expect(_contact('Appeler'), findsOneWidget);
  });

  testWidgets('contacts are small icons without text', (tester) async {
    atStatus('EN_ROUTE_TO_CUSTOMER');
    await openScreen(tester);

    expect(find.text('Appeler'), findsNothing);
    expect(find.text('Message'), findsNothing);
    expect(tester.getSize(_contact('Appeler').first).width, 40);
    expect(find.bySemanticsLabel('Message'), findsNWidgets(2));
  });

  testWidgets('hides the instructions when the customer left none', (tester) async {
    app.repository.delivery = DeliveryDto.fromJson(deliveryJson(note: null));
    await openScreen(tester);

    expect(find.text('Instructions de livraison'), findsNothing);
  });

  testWidgets('the main button follows the delivery step', (tester) async {
    final labels = {
      'ASSIGNED': 'Aller au restaurant',
      'EN_ROUTE_TO_VENDOR': 'Arrivé au restaurant',
      'ARRIVED_AT_VENDOR': 'Commande récupérée',
      'PICKED_UP': 'Partir chez le client',
      'EN_ROUTE_TO_CUSTOMER': 'Arrivé chez le client',
      'ARRIVED_AT_CUSTOMER': 'Terminer la livraison',
    };
    for (final entry in labels.entries) {
      atStatus(entry.key);
      await openScreen(tester);

      expect(find.text(entry.value), findsOneWidget, reason: entry.key);

      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('tapping the main button advances the delivery step by step', (tester) async {
    await openScreen(tester);

    await tester.tap(find.text('Aller au restaurant'));
    await settle(tester);
    expect(find.text('Arrivé au restaurant'), findsOneWidget);

    await tester.tap(find.text('Arrivé au restaurant'));
    await settle(tester);
    expect(find.text('Commande récupérée'), findsOneWidget);

    expect(app.repository.calls, contains('advance:delivery-1:ASSIGNED'));
    expect(app.repository.calls, contains('advance:delivery-1:EN_ROUTE_TO_VENDOR'));
  });

  testWidgets('a stale step is refreshed and explained', (tester) async {
    await openScreen(tester);
    app.repository.failNextWith = const ApiException(kind: ApiErrorKind.conflict, code: 'DELIVERY_STATE_CONFLICT');
    atStatus('ARRIVED_AT_VENDOR');

    await tester.tap(find.text('Aller au restaurant'));
    await settle(tester);

    expect(find.text('Cette livraison a changé. Elle a été actualisée.'), findsOneWidget);
    expect(find.text('Commande récupérée'), findsOneWidget);
  });

  testWidgets('only the restaurant can be reached before the order is picked up', (tester) async {
    for (final status in ['ASSIGNED', 'EN_ROUTE_TO_VENDOR', 'ARRIVED_AT_VENDOR']) {
      atStatus(status);
      await openScreen(tester);

      expect(_contact('Appeler'), findsOneWidget, reason: status);
      expect(_contact('Message'), findsOneWidget, reason: status);

      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('the customer can be called and messaged once the order is picked up', (tester) async {
    for (final status in ['PICKED_UP', 'EN_ROUTE_TO_CUSTOMER', 'ARRIVED_AT_CUSTOMER']) {
      atStatus(status);
      await openScreen(tester);

      expect(_contact('Appeler'), findsNWidgets(2), reason: status);
      expect(_contact('Message'), findsNWidgets(2), reason: status);

      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('without calls in the app, the customer is called by phone only once confirmed', (tester) async {
    atStatus('PICKED_UP');
    app.callApi.available = false;
    await openScreen(tester);

    await tester.tap(_contact('Appeler').last);
    await settle(tester);
    await tester.tap(_contact('Appeler').first);
    await settle(tester);
    expect(app.external.calls, ['+22370000001']);

    await tester.tap(find.text('Appeler').last);
    await settle(tester);

    expect(app.external.calls, ['+22370000001', '+22370000002']);
  });

  testWidgets('the customer is called inside the app, the restaurant by phone', (tester) async {
    atStatus('PICKED_UP');
    app.chatApi.detail = chatConversation(id: 'customer-chat', name: 'Awa');
    await openScreen(tester);
    final container = ProviderScope.containerOf(tester.element(find.byType(ActiveDeliveryScreen)));
    await container.read(callAvailabilityProvider.notifier).refresh();

    await tester.tap(_contact('Appeler').last);
    await settle(tester);
    await tester.tap(_contact('Appeler').first);
    await settle(tester);
    await settle(tester);

    expect(app.external.calls, ['+22370000001']);
    expect(app.chatApi.calls, contains('open:order-1:CUSTOMER'));
    expect(app.callApi.requests, contains('start:customer-chat'));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('opens the chat with the restaurant, and after pickup with the customer', (tester) async {
    atStatus('PICKED_UP');
    app.chatApi.detail = chatConversation(id: 'chat-1', name: 'Le Jardin');
    await openScreen(tester);

    await tester.tap(_contact('Message').last);
    await settle(tester);
    await settle(tester);

    expect(app.chatApi.calls, contains('open:order-1:VENDOR'));
    expect(find.byType(ChatConversationScreen), findsOneWidget);

    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await settle(tester);
    await tester.tap(_contact('Message').first);
    await settle(tester);
    await settle(tester);

    expect(app.chatApi.calls, contains('open:order-1:CUSTOMER'));
  });

  testWidgets('a problem can be reported from the delivery itself', (tester) async {
    atStatus('PICKED_UP');
    await openScreen(tester);

    await tester.ensureVisible(find.text('Signaler un problème'));
    await tester.tap(find.text('Signaler un problème'));
    await settle(tester);

    expect(find.text('Un problème ?'), findsOneWidget);
    expect(find.text('Client injoignable'), findsOneWidget);
  });

  testWidgets('the person the rider heads to comes first', (tester) async {
    atStatus('PICKED_UP');
    await openScreen(tester);

    final customer = tester.getTopLeft(find.text('Client')).dy;
    final restaurant = tester.getTopLeft(find.text('Restaurant')).dy;
    expect(customer, lessThan(restaurant));
  });

  testWidgets('the chat button shows how many messages the customer sent', (tester) async {
    atStatus('PICKED_UP');
    app.chatApi.list = [
      const ChatConversation(
        id: 'customer-chat',
        isSupport: false,
        ended: false,
        canSend: true,
        orderId: 'order-1',
        counterpart: ChatCounterpart(role: ChatRole.customer, displayName: 'Awa', online: true),
        unreadCount: 3,
        lastSequence: 3,
      ),
    ];
    await openScreen(tester);
    await settle(tester);

    expect(find.descendant(of: find.byType(AmansiCountBadge), matching: find.text('3')), findsOneWidget);
  });

  testWidgets('shows the restaurant logo and the customer photo', (tester) async {
    app.repository.delivery = DeliveryDto.fromJson(
      deliveryJson(restaurantLogoUrl: 'https://img.test/logo.png', customerPhotoUrl: 'https://img.test/awa.png'),
    );
    await openScreen(tester);

    final avatars = tester.widgetList<AmansiAvatar>(find.byType(AmansiAvatar)).map((avatar) => avatar.imageUrl);
    expect(avatars, ['https://img.test/logo.png', 'https://img.test/awa.png']);
  });

  testWidgets('falls back to an icon when there is no logo or photo', (tester) async {
    await openScreen(tester);

    final avatars = tester.widgetList<AmansiAvatar>(find.byType(AmansiAvatar)).map((avatar) => avatar.imageUrl);
    expect(avatars, [null, null]);
  });

  testWidgets('says so when the chat cannot be opened', (tester) async {
    app.chatApi.openFailure = const ChatApiException(status: 409, code: 'CHAT_ENDED', message: 'ended');
    await openScreen(tester);

    await tester.tap(_contact('Message').first);
    await settle(tester);

    expect(find.byType(ChatConversationScreen), findsNothing);
    expect(find.text("Cette conversation n'est pas disponible pour le moment."), findsOneWidget);
  });

  testWidgets('says so when the call cannot start', (tester) async {
    app.external.succeeds = false;
    await openScreen(tester);

    await tester.tap(_contact('Appeler').first);
    await settle(tester);

    expect(find.text('Impossible de lancer l\'appel.'), findsOneWidget);
  });

  group('completing', () {
    setUp(() => atStatus('ARRIVED_AT_CUSTOMER'));

    testWidgets('asks for the four digit code and confirms only when it is complete', (tester) async {
      await openScreen(tester);

      await tester.tap(find.text('Terminer la livraison'));
      await settle(tester);
      expect(find.text('Code de livraison'), findsOneWidget);
      expect(find.text('Demandez le code à 4 chiffres au client.'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), '48');
      await tester.pump();
      await tester.tap(find.text('Confirmer'));
      await settle(tester);
      expect(app.repository.calls.where((call) => call.startsWith('complete')), isEmpty);

      await tester.enterText(find.byType(EditableText), '4821');
      await tester.pump();
      await tester.tap(find.text('Confirmer'));
      await settle(tester);
      await settle(tester);

      expect(app.repository.calls, contains('complete:delivery-1:4821'));
    });

    testWidgets('celebrates the earning and goes back when the code is right', (tester) async {
      await openScreen(tester);
      await tester.tap(find.text('Terminer la livraison'));
      await settle(tester);

      await tester.enterText(find.byType(EditableText), '4821');
      await tester.pump();
      await tester.tap(find.text('Confirmer'));
      await settle(tester);
      await settle(tester);

      expect(find.text('Livraison terminée'), findsOneWidget);
      expect(find.text('Vous avez gagné ${frenchAmount(1850)}.'), findsOneWidget);

      await tester.tap(find.text('OK'));
      await settle(tester);
      await settle(tester);
      expect(find.text('open'), findsOneWidget);
    });

    testWidgets('a wrong code is explained in the sheet and the driver can try again', (tester) async {
      await openScreen(tester);
      await tester.tap(find.text('Terminer la livraison'));
      await settle(tester);
      app.repository.failNextWith = const ApiException(kind: ApiErrorKind.conflict, code: 'WRONG_DELIVERY_CODE');

      await tester.enterText(find.byType(EditableText), '0000');
      await tester.pump();
      await tester.tap(find.text('Confirmer'));
      await settle(tester);

      expect(find.text('Le code est incorrect. Demandez-le de nouveau au client.'), findsOneWidget);
      expect(find.text('Code de livraison'), findsOneWidget);
    });

    testWidgets('a locked delivery tells the driver to contact support', (tester) async {
      await openScreen(tester);
      await tester.tap(find.text('Terminer la livraison'));
      await settle(tester);
      app.repository.failNextWith = const ApiException(kind: ApiErrorKind.conflict, code: 'DELIVERY_CODE_LOCKED');

      await tester.enterText(find.byType(EditableText), '0000');
      await tester.pump();
      await tester.tap(find.text('Confirmer'));
      await settle(tester);

      expect(find.text('Code de livraison verrouillé'), findsOneWidget);
      expect(
        find.text('Trop de codes incorrects. Contactez le support pour terminer cette livraison.'),
        findsOneWidget,
      );
      expect(find.byType(EditableText), findsNothing);
      expect(find.text('Confirmer'), findsNothing);
    });

    testWidgets('a locked delivery lets the driver call support', (tester) async {
      await lockTheDelivery(tester);

      await tester.tap(find.text('Appeler le support'));
      await settle(tester);

      expect(app.external.calls, ['+22370000100']);
    });

    testWidgets('a locked delivery lets the driver chat with Naddina Support', (tester) async {
      app.chatApi.list = [chatConversation(id: 'support', isSupport: true)];
      app.chatApi.detail = chatConversation(id: 'support', isSupport: true);
      await lockTheDelivery(tester);

      await tester.tap(find.text('Discuter avec le support Naddina'));
      await settle(tester);
      await settle(tester);

      expect(find.byType(ChatConversationScreen), findsOneWidget);
    });
  });

  testWidgets('closes and says so when the customer cancels the order', (tester) async {
    await openScreen(tester);

    app.repository.delivery = null;
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);

    expect(find.text('Le client a annulé cette livraison.'), findsOneWidget);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('still closes when the customer cancels after a wrong code', (tester) async {
    atStatus('ARRIVED_AT_CUSTOMER');
    await openScreen(tester);
    await tester.tap(find.text('Terminer la livraison'));
    await settle(tester);
    app.repository.failNextWith = const ApiException(kind: ApiErrorKind.conflict, code: 'WRONG_DELIVERY_CODE');
    await tester.enterText(find.byType(EditableText), '0000');
    await tester.pump();
    await tester.tap(find.text('Confirmer'));
    await settle(tester);

    app.repository.delivery = null;
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    await settle(tester);

    expect(find.text('Le client a annulé cette livraison.'), findsOneWidget);
    expect(find.byType(ActiveDeliveryScreen), findsNothing);
    expect(find.text('Code de livraison'), findsNothing);
  });

  group('giving up', () {
    testWidgets('is offered before pickup and needs a reason', (tester) async {
      await openScreen(tester);

      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await settle(tester);
      await tester.tap(find.text('Abandonner la livraison'));
      await settle(tester);
      expect(find.text('Pourquoi abandonnez-vous ?'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), 'Crevaison');
      await tester.pump();
      await tester.tap(find.widgetWithText(AmansiButton, 'Abandonner la livraison'));
      await settle(tester);
      await settle(tester);

      expect(app.repository.calls, contains('release:delivery-1:Crevaison'));
      expect(find.text('open'), findsOneWidget);
    });

    testWidgets('is not offered after pickup', (tester) async {
      atStatus('PICKED_UP');
      await openScreen(tester);

      expect(find.text('Abandonner la livraison'), findsNothing);
    });

    testWidgets('a refusal from the server is shown in the sheet', (tester) async {
      await openScreen(tester);
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await settle(tester);
      await tester.tap(find.text('Abandonner la livraison'));
      await settle(tester);
      app.repository.failNextWith = const ApiException(kind: ApiErrorKind.conflict, code: 'DELIVERY_NOT_RELEASABLE');

      await tester.enterText(find.byType(EditableText), 'Crevaison');
      await tester.pump();
      await tester.tap(find.widgetWithText(AmansiButton, 'Abandonner la livraison'));
      await settle(tester);

      expect(find.text('Cette livraison ne peut plus être abandonnée.'), findsOneWidget);
    });
  });

  group('the map', () {
    testWidgets('heads to the restaurant before pickup', (tester) async {
      await openScreen(tester);

      final map = renderedMaps.last;
      expect(map.route.last.latitude, 12.6392);
      expect(map.pins.length, 2);
    });

    testWidgets('heads to the customer after pickup, starting from the driver', (tester) async {
      atStatus('PICKED_UP');
      await openScreen(tester);

      final map = renderedMaps.last;
      expect(map.route.first.latitude, 12.64);
      expect(map.route.last.latitude, 12.67);
    });

    testWidgets('opens the navigation screen with the next stop and the external directions', (tester) async {
      atStatus('PICKED_UP');
      await openScreen(tester);

      await tester.tap(find.descendant(of: find.byType(DeliveryRouteMap), matching: find.byType(AmansiCircleButton)));
      await settle(tester);
      await settle(tester);

      expect(find.text('En route vers le client'), findsOneWidget);
      expect(find.text('Détails de la commande'), findsOneWidget);
      expect(find.text('#AMS-4587ABCD'), findsWidgets);
      expect(find.text('3 articles · ${frenchAmount(1850)}'), findsOneWidget);

      await tester.tap(find.text('Navigation'));
      await settle(tester);

      final destination = app.external.directions.single;
      expect(destination.latitude, 12.67);
      expect(destination.longitude, -7.99);
      expect(MapDestination(latitude: 12.67, longitude: -7.99).coordinates, '12.67,-7.99');
    });

    testWidgets('the navigation screen heads to the restaurant before pickup and calls it', (tester) async {
      await openScreen(tester);

      await tester.tap(find.descendant(of: find.byType(DeliveryRouteMap), matching: find.byType(AmansiCircleButton)));
      await settle(tester);
      await settle(tester);
      expect(find.text('En route vers le restaurant'), findsOneWidget);

      await tester.tap(
        find.descendant(of: find.byType(NavigationPartyCard), matching: find.byType(AmansiCircleButton)),
      );
      await settle(tester);
      expect(app.external.calls, ['+22370000001']);
    });
  });

  testWidgets('on iOS the actions are Cupertino buttons', (tester) async {
    final ios = RiderTestApp(platform: TargetPlatform.iOS);
    ios.repository.delivery = app.repository.delivery;
    ios.repository.presenceState = app.repository.presenceState;
    await openScreen(tester, using: ios);

    expect(find.widgetWithText(CupertinoButton, 'Aller au restaurant'), findsOneWidget);
    expect(find.descendant(of: find.byType(ActiveDeliveryScreen), matching: find.byType(ElevatedButton)), findsNothing);
  });
}
