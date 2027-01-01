import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/chat_api.dart';
import '../models/chat_api_exception.dart';
import '../models/chat_conversation.dart';
import '../models/chat_role.dart';
import '../state/chat_api_provider.dart';
import 'chat_conversation_screen.dart';
import 'chat_list_screen.dart';

class ChatNavigation {
  const ChatNavigation._();

  static Future<void> openList(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ChatListScreen()));

  static Future<void> openConversation(BuildContext context, String conversationId) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => ChatConversationScreen(conversationId: conversationId)));

  static Future<ChatApiException?> openSupport(BuildContext context, WidgetRef ref) async {
    try {
      final conversations = await ref.read(chatApiProvider).conversations();
      final support = conversations.where((conversation) => conversation.isSupport).firstOrNull;
      if (support == null) return const ChatApiException(status: 404, message: 'support chat not found');
      if (context.mounted) await openConversation(context, support.id);
      return null;
    } on ChatApiException catch (failure) {
      return failure;
    }
  }

  static Future<ChatApiException?> openRestaurant(BuildContext context, WidgetRef ref, {required String businessId}) =>
      _open(context, ref, (api) => api.openRestaurantChat(businessId));

  static Future<ChatApiException?> openBooking(BuildContext context, WidgetRef ref, {required String bookingId}) =>
      _open(context, ref, (api) => api.openBookingChat(bookingId));

  static Future<ChatApiException?> openOrderChat(
    BuildContext context,
    WidgetRef ref, {
    required String orderId,
    required ChatRole counterpart,
  }) => _open(context, ref, (api) => api.openOrderChat(orderId: orderId, counterpart: counterpart));

  static Future<ChatApiException?> _open(
    BuildContext context,
    WidgetRef ref,
    Future<ChatConversation> Function(ChatApi api) find,
  ) async {
    try {
      final conversation = await find(ref.read(chatApiProvider));
      if (context.mounted) await openConversation(context, conversation.id);
      return null;
    } on ChatApiException catch (failure) {
      return failure;
    }
  }
}
