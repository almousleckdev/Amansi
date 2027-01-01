import 'package:amansi_realtime/amansi_realtime.dart';
import 'package:dio/dio.dart';

import '../models/chat_api_exception.dart';
import '../models/chat_conversation.dart';
import '../models/chat_message.dart';
import '../models/chat_message_kind.dart';
import '../models/chat_messages_page.dart';
import '../models/chat_role.dart';
import '../models/chat_uploaded_image.dart';
import '../models/chat_voice_note.dart';
import 'chat_api.dart';
import 'chat_image_mime_type.dart';

class HttpChatApi implements ChatApi {
  HttpChatApi({required this.dio, required this.basePath});

  static const _recordingMimeType = 'audio/mp4';

  final Dio dio;
  final String basePath;

  @override
  Future<List<ChatConversation>> conversations() async {
    final data = await _call(() => dio.get<dynamic>('$basePath/conversations'));
    return (data as List<dynamic>)
        .map((item) => ChatConversation.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<ChatConversation> conversation(String conversationId) async {
    final data = await _call(() => dio.get<dynamic>('$basePath/conversations/$conversationId'));
    return ChatConversation.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteConversation(String conversationId) async {
    await _call(() => dio.delete<dynamic>('$basePath/conversations/$conversationId'));
  }

  @override
  Future<ChatConversation> openRestaurantChat(String businessId) => _open('restaurants', {'businessId': businessId});

  @override
  Future<ChatConversation> openBookingChat(String bookingId) => _open('bookings', {'bookingId': bookingId});

  @override
  Future<ChatConversation> openOrderChat({required String orderId, required ChatRole counterpart}) =>
      _open('orders', {'orderId': orderId, 'with': counterpart.apiValue});

  Future<ChatConversation> _open(String kind, Map<String, Object?> subject) async {
    final data = await _call(() => dio.post<dynamic>('$basePath/conversations/$kind', data: subject));
    return ChatConversation.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<ChatMessagesPage> messages(String conversationId, {int? before, int? after, int limit = 30}) async {
    final data = await _call(
      () => dio.get<dynamic>(
        '$basePath/conversations/$conversationId/messages',
        queryParameters: {'limit': limit, 'before': ?before, 'after': ?after},
      ),
    );
    return ChatMessagesPage.fromJson(data as Map<String, dynamic>);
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
    final data = await _call(
      () => dio.post<dynamic>(
        '$basePath/conversations/$conversationId/messages',
        data: {
          'clientMessageId': clientMessageId,
          'kind': kind.apiValue,
          'body': ?body,
          'imageId': ?imageId,
          'voiceId': ?voiceId,
        },
      ),
    );
    return ChatMessage.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<void> markRead(String conversationId, int upToSequence) async {
    await _call(
      () => dio.post<dynamic>('$basePath/conversations/$conversationId/read', data: {'upToSequence': upToSequence}),
    );
  }

  @override
  Future<ChatUploadedImage> uploadImage(String conversationId, String filePath) async {
    final form = FormData.fromMap({'file': await _file(filePath, chatImageMimeType(filePath))});
    final data = await _call(() => dio.post<dynamic>('$basePath/conversations/$conversationId/images', data: form));
    return ChatUploadedImage.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<String> uploadVoice(String conversationId, ChatVoiceNote recording) async {
    final form = FormData.fromMap({
      'file': await _file(recording.localPath!, _recordingMimeType),
      'durationMs': recording.duration.inMilliseconds,
    });
    final data = await _call(
      () => dio.post<dynamic>('$basePath/conversations/$conversationId/voice-notes', data: form),
    );
    return (data as Map<String, dynamic>)['voiceId'] as String;
  }

  Future<MultipartFile> _file(String path, String mimeType) =>
      MultipartFile.fromFile(path, filename: path.split('/').last, contentType: DioMediaType.parse(mimeType));

  @override
  Future<RealtimeTicket> ticket() async {
    final data = await _call(() => dio.post<dynamic>('$basePath/ws-ticket'));
    return RealtimeTicket.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<int> unreadCount() async {
    final data = await _call(() => dio.get<dynamic>('$basePath/unread-count'));
    return ((data as Map<String, dynamic>)['unread'] as num).toInt();
  }

  Future<dynamic> _call(Future<Response<dynamic>> Function() request) async {
    try {
      return (await request()).data;
    } on DioException catch (error) {
      throw _exceptionOf(error);
    }
  }

  ChatApiException _exceptionOf(DioException error) {
    final response = error.response;
    if (response == null) {
      return const ChatApiException(status: ChatApiException.networkStatus, message: 'network');
    }
    final body = response.data;
    final detail = body is Map ? body['detail'] as String? : null;
    final code = body is Map ? body['code'] as String? : null;
    return ChatApiException(status: response.statusCode ?? 500, code: code, message: detail ?? 'error');
  }
}
