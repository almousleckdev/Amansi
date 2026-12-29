import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_chat/src/ui/chat_day_separator.dart';
import 'package:amansi_chat/src/ui/chat_order_separator.dart';
import 'package:amansi_chat/src/ui/chat_unread_mark.dart';
import 'package:amansi_chat/src/ui/chat_unread_separator.dart';
import 'package:amansi_chat/testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/chat_harness.dart';

void main() {
  late ChatHarness harness;

  setUp(() => harness = ChatHarness());

  Future<void> open(WidgetTester tester, {Locale locale = const Locale('en')}) async {
    tester.view.physicalSize = const Size(1170, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(harness.app(const ChatConversationScreen(conversationId: 'c-1'), locale: locale));
    await tester.pumpAndSettle();
  }

  group('inside a conversation', () {
    testWidgets('the messages that were unread are counted and marked', (tester) async {
      harness.api.detail = chatConversation(unread: 2);
      harness.api.history = [
        chatMessage(sequence: 1, body: 'old'),
        chatMessage(sequence: 2, body: 'first new'),
        chatMessage(sequence: 3, body: 'second new'),
      ];
      await open(tester);

      expect(find.text('2 unread messages'), findsOneWidget);
      expect(find.byType(ChatUnreadMark), findsNWidgets(2));
      final separator = tester.getCenter(find.byType(ChatUnreadSeparator)).dy;
      expect(separator, greaterThan(tester.getCenter(find.text('old')).dy));
      expect(separator, lessThan(tester.getCenter(find.text('first new')).dy));
    });

    testWidgets('the day and the order are announced above their first message', (tester) async {
      harness.api.history = [chatMessage(sequence: 1, body: 'first', orderReference: 'AMS-7')];
      await open(tester);

      final message = tester.getCenter(find.text('first')).dy;
      expect(tester.getCenter(find.byType(ChatDaySeparator)).dy, lessThan(message));
      expect(tester.getCenter(find.byType(ChatOrderSeparator)).dy, lessThan(message));
    });

    testWidgets('a single unread message reads naturally in French', (tester) async {
      harness.api.detail = chatConversation(unread: 1);
      harness.api.history = [chatMessage(sequence: 1)];
      await open(tester, locale: const Locale('fr'));

      expect(find.text('1 message non lu'), findsOneWidget);
    });

    testWidgets('nothing is marked when everything was read', (tester) async {
      harness.api.history = [chatMessage(sequence: 1)];
      await open(tester);

      expect(find.byType(ChatUnreadSeparator), findsNothing);
      expect(find.byType(ChatUnreadMark), findsNothing);
    });

    testWidgets('answering clears the marks', (tester) async {
      harness.api.detail = chatConversation(unread: 1);
      harness.api.history = [chatMessage(sequence: 1)];
      await open(tester);

      await tester.enterText(find.byType(TextField), 'thanks');
      await tester.pump();
      final container = ProviderScope.containerOf(tester.element(find.byType(ChatConversationScreen)));
      await container.read(conversationProvider('c-1').notifier).sendText('thanks');
      await tester.pumpAndSettle();

      expect(find.byType(ChatUnreadSeparator), findsNothing);
      expect(find.byType(ChatUnreadMark), findsNothing);
    });
  });

  group('where the unread messages start', () {
    late ProviderContainer container;
    final provider = conversationProvider('c-1');

    Future<ConversationState> load() {
      container = harness.container();
      addTearDown(container.dispose);
      container.listen(provider, (_, _) {});
      return container.read(provider.future);
    }

    test('my own messages and answered calls are not counted', () async {
      harness.api.detail = chatConversation(unread: 2);
      harness.api.history = [
        chatMessage(sequence: 1),
        chatMessage(sequence: 2),
        chatMessage(sequence: 3, mine: true),
        chatMessage(sequence: 4),
      ];

      expect((await load()).firstUnreadSequence, 2);
    });

    test('a message that arrives while the chat is open is not marked', () async {
      harness.api.detail = chatConversation(unread: 1);
      harness.api.history = [chatMessage(sequence: 1), chatMessage(sequence: 2)];
      await load();

      harness.socket.emit(
        ChatEvent(type: ChatEventType.message, conversationId: 'c-1', message: chatMessage(sequence: 3)),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      final state = container.read(provider).requireValue;
      expect(state.firstUnreadSequence, 2);
      expect(state.isUnread(state.messages.last), isFalse);
    });

    test('when older unread messages are not loaded yet, the start appears once they are', () async {
      harness.api.detail = chatConversation(unread: 35);
      harness.api.history = [for (var i = 1; i <= 40; i++) chatMessage(sequence: i)];
      expect((await load()).firstUnreadSequence, isNull);

      await container.read(provider.notifier).loadOlder();

      expect(container.read(provider).requireValue.firstUnreadSequence, 6);
    });

    test('messages missed while the connection was down are marked', () async {
      harness.api.history = [chatMessage(sequence: 1)];
      await load();
      harness.api.history = [chatMessage(sequence: 1), chatMessage(sequence: 2), chatMessage(sequence: 3)];

      harness.socket.setConnected(true);
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(container.read(provider).requireValue.firstUnreadSequence, 2);
    });
  });

  group('unread messages of one order', () {
    test('counts only the chat with that person about that order', () async {
      harness.api.list = [
        chatConversation(id: 'a', counterpartRole: ChatRole.rider, unread: 4),
        chatConversation(id: 'b', unread: 9),
      ];
      final container = harness.container();
      addTearDown(container.dispose);
      const rider = (orderId: 'o-1', counterpart: ChatRole.rider);
      const other = (orderId: 'o-2', counterpart: ChatRole.rider);
      container
        ..listen(orderChatUnreadProvider(rider), (_, _) {})
        ..listen(orderChatUnreadProvider(other), (_, _) {});
      await container.read(chatListProvider.future);

      expect(container.read(orderChatUnreadProvider(rider)), 4);
      expect(container.read(orderChatUnreadProvider(other)), 0);
    });
  });
}
