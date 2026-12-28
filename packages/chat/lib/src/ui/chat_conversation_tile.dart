import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../models/chat_conversation.dart';
import '../models/chat_message_kind.dart';
import '../strings/chat_strings.dart';
import 'chat_avatar.dart';
import 'chat_time_format.dart';

class ChatConversationTile extends StatelessWidget {
  const ChatConversationTile({super.key, required this.conversation, required this.now, required this.onTap});

  static const unreadKey = Key('chat_tile_unread');

  final ChatConversation conversation;
  final DateTime now;
  final VoidCallback onTap;

  String _preview(ChatStrings strings) {
    final last = conversation.lastMessage;
    if (last == null) {
      return conversation.orderReference == null ? '' : strings.orderLabel(conversation.orderReference!);
    }
    if (last.kind == ChatMessageKind.call) return strings.callTitle(last);
    final text = switch (last.kind) {
      ChatMessageKind.image => strings.photo,
      ChatMessageKind.voice => strings.voiceMessage,
      ChatMessageKind.text || ChatMessageKind.call => last.body ?? '',
    };
    return last.mine ? '${strings.you}: $text' : text;
  }

  @override
  Widget build(BuildContext context) {
    final strings = ChatStrings.of(context);
    final unread = conversation.unreadCount;
    final stamp = conversation.lastMessageAt;
    final title = conversation.counterpart.displayName;
    final orderContext = conversation.isSupport || conversation.orderReference == null
        ? null
        : strings.orderLabel(conversation.orderReference!);
    return AmansiTappable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.s + 2),
        child: Row(
          children: [
            ChatAvatar(counterpart: conversation.counterpart, size: 46, showOnline: true),
            const SizedBox(width: AmansiSpacing.m - 2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 14, fontWeight: unread > 0 ? FontWeight.w600 : FontWeight.w500),
                        ),
                      ),
                      if (orderContext != null) ...[
                        const SizedBox(width: 6),
                        Text(orderContext, style: const TextStyle(fontSize: 11, color: AmansiColors.textMuted)),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    conversation.ended ? '${strings.ended} · ${_preview(strings)}' : _preview(strings),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: unread > 0 ? AmansiColors.textPrimary : AmansiColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AmansiSpacing.s),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (stamp != null)
                  Text(
                    ChatTimeFormat.listStamp(context, stamp, now),
                    style: const TextStyle(fontSize: 11, color: AmansiColors.textMuted),
                  ),
                const SizedBox(height: 4),
                if (unread > 0)
                  Container(
                    key: unreadKey,
                    constraints: const BoxConstraints(minWidth: 18),
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(color: AmansiColors.primary, borderRadius: BorderRadius.circular(9)),
                    child: Text(
                      unread > 99 ? '99+' : '$unread',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w600),
                    ),
                  )
                else
                  const SizedBox(height: 16),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
