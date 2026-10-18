import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/chat_api_exception.dart';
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

  static Future<ChatApiException?> openRestaurant(
    BuildContext context,
    WidgetRef ref, {
    required String businessId,
  }) async {
    try {
      final conversation = await ref.read(chatApiProvider).openRestaurantChat(businessId);
      if (context.mounted) await openConversation(context, conversation.id);
      return null;
    } on ChatApiException catch (failure) {
      return failure;
    }
  }

  static Future<ChatApiException?> openOrderChat(
    BuildContext context,
    WidgetRef ref, {
    required String orderId,
    required ChatRole counterpart,
  }) async {
    try {
      final conversation = await ref.read(chatApiProvider).openOrderChat(orderId: orderId, counterpart: counterpart);
      if (context.mounted) await openConversation(context, conversation.id);
      return null;
    } on ChatApiException catch (failure) {
      return failure;
    }
  }
}
