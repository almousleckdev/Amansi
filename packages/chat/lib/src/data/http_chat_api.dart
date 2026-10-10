import 'package:dio/dio.dart';

import '../models/chat_api_exception.dart';
import '../models/chat_conversation.dart';
import '../models/chat_message.dart';
import '../models/chat_message_kind.dart';
import '../models/chat_messages_page.dart';
import '../models/chat_role.dart';
import '../models/chat_ticket.dart';
import '../models/chat_uploaded_image.dart';
import 'chat_api.dart';
import 'chat_image_mime_type.dart';

class HttpChatApi implements ChatApi {
  HttpChatApi({required this.dio, required this.basePath});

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
  Future<ChatConversation> openRestaurantChat(String businessId) async {
    final data = await _call(
      () => dio.post<dynamic>('$basePath/conversations/restaurants', data: {'businessId': businessId}),
    );
    return ChatConversation.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<ChatConversation> openOrderChat({required String orderId, required ChatRole counterpart}) async {
    final data = await _call(
      () =>
          dio.post<dynamic>('$basePath/conversations/orders', data: {'orderId': orderId, 'with': counterpart.apiValue}),
    );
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
  }) async {
    final data = await _call(
      () => dio.post<dynamic>(
        '$basePath/conversations/$conversationId/messages',
        data: {'clientMessageId': clientMessageId, 'kind': kind.apiValue, 'body': ?body, 'imageId': ?imageId},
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
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        filePath,
        filename: filePath.split('/').last,
        contentType: DioMediaType.parse(chatImageMimeType(filePath)),
      ),
    });
    final data = await _call(() => dio.post<dynamic>('$basePath/conversations/$conversationId/images', data: form));
    return ChatUploadedImage.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<ChatTicket> ticket() async {
    final data = await _call(() => dio.post<dynamic>('$basePath/ws-ticket'));
    return ChatTicket.fromJson(data as Map<String, dynamic>);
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
