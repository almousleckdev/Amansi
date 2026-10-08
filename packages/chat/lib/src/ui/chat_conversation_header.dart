import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../models/chat_conversation.dart';
import '../strings/chat_strings.dart';
import 'chat_avatar.dart';
import 'chat_typing_label.dart';

class ChatConversationHeader extends StatelessWidget {
  const ChatConversationHeader({super.key, required this.conversation, required this.typing});

  static const statusKey = Key('chat_header_status');

  final ChatConversation conversation;
  final bool typing;

  @override
  Widget build(BuildContext context) {
    final strings = ChatStrings.of(context);
    final counterpart = conversation.counterpart;
    final reference = conversation.orderReference;
    final subtitle = conversation.isSupport
        ? null
        : reference == null
        ? null
        : strings.orderLabel(reference);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ChatAvatar(counterpart: counterpart, size: 28, showOnline: true),
            if (typing) const Padding(padding: EdgeInsets.only(top: 1), child: ChatTypingLabel()),
          ],
        ),
        const SizedBox(width: AmansiSpacing.s),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                counterpart.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              Text(
                key: statusKey,
                conversation.ended
                    ? strings.ended
                    : (subtitle ?? (counterpart.online ? strings.online : strings.offline)),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  color: !conversation.ended && subtitle == null && counterpart.online
                      ? AmansiColors.success
                      : AmansiColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
