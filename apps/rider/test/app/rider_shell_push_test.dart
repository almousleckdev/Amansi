import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_chat/testing.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/app/rider_shell.dart';
import 'package:rider_app/app/rider_tab.dart';
import 'package:rider_app/app/rider_tab_provider.dart';
import 'package:rider_app/core/push/push_preference.dart';
import 'package:rider_app/core/session/session_controller.dart';
import 'package:rider_app/features/dispatch/data/offer_dto.dart';
import 'package:rider_app/features/dispatch/presentation/providers/dispatch_actions.dart';
import 'package:rider_app/features/notifications/presentation/screens/notifications_screen.dart';

import '../support/dispatch_json.dart';
import '../support/rider_test_app.dart';

void main() {
  late RiderTestApp app;

  setUp(() => app = RiderTestApp());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> openShell(WidgetTester tester, {Map<String, Object> preferences = const {}}) async {
    await app.pump(tester, const RiderShell(), preferences: preferences);
    await settle(tester);
  }

  testWidgets('registers the phone for pushes, in the language of the app, once the rider is in', (tester) async {
    await openShell(tester);

    expect(app.pushApi.calls, ['register:token-1:ANDROID:fr']);
  });

  testWidgets('does not register when the rider turned push off in the settings', (tester) async {
    await openShell(tester, preferences: {'amansi.driver.push.enabled': false});

    expect(app.pushApi.calls, isEmpty);
  });

  testWidgets('turning push off in the settings removes this phone from the pushes', (tester) async {
    await openShell(tester);
    expect(app.pushApi.calls, ['register:token-1:ANDROID:fr']);

    final container = ProviderScope.containerOf(tester.element(find.byType(RiderShell)));
    await container.read(pushPreferenceProvider.notifier).setEnabled(false);
    await settle(tester);

    expect(app.pushApi.calls.last, 'unregister');
  });

  testWidgets('does not register when the rider refuses notifications', (tester) async {
    app.pushGateway.permission = false;

    await openShell(tester);

    expect(app.pushApi.calls, isEmpty);
  });

  testWidgets('a push that arrives while the app is open refreshes the unread count', (tester) async {
    await openShell(tester);
    final before = app.notifications.calls.where((call) => call == 'unreadCount').length;

    app.pushGateway.arrivalController.add(const PushTap(type: 'DELIVERY_CANCELLED'));
    await settle(tester);

    expect(app.notifications.calls.where((call) => call == 'unreadCount').length, greaterThan(before));
  });

  testWidgets('a push that arrives while the app is open is shown as a system alert', (tester) async {
    await openShell(tester);

    app.pushGateway.arrivalController.add(
      const PushTap(type: 'EARNING_ADDED', title: 'Gain ajouté', body: 'Un gain a été ajouté.'),
    );
    await settle(tester);

    expect(app.alerts.shown.single.title, 'Gain ajouté');
  });

  testWidgets('the ringing stops when the offer is gone', (tester) async {
    app.repository.offer = OfferDto.fromJson(offerJson());
    await openShell(tester);
    expect(app.alerts.stops, 0);

    app.repository.offer = null;
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);

    expect(app.alerts.stops, 1);
  });

  testWidgets('a rider who misses an offer is told so once', (tester) async {
    app.repository.offer = OfferDto.fromJson(offerJson());
    await openShell(tester);

    app.repository.offer = null;
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    expect(find.text('Oups ! Vous avez manqué une commande.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.text('Oups ! Vous avez manqué une commande.'), findsNothing);
  });

  testWidgets('a rider who was in another app is told about the missed offer when coming back', (tester) async {
    app.repository.offer = OfferDto.fromJson(offerJson());
    await openShell(tester);
    for (final state in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    app.repository.offer = null;
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    expect(find.text('Oups ! Vous avez manqué une commande.'), findsNothing);

    for (final state in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await settle(tester);
    expect(find.text('Oups ! Vous avez manqué une commande.'), findsOneWidget);
  });

  testWidgets('a rider who declined an offer did not miss it', (tester) async {
    app.repository.offer = OfferDto.fromJson(offerJson());
    await openShell(tester);

    final container = ProviderScope.containerOf(tester.element(find.byType(RiderShell)));
    await container.read(dispatchActionsProvider).declineOffer('offer-1');
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);

    expect(find.text('Oups ! Vous avez manqué une commande.'), findsNothing);
  });

  testWidgets('tapping an alert the app showed is handled like a tapped push', (tester) async {
    await openShell(tester);
    final container = ProviderScope.containerOf(tester.element(find.byType(RiderShell)));
    container.read(riderTabProvider.notifier).state = RiderTab.earnings;
    await settle(tester);

    app.alerts.tapController.add(const PushTap(type: 'NEW_DELIVERY_OFFER'));
    await settle(tester);

    expect(container.read(riderTabProvider), RiderTab.home);
  });

  testWidgets('tapping an offer push brings the rider back to the home tab', (tester) async {
    await openShell(tester);
    final container = ProviderScope.containerOf(tester.element(find.byType(RiderShell)));
    container.read(riderTabProvider.notifier).state = RiderTab.earnings;
    await settle(tester);

    app.pushGateway.tapController.add(const PushTap(type: 'NEW_DELIVERY_OFFER', notificationId: 'n-1'));
    await settle(tester);

    expect(container.read(riderTabProvider), RiderTab.home);
    expect(app.notifications.calls, contains('markRead:n-1'));
  });

  testWidgets('tapping a push about a delivery Naddina assigned or unlocked brings the rider to the home tab', (
    tester,
  ) async {
    await openShell(tester);
    final container = ProviderScope.containerOf(tester.element(find.byType(RiderShell)));
    for (final type in ['DELIVERY_ASSIGNED_BY_ADMIN', 'DELIVERY_CODE_UNLOCKED', 'DRIVER_SET_OFFLINE']) {
      container.read(riderTabProvider.notifier).state = RiderTab.earnings;
      await settle(tester);

      app.pushGateway.tapController.add(PushTap(type: type));
      await settle(tester);

      expect(container.read(riderTabProvider), RiderTab.home);
    }
  });

  testWidgets('tapping a push about a new chat message opens that conversation', (tester) async {
    app.chatApi.detail = chatConversation(id: 'chat-1', name: 'Le Jardin');
    await openShell(tester);

    app.pushGateway.tapController.add(const PushTap(type: 'CHAT_MESSAGE', conversationId: 'chat-1'));
    await settle(tester);
    await settle(tester);

    expect(find.byType(ChatConversationScreen), findsOneWidget);
    expect(find.byType(NotificationsScreen), findsNothing);
  });

  testWidgets('tapping a missed call opens the conversation, to call back', (tester) async {
    app.chatApi.detail = chatConversation(id: 'chat-1', name: 'Le Jardin');
    await openShell(tester);

    app.pushGateway.tapController.add(const PushTap(type: 'MISSED_CALL', conversationId: 'chat-1'));
    await settle(tester);
    await settle(tester);

    expect(find.byType(ChatConversationScreen), findsOneWidget);
    expect(find.byType(NotificationsScreen), findsNothing);
  });

  testWidgets('the chat connection is open while the rider is in the app', (tester) async {
    await openShell(tester);

    expect(app.chatSocket.starts, 1);
  });

  testWidgets('tapping any other push opens the notifications', (tester) async {
    await openShell(tester);

    app.pushGateway.tapController.add(const PushTap(type: 'EARNING_ADDED', notificationId: 'n-1'));
    await settle(tester);
    await settle(tester);

    expect(find.byType(NotificationsScreen), findsOneWidget);
  });

  test('signing out tells the server to stop pushing to this phone and forgets the phone token', () async {
    final container = app.container();
    await container.read(sessionProvider.future);

    await container.read(sessionProvider.notifier).signOut();

    expect(app.pushApi.calls, ['unregister']);
    expect(app.pushGateway.deletedTokens, 1);
  });
}
