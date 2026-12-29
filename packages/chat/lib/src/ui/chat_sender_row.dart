import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../models/chat_counterpart.dart';
import 'chat_avatar.dart';

class ChatSenderRow extends StatelessWidget {
  const ChatSenderRow({
    super.key,
    required this.sender,
    required this.mine,
    required this.showAvatar,
    required this.child,
  });

  static const avatarSize = 28.0;

  final ChatCounterpart sender;
  final bool mine;
  final bool showAvatar;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final avatar = ExcludeSemantics(
      child: SizedBox.square(
        dimension: avatarSize,
        child: showAvatar ? ChatAvatar(counterpart: sender, size: avatarSize) : null,
      ),
    );
    const gap = SizedBox(width: AmansiSpacing.s);
    return Row(
      mainAxisAlignment: mine ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: mine ? [Flexible(child: child), gap, avatar] : [avatar, gap, Flexible(child: child)],
    );
  }
}
