import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class ChatButton extends StatelessWidget {
  const ChatButton({super.key, required this.unreadCount, required this.onPressed, required this.tooltip});

  static const badgeKey = Key('chat-unread-badge');

  final int unreadCount;
  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return AmansiBadged(
      count: unreadCount,
      badgeKey: badgeKey,
      child: AmansiCircleButton(
        icon: AmansiIcons.chat,
        diameter: 36,
        iconSize: 20,
        tooltip: tooltip,
        backgroundColor: Colors.white.withValues(alpha: 0.18),
        onPressed: onPressed,
      ),
    );
  }
}
