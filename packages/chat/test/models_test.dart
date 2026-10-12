import 'package:amansi_chat/amansi_chat.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('messages', () {
    Map<String, dynamic> json({String sender = 'VENDOR', bool? mine, String kind = 'TEXT', String? status}) => {
      'id': 'm1',
      'conversationId': 'c1',
      'sequence': 7,
      'senderRole': sender,
      'mine': ?mine,
      'kind': kind,
      'body': 'Hello',
      'imageUrl': kind == 'IMAGE' ? 'https://img.test/a.png' : null,
      'createdAt': '2026-10-08T12:00:00Z',
      'clientMessageId': 'client-1',
      'status': status,
    };

    test('reads a message from the REST response', () {
      final message = ChatMessage.fromJson(json(mine: true, status: 'READ'));

      expect(message.sequence, 7);
      expect(message.senderRole, ChatRole.vendor);
      expect(message.mine, isTrue);
      expect(message.status, ChatMessageStatus.read);
      expect(message.isConfirmed, isTrue);
    });

    test('works out who sent an event message from the role of the app', () {
      expect(ChatMessage.fromJson(json(sender: 'CUSTOMER'), selfRole: ChatRole.customer).mine, isTrue);
      expect(ChatMessage.fromJson(json(sender: 'VENDOR'), selfRole: ChatRole.customer).mine, isFalse);
    });

    test('reads an image message', () {
      final message = ChatMessage.fromJson(json(kind: 'IMAGE'));

      expect(message.kind, ChatMessageKind.image);
      expect(message.imageUrl, 'https://img.test/a.png');
    });

    test('a message still being sent has no sequence and says it is sending', () {
      final pending = ChatMessage.pending(
        conversationId: 'c1',
        clientMessageId: 'x',
        senderRole: ChatRole.customer,
        kind: ChatMessageKind.text,
        createdAt: DateTime.utc(2026),
        body: 'Hi',
      );

      expect(pending.isConfirmed, isFalse);
      expect(pending.sendState, ChatSendState.sending);
      expect(pending.mine, isTrue);
    });

    test('an unknown status or role falls back to something safe', () {
      expect(ChatMessageStatus.parse('???'), ChatMessageStatus.sent);
      expect(ChatRole.parse('???'), ChatRole.support);
    });
  });

  group('conversations', () {
    test('reads a conversation with its counterpart, state and last message', () {
      final conversation = ChatConversation.fromJson({
        'id': 'c1',
        'kind': 'CUSTOMER_RIDER',
        'orderId': 'o1',
        'orderReference': 'AMS-1',
        'status': 'ENDED',
        'canSend': false,
        'blockedCode': 'CHAT_ENDED',
        'blockedMessage': 'This order has ended. You can view the chat history.',
        'counterpart': {'role': 'RIDER', 'displayName': 'Moussa', 'avatarUrl': null, 'online': true},
        'lastMessage': null,
        'unreadCount': 3,
        'lastSequence': 9,
        'lastMessageAt': '2026-10-08T12:00:00Z',
      });

      expect(conversation.isSupport, isFalse);
      expect(conversation.ended, isTrue);
      expect(conversation.canSend, isFalse);
      expect(conversation.counterpart.role, ChatRole.rider);
      expect(conversation.counterpart.online, isTrue);
      expect(conversation.unreadCount, 3);
      expect(conversation.lastMessageAt, DateTime.utc(2026, 10, 8, 12));
    });

    test('recognises the support conversation', () {
      final conversation = ChatConversation.fromJson({
        'id': 'c1',
        'kind': 'SUPPORT',
        'status': 'ACTIVE',
        'canSend': true,
        'counterpart': {'role': 'SUPPORT', 'displayName': 'Naddina Support', 'online': true},
        'unreadCount': 0,
        'lastSequence': 0,
      });

      expect(conversation.isSupport, isTrue);
      expect(conversation.counterpart.role, ChatRole.support);
    });
  });

  group('events', () {
    test('reads a message event', () {
      final event = ChatEvent.fromJson({
        'type': 'MESSAGE',
        'conversationId': 'c1',
        'message': {
          'id': 'm1',
          'conversationId': 'c1',
          'sequence': 1,
          'senderRole': 'RIDER',
          'kind': 'TEXT',
          'body': 'On my way',
          'createdAt': '2026-10-08T12:00:00Z',
          'clientMessageId': 'client-1',
        },
      }, ChatRole.customer)!;

      expect(event.type, ChatEventType.message);
      expect(event.message!.mine, isFalse);
      expect(event.message!.body, 'On my way');
    });

    test('reads typing, presence and read events', () {
      final typing = ChatEvent.fromJson({
        'type': 'TYPING',
        'conversationId': 'c1',
        'role': 'VENDOR',
      }, ChatRole.customer)!;
      final presence = ChatEvent.fromJson({
        'type': 'PRESENCE',
        'conversationId': 'c1',
        'role': 'VENDOR',
        'online': true,
      }, ChatRole.customer)!;
      final read = ChatEvent.fromJson({
        'type': 'READ',
        'conversationId': 'c1',
        'role': 'VENDOR',
        'sequence': 4,
      }, ChatRole.customer)!;

      expect(typing.role, ChatRole.vendor);
      expect(presence.online, isTrue);
      expect(read.sequence, 4);
    });

    test('ignores an event type this version does not know', () {
      expect(ChatEvent.fromJson({'type': 'SOMETHING_NEW'}, ChatRole.customer), isNull);
    });
  });

  group('errors', () {
    test('tells the reasons a chat can be closed', () {
      expect(const ChatApiException(status: 409, code: 'CHAT_ENDED', message: '').isEnded, isTrue);
      expect(const ChatApiException(status: 0, message: '').isNetwork, isTrue);
      expect(const ChatApiException(status: 401, message: '').isUnauthorized, isTrue);
    });
  });
}
