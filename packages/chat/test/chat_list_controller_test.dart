import 'package:amansi_chat/amansi_chat.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:amansi_chat/testing.dart';
import 'support/chat_harness.dart';

void main() {
  late ChatHarness harness;
  late ProviderContainer container;

  List<ChatConversation> current() => container.read(chatListProvider).requireValue;
  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

  Future<void> open(List<ChatConversation> conversations) async {
    harness.api.list = conversations;
    container.listen(chatListProvider, (_, _) {});
    await container.read(chatListProvider.future);
  }

  setUp(() {
    harness = ChatHarness();
    container = harness.container();
    addTearDown(container.dispose);
  });

  final support = chatConversation(id: 'support', isSupport: true);
  final restaurant = chatConversation(id: 'c-1', unread: 0);
  final rider = chatConversation(id: 'c-2', counterpartRole: ChatRole.rider, name: 'Moussa');

  test('loads the conversations as the server ordered them', () async {
    await open([support, restaurant]);

    expect(current().map((conversation) => conversation.id), ['support', 'c-1']);
  });

  test('a new message updates the preview, counts as unread and moves the chat up under support', () async {
    await open([support, restaurant, rider]);

    harness.socket.emit(
      ChatEvent(
        type: ChatEventType.message,
        conversationId: 'c-2',
        message: chatMessage(sequence: 4, body: 'On my way', conversationId: 'c-2', sender: ChatRole.rider),
      ),
    );
    await settle();

    expect(current().map((conversation) => conversation.id), ['support', 'c-2', 'c-1']);
    expect(current()[1].unreadCount, 1);
    expect(current()[1].lastMessage!.body, 'On my way');
  });

  test('my own message does not count as unread', () async {
    await open([support, restaurant]);

    harness.socket.emit(
      ChatEvent(type: ChatEventType.message, conversationId: 'c-1', message: chatMessage(sequence: 4, mine: true)),
    );
    await settle();

    expect(current()[1].unreadCount, 0);
  });

  test('a message of a chat the list does not know yet reloads the list', () async {
    await open([support]);
    harness.api.list = [support, restaurant];

    harness.socket.emit(
      ChatEvent(type: ChatEventType.message, conversationId: 'c-1', message: chatMessage(sequence: 1)),
    );
    await settle();

    expect(current().map((conversation) => conversation.id), ['support', 'c-1']);
  });

  test('reading a chat clears its unread counter', () async {
    await open([support, chatConversation(id: 'c-1', unread: 3)]);

    container.read(chatListProvider.notifier).markRead('c-1');

    expect(current()[1].unreadCount, 0);
  });

  test('an ended chat can no longer be written to', () async {
    await open([support, restaurant]);

    harness.socket.emit(const ChatEvent(type: ChatEventType.conversationEnded, conversationId: 'c-1'));
    await settle();

    expect(current()[1].ended, isTrue);
    expect(current()[1].canSend, isFalse);
    expect(current()[0].canSend, isTrue);
  });

  test('shows when the other side is online', () async {
    await open([support, restaurant]);

    harness.socket.emit(
      const ChatEvent(type: ChatEventType.presence, conversationId: 'c-1', role: ChatRole.vendor, online: true),
    );
    await settle();

    expect(current()[1].counterpart.online, isTrue);
  });

  test('reloads when the connection comes back', () async {
    await open([support]);
    harness.api.list = [support, restaurant];

    harness.socket.setConnected(true);
    await settle();

    expect(current(), hasLength(2));
  });

  test('keeps showing the list when a refresh fails', () async {
    await open([support, restaurant]);
    harness.api.loadFailure = const ChatApiException(status: 0, message: 'network');

    await container.read(chatListProvider.notifier).refresh();

    expect(current(), hasLength(2));
  });

  test('keeps refreshing after the list was loaded again', () async {
    await open([support, restaurant]);
    container.invalidate(chatListProvider);
    await container.read(chatListProvider.future);

    harness.api.list = [support, restaurant, rider];
    await container.read(chatListProvider.notifier).refresh();

    expect(current(), hasLength(3));
  });

  test('a chat read while the list is loading stays read', () async {
    await open([support, chatConversation(id: 'c-1', unread: 2)]);

    final refreshing = container.read(chatListProvider.notifier).refresh();
    harness.api.list = [support, chatConversation(id: 'c-1', unread: 0)];
    container.read(chatListProvider.notifier).markRead('c-1');
    await refreshing;

    expect(current().last.unreadCount, 0);
  });
}
