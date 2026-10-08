import 'dart:async';

import 'package:amansi_chat/amansi_chat.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:amansi_chat/testing.dart';
import 'support/chat_harness.dart';

void main() {
  late ChatHarness harness;
  late ProviderContainer container;
  final provider = conversationProvider('c-1');

  Future<ConversationState> open({List<ChatMessage>? history, ChatConversation? conversation}) async {
    harness.api.history = history ?? [chatMessage(sequence: 1), chatMessage(sequence: 2)];
    harness.api.detail = conversation ?? chatConversation();
    container.listen(provider, (_, _) {});
    return container.read(provider.future);
  }

  ConversationController controller() => container.read(provider.notifier);
  ConversationState current() => container.read(provider).requireValue;
  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

  setUp(() {
    harness = ChatHarness();
    container = harness.container();
    addTearDown(container.dispose);
  });

  test('loads the conversation with its newest messages in order', () async {
    final state = await open();

    expect(state.messages.map((message) => message.sequence), [1, 2]);
    expect(state.conversation.canSend, isTrue);
    expect(state.hasMoreOlder, isFalse);
  });

  test('tells the server what has been read once the chat is open', () async {
    await open();
    await settle();

    expect(harness.api.markedReadUpTo, 2);
  });

  test('does not repeat the read call when nothing new arrived', () async {
    await open();
    await settle();
    harness.api.calls.clear();

    await controller().markRead();

    expect(harness.api.calls.where((call) => call.startsWith('read')), isEmpty);
  });

  group('sending', () {
    test('shows the message at once as sending, then confirms it with the real sequence', () async {
      await open();
      harness.api.nextSequence = 3;
      final sending = controller().sendText('  Hello  ');

      expect(current().messages.last.body, 'Hello');
      expect(current().messages.last.sendState, ChatSendState.sending);
      expect(current().messages.last.sequence, isNull);

      await sending;
      final last = current().messages.last;
      expect(last.sendState, ChatSendState.sent);
      expect(last.sequence, 3);
      expect(last.clientMessageId, 'client-new-1');
      expect(current().messages, hasLength(3));
    });

    test('ignores an empty message', () async {
      await open();

      await controller().sendText('   ');

      expect(harness.api.sentClientIds, isEmpty);
    });

    test('the echo of my own message over the socket does not duplicate it', () async {
      await open();
      await controller().sendText('Hello');

      harness.socket.emit(
        ChatEvent(
          type: ChatEventType.message,
          conversationId: 'c-1',
          message: chatMessage(sequence: 100, mine: true, body: 'Hello', clientMessageId: 'client-new-1'),
        ),
      );
      await settle();

      expect(current().messages.where((message) => message.body == 'Hello'), hasLength(1));
    });

    test('a failed send is marked failed and can be retried with the same client id', () async {
      await open();
      harness.api.sendFailuresLeft = 1;

      await controller().sendText('Hello');
      expect(current().messages.last.sendState, ChatSendState.failed);

      await controller().retry('client-new-1');

      expect(current().messages.last.sendState, ChatSendState.sent);
      expect(harness.api.sentClientIds, ['client-new-1', 'client-new-1']);
      expect(current().messages.where((message) => message.body == 'Hello'), hasLength(1));
    });

    test('a message refused because the chat ended closes the box', () async {
      await open();
      harness.api.sendFailuresLeft = 1;
      harness.api.sendFailure = const ChatApiException(status: 409, code: 'CHAT_ENDED', message: 'ended');

      await controller().sendText('Too late');

      expect(current().conversation.canSend, isFalse);
      expect(current().conversation.ended, isTrue);
      expect(current().messages.last.sendState, ChatSendState.failed);
    });

    test('cannot send when the chat does not allow it', () async {
      await open(conversation: chatConversation(canSend: false, ended: true, blockedCode: 'CHAT_ENDED'));

      await controller().sendText('Hello');

      expect(harness.api.sentClientIds, isEmpty);
    });

    test('a photo is uploaded once even when sending it has to be retried', () async {
      await open();
      harness.api.sendFailuresLeft = 1;

      await controller().sendImage('/tmp/a.jpg');
      expect(current().messages.last.sendState, ChatSendState.failed);
      expect(current().messages.last.localImagePath, '/tmp/a.jpg');

      await controller().retry('client-new-1');

      expect(harness.api.uploads, 1);
      expect(current().messages.last.sendState, ChatSendState.sent);
      expect(current().messages.last.kind, ChatMessageKind.image);
      expect(current().messages.last.imageUrl, 'https://img.test/img-1.png');
    });
  });

  group('live events', () {
    test('a message from the other side is added in order and marked read', () async {
      await open();
      await settle();

      harness.socket.emit(
        ChatEvent(
          type: ChatEventType.message,
          conversationId: 'c-1',
          message: chatMessage(sequence: 3, body: 'Ready!'),
        ),
      );
      await settle();

      expect(current().messages.map((message) => message.sequence), [1, 2, 3]);
      expect(harness.api.markedReadUpTo, 3);
    });

    test('the same message arriving twice is shown once', () async {
      await open();
      final event = ChatEvent(type: ChatEventType.message, conversationId: 'c-1', message: chatMessage(sequence: 3));

      harness.socket.emit(event);
      harness.socket.emit(event);
      await settle();

      expect(current().messages, hasLength(3));
    });

    test('a message that arrives out of order lands in the right place', () async {
      await open(history: [chatMessage(sequence: 1)]);

      harness.socket.emit(
        ChatEvent(type: ChatEventType.message, conversationId: 'c-1', message: chatMessage(sequence: 4)),
      );
      harness.socket.emit(
        ChatEvent(type: ChatEventType.message, conversationId: 'c-1', message: chatMessage(sequence: 2)),
      );
      await settle();

      expect(current().messages.map((message) => message.sequence), [1, 2, 4]);
    });

    test('events of other conversations are ignored', () async {
      await open();

      harness.socket.emit(
        ChatEvent(
          type: ChatEventType.message,
          conversationId: 'other',
          message: chatMessage(sequence: 9, conversationId: 'other'),
        ),
      );
      await settle();

      expect(current().messages, hasLength(2));
    });

    test('delivered and read ticks only move forward and only on my messages', () async {
      await open(
        history: [chatMessage(sequence: 1, mine: true), chatMessage(sequence: 2, mine: true), chatMessage(sequence: 3)],
      );

      harness.socket.emit(
        const ChatEvent(type: ChatEventType.delivered, conversationId: 'c-1', role: ChatRole.vendor, sequence: 2),
      );
      await settle();
      expect(current().messages.map((message) => message.status), [
        ChatMessageStatus.delivered,
        ChatMessageStatus.delivered,
        ChatMessageStatus.sent,
      ]);

      harness.socket.emit(
        const ChatEvent(type: ChatEventType.read, conversationId: 'c-1', role: ChatRole.vendor, sequence: 1),
      );
      harness.socket.emit(
        const ChatEvent(type: ChatEventType.delivered, conversationId: 'c-1', role: ChatRole.vendor, sequence: 2),
      );
      await settle();

      expect(current().messages[0].status, ChatMessageStatus.read);
      expect(current().messages[1].status, ChatMessageStatus.delivered);
      expect(current().messages[2].status, ChatMessageStatus.sent);
    });

    test('shows the other side typing and hides it after a few seconds', () {
      fakeAsync((async) {
        unawaited(open());
        async.flushMicrotasks();

        harness.socket.emit(const ChatEvent(type: ChatEventType.typing, conversationId: 'c-1', role: ChatRole.vendor));
        async.flushMicrotasks();
        expect(current().counterpartTyping, isTrue);

        async.elapse(const Duration(seconds: 3));
        expect(current().counterpartTyping, isTrue);

        async.elapse(const Duration(seconds: 2));
        expect(current().counterpartTyping, isFalse);
      });
    });

    test('typing stops showing as soon as the message arrives', () async {
      await open();
      harness.socket.emit(const ChatEvent(type: ChatEventType.typing, conversationId: 'c-1', role: ChatRole.vendor));
      await settle();
      expect(current().counterpartTyping, isTrue);

      harness.socket.emit(
        ChatEvent(type: ChatEventType.message, conversationId: 'c-1', message: chatMessage(sequence: 3)),
      );
      await settle();

      expect(current().counterpartTyping, isFalse);
    });

    test('follows the other side going online and offline', () async {
      await open();

      harness.socket.emit(
        const ChatEvent(type: ChatEventType.presence, conversationId: 'c-1', role: ChatRole.vendor, online: true),
      );
      await settle();
      expect(current().conversation.counterpart.online, isTrue);

      harness.socket.emit(
        const ChatEvent(type: ChatEventType.presence, conversationId: 'c-1', role: ChatRole.vendor, online: false),
      );
      await settle();
      expect(current().conversation.counterpart.online, isFalse);
    });

    test('closes the box the moment the chat ends', () async {
      await open();

      harness.socket.emit(const ChatEvent(type: ChatEventType.conversationEnded, conversationId: 'c-1'));
      await settle();

      expect(current().conversation.canSend, isFalse);
      expect(current().conversation.ended, isTrue);
      expect(current().conversation.blockedCode, 'CHAT_ENDED');
    });
  });

  group('typing signal', () {
    test('is sent at most every two seconds', () {
      fakeAsync((async) {
        unawaited(open());
        async.flushMicrotasks();

        controller().typing();
        controller().typing();
        harness.now = harness.now.add(const Duration(seconds: 1));
        controller().typing();
        harness.now = harness.now.add(const Duration(seconds: 2));
        controller().typing();

        expect(harness.socket.typed, ['c-1', 'c-1']);
      });
    });

    test('is not sent in a chat that is closed', () async {
      await open(conversation: chatConversation(canSend: false, ended: true));

      controller().typing();

      expect(harness.socket.typed, isEmpty);
    });
  });

  group('history', () {
    test('older messages are loaded when asked and put before the others', () async {
      final all = [for (var sequence = 1; sequence <= 40; sequence++) chatMessage(sequence: sequence)];
      final state = await open(history: all);
      expect(state.messages.first.sequence, 11);
      expect(state.hasMoreOlder, isTrue);

      await controller().loadOlder();

      expect(current().messages.first.sequence, 1);
      expect(current().messages, hasLength(40));
      expect(current().hasMoreOlder, isFalse);
      expect(harness.api.pageRequests.last.before, 11);
    });

    test('does nothing when there is nothing older', () async {
      await open();
      harness.api.pageRequests.clear();

      await controller().loadOlder();

      expect(harness.api.pageRequests, isEmpty);
    });
  });

  group('after the connection comes back', () {
    test('asks only for what came after the last message seen, in order, without duplicates', () async {
      await open();
      harness.api.history = [
        ...harness.api.history,
        chatMessage(sequence: 3, body: 'missed one'),
        chatMessage(sequence: 4, body: 'missed two'),
      ];
      harness.api.pageRequests.clear();

      harness.socket.setConnected(true);
      await settle();

      expect(harness.api.pageRequests.first.after, 2);
      expect(current().messages.map((message) => message.sequence), [1, 2, 3, 4]);
      expect(harness.api.markedReadUpTo, 4);
    });

    test('also learns that the chat ended while it was away', () async {
      await open();
      harness.api.detail = chatConversation(ended: true, canSend: false, blockedCode: 'CHAT_ENDED');

      harness.socket.setConnected(true);
      await settle();

      expect(current().conversation.ended, isTrue);
    });
  });

  test('a chat that cannot be loaded reports the failure', () async {
    harness.api.loadFailure = const ChatApiException(status: 404, message: 'not found');
    container.listen(provider, (_, _) {});

    await expectLater(container.read(provider.future), throwsA(isA<ChatApiException>()));
  });
}
