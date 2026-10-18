import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_chat/src/ui/chat_order_separator.dart';
import 'package:amansi_chat/src/ui/chat_past_orders_header.dart';
import 'package:amansi_chat/src/ui/chat_swipeable_tile.dart';
import 'package:amansi_chat/testing.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart' show CupertinoAlertDialog;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/chat_harness.dart';

void main() {
  late ChatHarness harness;

  final support = chatConversation(id: 'support', isSupport: true);
  final restaurant = chatConversation(id: 'c-1', name: 'Le Jardin', orderReference: null);
  final past = chatConversation(
    id: 'c-2',
    ended: true,
    canSend: false,
    name: 'Moussa',
    counterpartRole: ChatRole.rider,
    orderReference: 'AMS-9',
  );

  setUp(() {
    harness = ChatHarness();
    harness.api.list = [support, restaurant, past];
  });

  Future<void> pumpList(WidgetTester tester, {TargetPlatform platform = TargetPlatform.android}) async {
    await tester.pumpWidget(harness.app(const ChatListScreen(), platform: platform));
    await tester.pumpAndSettle();
  }

  Future<void> swipeLeft(WidgetTester tester, String name) async {
    await tester.drag(find.text(name), const Offset(-400, 0));
    await tester.pumpAndSettle();
  }

  group('controller', () {
    test('deleting removes the conversation at once and tells the server', () async {
      final container = harness.container();
      addTearDown(container.dispose);
      container.listen(chatListProvider, (_, _) {});
      await container.read(chatListProvider.future);

      await container.read(chatListProvider.notifier).delete('c-1');

      expect(container.read(chatListProvider).requireValue.map((c) => c.id), ['support', 'c-2']);
      expect(harness.api.deleted, ['c-1']);
    });

    test('a failed delete brings the conversation back and reports the failure', () async {
      final container = harness.container();
      addTearDown(container.dispose);
      container.listen(chatListProvider, (_, _) {});
      await container.read(chatListProvider.future);
      harness.api.deleteFailure = const ChatApiException(status: 500, message: 'down');

      await expectLater(container.read(chatListProvider.notifier).delete('c-1'), throwsA(isA<ChatApiException>()));

      expect(container.read(chatListProvider).requireValue.map((c) => c.id), ['support', 'c-1', 'c-2']);
    });
  });

  group('swipe to delete', () {
    testWidgets('swiping a conversation from right to left reveals a destructive Delete action', (tester) async {
      await pumpList(tester);

      await swipeLeft(tester, 'Le Jardin');

      expect(find.text('Delete'), findsOneWidget);
      final action = tester.widget<AmansiSwipeActionRow>(find.byKey(const ValueKey('swipe_c-1'))).actions.single;
      expect(action.color, AmansiColors.danger);
    });

    testWidgets('deleting asks for confirmation first and cancelling keeps the conversation', (tester) async {
      await pumpList(tester);
      await swipeLeft(tester, 'Le Jardin');

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Delete this conversation?'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.text('Le Jardin'), findsOneWidget);
      expect(harness.api.deleted, isEmpty);
    });

    testWidgets('confirming removes only that conversation', (tester) async {
      await pumpList(tester);
      await swipeLeft(tester, 'Le Jardin');

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Le Jardin'), findsNothing);
      expect(find.text('Naddina Support'), findsOneWidget);
      expect(harness.api.deleted, ['c-1']);
    });

    testWidgets('the confirmation uses the iOS style on iPhone', (tester) async {
      await pumpList(tester, platform: TargetPlatform.iOS);
      await swipeLeft(tester, 'Le Jardin');

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.byType(CupertinoAlertDialog), findsOneWidget);
    });

    testWidgets('says so when the conversation could not be deleted and keeps it', (tester) async {
      harness.api.deleteFailure = const ChatApiException(status: 500, message: 'down');
      await pumpList(tester);
      await swipeLeft(tester, 'Le Jardin');

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(find.text('The conversation could not be deleted. Try again.'), findsOneWidget);
      expect(find.text('Le Jardin'), findsOneWidget);
    });

    testWidgets('the Naddina Support chat cannot be swiped or deleted', (tester) async {
      await pumpList(tester);

      expect(find.byKey(const ValueKey('swipe_support')), findsNothing);
      expect(find.byType(ChatSwipeableTile), findsWidgets);
    });

    testWidgets('the delete action is in French too', (tester) async {
      await tester.pumpWidget(harness.app(const ChatListScreen(), locale: const Locale('fr')));
      await tester.pumpAndSettle();
      await swipeLeft(tester, 'Le Jardin');

      expect(find.text('Supprimer'), findsOneWidget);
    });
  });

  group('past orders', () {
    testWidgets('finished order chats are collapsed under a Past orders row', (tester) async {
      await pumpList(tester);

      expect(find.text('Past orders (1)'), findsOneWidget);
      expect(find.text('Moussa'), findsNothing);
      expect(find.text('Le Jardin'), findsOneWidget);
    });

    testWidgets('tapping the row shows and hides them', (tester) async {
      await pumpList(tester);

      await tester.tap(find.byKey(ChatPastOrdersHeader.headerKey));
      await tester.pumpAndSettle();
      expect(find.text('Moussa'), findsOneWidget);

      await tester.tap(find.byKey(ChatPastOrdersHeader.headerKey));
      await tester.pumpAndSettle();
      expect(find.text('Moussa'), findsNothing);
    });

    testWidgets('there is no Past orders row when nothing has finished', (tester) async {
      harness.api.list = [support, restaurant];
      await pumpList(tester);

      expect(find.byKey(ChatPastOrdersHeader.headerKey), findsNothing);
    });

    testWidgets('the restaurant thread stays in the main list even when its last order ended', (tester) async {
      harness.api.list = [
        support,
        chatConversation(id: 'c-1', name: 'Le Jardin', ended: true, canSend: false, orderReference: null),
      ];
      await pumpList(tester);

      expect(find.text('Le Jardin'), findsOneWidget);
      expect(find.byKey(ChatPastOrdersHeader.headerKey), findsNothing);
    });
  });

  group('order dividers in the restaurant thread', () {
    testWidgets('a divider names the order each group of messages is about', (tester) async {
      harness.api.detail = chatConversation(id: 'c-1', name: 'Le Jardin', orderReference: null);
      harness.api.history = [
        chatMessage(sequence: 1, orderReference: 'AMS-1'),
        chatMessage(sequence: 2, mine: true, orderReference: 'AMS-1'),
        chatMessage(sequence: 3, orderReference: 'AMS-2'),
      ];
      await tester.binding.setSurfaceSize(const Size(600, 1800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(harness.app(const ChatConversationScreen(conversationId: 'c-1')));
      await tester.pumpAndSettle();

      expect(find.byType(ChatOrderSeparator), findsNWidgets(2));
      expect(find.text('Order AMS-1'), findsOneWidget);
      expect(find.text('Order AMS-2'), findsOneWidget);
    });

    testWidgets('no divider appears for chats that are already about one order', (tester) async {
      harness.api.history = [chatMessage(sequence: 1), chatMessage(sequence: 2)];
      await tester.pumpWidget(harness.app(const ChatConversationScreen(conversationId: 'c-1')));
      await tester.pumpAndSettle();

      expect(find.byType(ChatOrderSeparator), findsNothing);
    });
  });

  testWidgets('opening the restaurant chat goes to the conversation and reports why it is not possible', (
    tester,
  ) async {
    harness.api.detail = chatConversation(id: 'c-1', name: 'Le Jardin', orderReference: null);
    ChatApiException? failure;
    await tester.pumpWidget(
      harness.app(
        Consumer(
          builder: (context, ref, _) => TextButton(
            onPressed: () async => failure = await ChatNavigation.openRestaurant(context, ref, businessId: 'b-1'),
            child: const Text('open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(harness.api.calls, contains('restaurant:b-1'));
    expect(find.byType(ChatConversationScreen), findsOneWidget);
    expect(failure, isNull);

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    harness.api.openFailure = const ChatApiException(
      status: 409,
      code: ChatApiException.noOrderCode,
      message: 'no order',
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(failure?.code, ChatApiException.noOrderCode);
  });
}
