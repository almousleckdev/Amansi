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
    return Stack(
      clipBehavior: Clip.none,
      children: [
        AmansiCircleButton(
          icon: AmansiIcons.chat,
          diameter: 36,
          iconSize: 20,
          tooltip: tooltip,
          backgroundColor: Colors.white.withValues(alpha: 0.18),
          onPressed: onPressed,
        ),
        if (unreadCount > 0)
          PositionedDirectional(
            top: -2,
            end: -2,
            child: Container(
              key: badgeKey,
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(color: AmansiColors.danger, borderRadius: BorderRadius.circular(10)),
              child: Text(
                unreadCount > 99 ? '99+' : '$unreadCount',
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600),
              ),
            ),
          ),
      ],
    );
  }
}
