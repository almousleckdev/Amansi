import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_chat/testing.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_live_tracking/amansi_live_tracking.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/account/data/business_status.dart';
import 'package:vendor_app/features/account/data/vendor_account.dart';
import 'package:vendor_app/features/orders/data/order_status.dart';
import 'package:vendor_app/features/restaurant/presentation/screens/restaurant_page.dart';
import 'package:vendor_app/features/rider_tracking/data/order_rider.dart';

import '../../support/test_orders.dart';
import '../../support/vendor_test_app.dart';

void main() {
  const phones = TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android});
  const messageStays = Duration(seconds: 3);
  late VendorTestApp app;

  final awa = chatConversation(
    counterpartRole: ChatRole.customer,
    name: 'Awa',
    unread: 2,
    orderReference: null,
    last: chatMessage(sequence: 2, body: 'Sans piment svp', sender: ChatRole.customer),
  );
  final support = chatConversation(id: 'c-support', isSupport: true);

  ChatEvent messageFrom(String conversationId) => ChatEvent(
    type: ChatEventType.message,
    conversationId: conversationId,
    message: chatMessage(sequence: 3, sender: ChatRole.customer, conversationId: conversationId),
  );

  setUp(() {
    app = VendorTestApp(signedIn: true);
    app.chat
      ..list = [support, awa]
      ..detail = awa
      ..history = [chatMessage(sequence: 2, body: 'Sans piment svp', sender: ChatRole.customer)]
      ..unread = 2;
  });

  Future<void> openMessages(WidgetTester tester) async {
    await app.open(tester);
    await tester.tap(find.text('Messages'));
    await tester.pumpAndSettle();
  }

  AmansiNavBar navigation(WidgetTester tester) => tester.widget<AmansiNavBar>(find.byType(AmansiNavBar));

  Finder contact(String label) =>
      find.byWidgetPredicate((widget) => widget is AmansiContactButton && widget.label == label);

  testWidgets('the messages tab lists support and the customers, and counts what is unread', (tester) async {
    await openMessages(tester);

    expect(navigation(tester).items[2].badgeCount, 2);
    expect(find.text('Naddina Support'), findsOneWidget);
    expect(find.text('Awa'), findsOneWidget);
    expect(find.text('Sans piment svp'), findsOneWidget);
  }, variant: phones);

  testWidgets('a restaurant reads a customer and answers', (tester) async {
    await openMessages(tester);
    await tester.tap(find.text('Awa'));
    await tester.pumpAndSettle();
    expect(app.chat.markedReadUpTo, 2);

    await tester.enterText(find.byKey(const Key('chat_composer_input')), 'Bien noté');
    await tester.pump();
    await tester.tap(find.byKey(const Key('chat_composer_send')));
    await tester.pumpAndSettle();

    expect(find.text('Bien noté'), findsOneWidget);
    expect(app.chat.sentClientIds, hasLength(1));
  }, variant: phones);

  testWidgets('opening the tab asks for the list again, so a new rider chat appears', (tester) async {
    await app.open(tester);
    app.chat.list = [support, awa, chatConversation(id: 'c-rider', counterpartRole: ChatRole.rider, name: 'Moussa')];

    await tester.tap(find.text('Messages'));
    await tester.pumpAndSettle();

    expect(find.text('Moussa'), findsOneWidget);
  });

  testWidgets('a message that arrives while the app is open raises an alert, unless it is being read', (tester) async {
    await app.open(tester);

    app.chatSocket.emit(messageFrom('c-1'));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(app.alerts.shown.single.conversationId, 'c-1');
    expect(app.alerts.shown.single.title, 'Nouveau message');

    app.push.tapController.add(const PushTap(type: 'CHAT_MESSAGE', conversationId: 'c-1'));
    await tester.pumpAndSettle();
    app.chatSocket.emit(messageFrom('c-1'));
    app.push.arrivalController.add(const PushTap(type: 'CHAT_MESSAGE', conversationId: 'c-1', title: 'Message'));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(app.alerts.shown, hasLength(1));
  });

  testWidgets('a connected phone is alerted once, though the server also pushes', (tester) async {
    await app.open(tester);
    const push = PushTap(type: 'CHAT_MESSAGE', conversationId: 'c-1', title: 'Nouveau message');

    app.push.arrivalController.add(push);
    await tester.pumpAndSettle();
    expect(app.alerts.shown, hasLength(1));

    app.chatSocket.setConnected(true);
    app.chatSocket.emit(messageFrom('c-1'));
    app.push.arrivalController.add(push);
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(app.alerts.shown, hasLength(2));
  });

  testWidgets('touching a message alert opens that conversation above the messages', (tester) async {
    await app.open(tester);

    app.push.tapController.add(const PushTap(type: 'CHAT_MESSAGE', conversationId: 'c-1'));
    await tester.pumpAndSettle();
    expect(tester.widget<ChatConversationScreen>(find.byType(ChatConversationScreen)).conversationId, 'c-1');

    Navigator.of(tester.element(find.byType(ChatConversationScreen))).pop();
    await tester.pumpAndSettle();
    expect(navigation(tester).currentIndex, 2);
  });

  testWidgets('an open order leads to its customer', (tester) async {
    app.orders.orders = [testOrder('9XHB')];
    await app.open(tester);
    await tester.tap(find.text('9XHB'));
    await tester.pumpAndSettle();

    await tester.tap(contact('Écrire au client'));
    await tester.pumpAndSettle();

    expect(app.chat.calls, contains('open:id-9XHB:CUSTOMER'));
    expect(find.byType(ChatConversationScreen), findsOneWidget);
  }, variant: phones);

  testWidgets('a chat that cannot be opened is explained', (tester) async {
    app.orders.orders = [testOrder('9XHB')];
    app.chat.openFailure = const ChatApiException(status: 0, message: 'network');
    await app.open(tester);
    await tester.tap(find.text('9XHB'));
    await tester.pumpAndSettle();

    await tester.tap(contact('Écrire au client'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(ChatConversationScreen), findsNothing);
    expect(find.text("Cette conversation n'est pas disponible pour le moment."), findsOneWidget);
    await tester.pump(messageStays);
  });

  testWidgets('a rider on the way can be written to, with what they wrote counted', (tester) async {
    tester.view.physicalSize = const Size(1170, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    app.orders.orders = [testOrder('9XHB', status: OrderStatus.readyForPickup)];
    app.riders.rider = const OrderRider(
      deliveryId: 'd-1',
      status: DeliveryStatus.enRouteToVendor,
      restaurant: GeoPositionDto(latitude: 12.63, longitude: -8),
      firstName: 'Moussa',
    );
    app.chat.list = [
      support,
      chatConversation(id: 'c-rider', counterpartRole: ChatRole.rider, name: 'Moussa', orderId: 'id-9XHB', unread: 3),
    ];
    await app.open(tester);
    await tester.tap(find.text('Prêtes 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('9XHB'));
    await tester.pumpAndSettle();
    final button = contact('Écrire au livreur');
    expect(find.descendant(of: button, matching: find.text('3')), findsOneWidget);

    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(app.chat.calls, contains('open:id-9XHB:RIDER'));
  }, variant: phones);

  testWidgets('the restaurant tab leads to support', (tester) async {
    app.chat.detail = support;
    await app.open(tester);
    await tester.tap(find.text('Restaurant'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Support Naddina'),
      100,
      scrollable: find.descendant(of: find.byType(RestaurantPage), matching: find.byType(Scrollable)).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Support Naddina'));
    await tester.pumpAndSettle();

    expect(tester.widget<ChatConversationScreen>(find.byType(ChatConversationScreen)).conversationId, 'c-support');
  });

  testWidgets('a restaurant that waits for approval opens no chat connection', (tester) async {
    app.account.account = const VendorAccount(
      staffId: 'awa',
      businessName: 'Chez Awa',
      status: BusinessStatus.pendingReview,
    );
    await app.open(tester);

    expect(app.chatSocket.starts, 0);
    expect(app.chat.calls, isEmpty);
  });

  testWidgets('signing out closes the connection and forgets the unread messages', (tester) async {
    await app.open(tester);
    expect(app.chatSocket.starts, 1);

    app.expireSession(tester);
    await tester.pumpAndSettle();

    expect(app.chatSocket.stops, 1);
    expect(app.knowsUnreadMessages(tester), isFalse);
  });
}
