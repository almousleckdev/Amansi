import 'dart:math';

import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_chat/src/realtime/chat_socket_url.dart';
import 'package:amansi_chat/src/state/chat_message_ordering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:amansi_chat/testing.dart';

void main() {
  group('reconnection delay', () {
    test('starts at one second and doubles up to a ceiling', () {
      const backoff = ChatBackoff();

      expect(
        [for (var attempt = 0; attempt < 8; attempt++) backoff.delay(attempt).inSeconds],
        [1, 2, 4, 8, 16, 30, 30, 30],
      );
    });

    test('never overflows however long the outage lasts', () {
      expect(const ChatBackoff().delay(10000), const Duration(seconds: 30));
    });
  });

  group('socket address', () {
    test('turns the API address into a WebSocket address', () {
      expect(chatSocketUrl('http://localhost:8080', '/ws'), 'ws://localhost:8080/ws');
      expect(chatSocketUrl('https://api.amansi.test', '/ws'), 'wss://api.amansi.test/ws');
      expect(chatSocketUrl('https://api.amansi.test/', '/ws'), 'wss://api.amansi.test/ws');
    });
  });

  group('message ids', () {
    test('are version 4 UUIDs and do not repeat', () {
      final generator = ChatIdGenerator(Random(7));
      final ids = {for (var i = 0; i < 200; i++) generator.next()};

      expect(ids, hasLength(200));
      for (final id in ids) {
        expect(id, matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
      }
    });
  });

  group('message order', () {
    test('keeps confirmed messages in sequence order and pending ones last', () {
      final pending = ChatMessage.pending(
        conversationId: 'c-1',
        clientMessageId: 'p',
        senderRole: ChatRole.customer,
        kind: ChatMessageKind.text,
        createdAt: chatNow,
        body: 'draft',
      );

      final merged = mergeChatMessages(
        [pending, chatMessage(sequence: 3)],
        [chatMessage(sequence: 1), chatMessage(sequence: 2)],
      );

      expect(merged.map((message) => message.sequence), [1, 2, 3, null]);
    });

    test('a confirmed message replaces the pending one with the same client id and never duplicates', () {
      final pending = ChatMessage.pending(
        conversationId: 'c-1',
        clientMessageId: 'client-5',
        senderRole: ChatRole.customer,
        kind: ChatMessageKind.text,
        createdAt: chatNow,
        body: 'Hi',
      );

      final merged = mergeChatMessages([pending], [chatMessage(sequence: 5, mine: true, body: 'Hi')]);
      final again = mergeChatMessages(merged, [chatMessage(sequence: 5, mine: true, body: 'Hi')]);

      expect(merged, hasLength(1));
      expect(merged.single.sequence, 5);
      expect(merged.single.isConfirmed, isTrue);
      expect(again, hasLength(1));
    });

    test('a late event can never move a message backwards from read to sent', () {
      final read = chatMessage(sequence: 2, mine: true, status: ChatMessageStatus.read);

      final merged = mergeChatMessages([read], [chatMessage(sequence: 2, mine: true, status: ChatMessageStatus.sent)]);

      expect(merged.single.status, ChatMessageStatus.read);
    });
  });
}
