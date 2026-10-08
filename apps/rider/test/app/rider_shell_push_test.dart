import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_chat/testing.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/app/rider_shell.dart';
import 'package:rider_app/app/rider_tab.dart';
import 'package:rider_app/app/rider_tab_provider.dart';
import 'package:rider_app/core/session/session_controller.dart';
import 'package:rider_app/features/notifications/presentation/screens/notifications_screen.dart';

import '../support/rider_test_app.dart';

void main() {
  late RiderTestApp app;

  setUp(() => app = RiderTestApp());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> openShell(WidgetTester tester) async {
    await app.pump(tester, const RiderShell());
    await settle(tester);
  }

  testWidgets('registers the phone for pushes, in the language of the app, once the rider is in', (tester) async {
    await openShell(tester);

    expect(app.pushApi.calls, ['register:token-1:ANDROID:fr']);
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

  testWidgets('tapping an offer push brings the rider back to the home tab', (tester) async {
    await openShell(tester);
    final container = ProviderScope.containerOf(tester.element(find.byType(RiderShell)));
    container.read(riderTabProvider.notifier).state = RiderTab.earnings;
    await settle(tester);

    app.pushGateway.tapController.add(const PushTap(type: 'NEW_DELIVERY_OFFER'));
    await settle(tester);

    expect(container.read(riderTabProvider), RiderTab.home);
  });

  testWidgets('tapping a push about a delivery Amansi assigned or unlocked brings the rider to the home tab', (
    tester,
  ) async {
    await openShell(tester);
    final container = ProviderScope.containerOf(tester.element(find.byType(RiderShell)));
    for (final type in ['DELIVERY_ASSIGNED_BY_ADMIN', 'DELIVERY_CODE_UNLOCKED']) {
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
