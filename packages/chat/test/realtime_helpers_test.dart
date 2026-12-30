import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_chat/src/state/chat_message_ordering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:amansi_chat/testing.dart';

void main() {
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
