import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/chat_conversation.dart';
import '../state/chat_list_controller.dart';
import '../strings/chat_strings.dart';
import 'chat_conversation_tile.dart';

class ChatSwipeableTile extends ConsumerWidget {
  const ChatSwipeableTile({super.key, required this.conversation, required this.now, required this.onTap});

  static const deleteKey = Key('chat_tile_delete');

  final ChatConversation conversation;
  final DateTime now;
  final VoidCallback onTap;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final strings = ChatStrings.of(context);
    final confirmed = await showAmansiConfirmationDialog(
      context: context,
      title: strings.deleteConversationTitle,
      content: strings.deleteConversationMessage,
      confirmText: strings.deleteConversation,
      cancelText: strings.cancel,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(chatListProvider.notifier).delete(conversation.id);
    } catch (_) {
      if (context.mounted) showAmansiMessage(context, strings.deleteFailed, tone: AmansiMessageTone.error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tile = ChatConversationTile(conversation: conversation, now: now, onTap: onTap);
    if (conversation.isSupport) return tile;
    final strings = ChatStrings.of(context);
    return AmansiSwipeActionRow(
      key: ValueKey('swipe_${conversation.id}'),
      borderRadius: 0,
      actions: [
        AmansiSwipeAction(
          label: strings.deleteConversation,
          icon: AmansiIcons.delete,
          color: AmansiColors.danger,
          onPressed: () => _delete(context, ref),
        ),
      ],
      child: ColoredBox(color: AmansiColors.surface, child: tile),
    );
  }
}
