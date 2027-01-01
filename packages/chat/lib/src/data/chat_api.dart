import 'package:amansi_realtime/amansi_realtime.dart';
import '../models/chat_conversation.dart';
import '../models/chat_message.dart';
import '../models/chat_message_kind.dart';
import '../models/chat_messages_page.dart';
import '../models/chat_role.dart';
import '../models/chat_uploaded_image.dart';
import '../models/chat_voice_note.dart';

abstract class ChatApi {
  Future<List<ChatConversation>> conversations();

  Future<ChatConversation> conversation(String conversationId);

  Future<void> deleteConversation(String conversationId);

  Future<ChatConversation> openRestaurantChat(String businessId);

  Future<ChatConversation> openBookingChat(String bookingId);

  Future<ChatConversation> openOrderChat({required String orderId, required ChatRole counterpart});

  Future<ChatMessagesPage> messages(String conversationId, {int? before, int? after, int limit = 30});

  Future<ChatMessage> send(
    String conversationId, {
    required String clientMessageId,
    required ChatMessageKind kind,
    String? body,
    String? imageId,
    String? voiceId,
  });

  Future<void> markRead(String conversationId, int upToSequence);

  Future<ChatUploadedImage> uploadImage(String conversationId, String filePath);

  Future<String> uploadVoice(String conversationId, ChatVoiceNote recording);

  Future<RealtimeTicket> ticket();

  Future<int> unreadCount();
}
