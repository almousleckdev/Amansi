import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/chat_role.dart';
import 'chat_list_controller.dart';

final orderChatUnreadProvider = Provider.autoDispose.family<int, ({String orderId, ChatRole counterpart})>((ref, chat) {
  final conversations = ref.watch(chatListProvider).valueOrNull ?? const [];
  return conversations
      .where(
        (conversation) => conversation.orderId == chat.orderId && conversation.counterpart.role == chat.counterpart,
      )
      .fold(0, (total, conversation) => total + conversation.unreadCount);
});
