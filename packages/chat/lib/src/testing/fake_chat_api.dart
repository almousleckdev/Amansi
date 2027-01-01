import 'package:amansi_realtime/amansi_realtime.dart';
import '../../amansi_chat.dart';

import 'chat_fixtures.dart';

class FakeChatApi implements ChatApi {
  List<ChatConversation> list = [];
  ChatConversation detail = chatConversation();
  List<ChatMessage> history = [];
  int unread = 0;
  ChatApiException? sendFailure;
  int sendFailuresLeft = 0;
  ChatApiException? loadFailure;
  ChatApiException? openFailure;
  ChatApiException? deleteFailure;
  final List<String> deleted = [];
  final List<String> calls = [];
  final List<String> sentClientIds = [];
  final List<({int? before, int? after})> pageRequests = [];
  int uploads = 0;
  final List<ChatVoiceNote> voiceNotes = [];
  int nextSequence = 100;
  int markedReadUpTo = 0;

  @override
  Future<List<ChatConversation>> conversations() async {
    calls.add('conversations');
    if (loadFailure != null) throw loadFailure!;
    return list;
  }

  @override
  Future<ChatConversation> conversation(String conversationId) async {
    calls.add('conversation');
    if (loadFailure != null) throw loadFailure!;
    return detail;
  }

  @override
  Future<void> deleteConversation(String conversationId) async {
    calls.add('delete:$conversationId');
    if (deleteFailure != null) throw deleteFailure!;
    deleted.add(conversationId);
    list = [
      for (final conversation in list)
        if (conversation.id != conversationId) conversation,
    ];
  }

  @override
  Future<ChatConversation> openRestaurantChat(String businessId) => _open('restaurant:$businessId');

  @override
  Future<ChatConversation> openBookingChat(String bookingId) => _open('booking:$bookingId');

  @override
  Future<ChatConversation> openOrderChat({required String orderId, required ChatRole counterpart}) =>
      _open('open:$orderId:${counterpart.apiValue}');

  Future<ChatConversation> _open(String call) async {
    calls.add(call);
    if (openFailure case final failure?) throw failure;
    return detail;
  }

  @override
  Future<ChatMessagesPage> messages(String conversationId, {int? before, int? after, int limit = 30}) async {
    calls.add('messages');
    pageRequests.add((before: before, after: after));
    final all = [...history]..sort((a, b) => a.sequence!.compareTo(b.sequence!));
    if (after != null) {
      final newer = all.where((message) => message.sequence! > after).toList();
      return ChatMessagesPage(items: newer.take(limit).toList(), hasMore: newer.length > limit);
    }
    final older = all.where((message) => before == null || message.sequence! < before).toList();
    final page = older.length > limit ? older.sublist(older.length - limit) : older;
    return ChatMessagesPage(items: page, hasMore: older.length > limit);
  }

  @override
  Future<ChatMessage> send(
    String conversationId, {
    required String clientMessageId,
    required ChatMessageKind kind,
    String? body,
    String? imageId,
    String? voiceId,
  }) async {
    calls.add('send:$clientMessageId');
    sentClientIds.add(clientMessageId);
    if (sendFailuresLeft > 0) {
      sendFailuresLeft--;
      throw sendFailure ?? const ChatApiException(status: 0, message: 'network');
    }
    final sequence = nextSequence++;
    return chatMessage(
      sequence: sequence,
      mine: true,
      body: body ?? '',
      clientMessageId: clientMessageId,
      kind: kind,
      imageUrl: imageId == null ? null : 'https://img.test/$imageId.png',
      voice: voiceId == null
          ? null
          : ChatVoiceNote.received(url: 'https://audio.test/$voiceId.m4a', duration: voiceNotes.last.duration),
      conversationId: conversationId,
    );
  }

  @override
  Future<void> markRead(String conversationId, int upToSequence) async {
    calls.add('read:$upToSequence');
    markedReadUpTo = upToSequence;
  }

  @override
  Future<ChatUploadedImage> uploadImage(String conversationId, String filePath) async {
    calls.add('upload');
    uploads++;
    return ChatUploadedImage(imageId: 'img-$uploads', url: 'https://img.test/img-$uploads.png');
  }

  @override
  Future<String> uploadVoice(String conversationId, ChatVoiceNote recording) async {
    calls.add('upload-voice');
    voiceNotes.add(recording);
    return 'voice-${voiceNotes.length}';
  }

  @override
  Future<RealtimeTicket> ticket() async {
    calls.add('ticket');
    return const RealtimeTicket(ticket: 't', expiresInSeconds: 30, endpoint: '/ws', partyTopic: '/topic/x');
  }

  @override
  Future<int> unreadCount() async {
    calls.add('unread');
    return unread;
  }
}
