import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_realtime/amansi_realtime.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/http_chat_api.dart';
import '../models/chat_role.dart';
import '../realtime/chat_ticket_source.dart';
import '../realtime/topic_chat_socket.dart';
import 'chat_api_provider.dart';
import 'chat_incoming_message_provider.dart';
import 'chat_self_avatar_url_provider.dart';
import 'chat_self_role_provider.dart';
import 'chat_socket_provider.dart';

List<Override> chatOverrides({
  required ApiActor actor,
  required ApiClient Function(Ref ref) client,
  required String Function(Ref ref) serverUrl,
  required String? Function(Ref ref) selfAvatarUrl,
  required void Function(Ref ref, String conversationId) onIncomingMessage,
}) {
  final role = switch (actor) {
    ApiActor.customer => ChatRole.customer,
    ApiActor.driver => ChatRole.rider,
    ApiActor.vendor => ChatRole.vendor,
  };
  return [
    chatSelfRoleProvider.overrideWithValue(role),
    chatSelfAvatarUrlProvider.overrideWith(selfAvatarUrl),
    chatIncomingMessageHandlerProvider.overrideWith(
      (ref) =>
          (conversationId) => onIncomingMessage(ref, conversationId),
    ),
    chatApiProvider.overrideWith((ref) => HttpChatApi(dio: client(ref).dio, basePath: '${actor.apiRoot}/chat')),
    chatSocketProvider.overrideWith(
      (ref) => TopicChatSocket(
        topic: StompTopicConnection(tickets: ChatTicketSource(ref.watch(chatApiProvider)), serverUrl: serverUrl(ref)),
        selfRole: role,
      ),
    ),
  ];
}
