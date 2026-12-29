import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class NotificationsButton extends StatelessWidget {
  const NotificationsButton({super.key, required this.unreadCount, required this.onPressed, required this.tooltip});

  final int unreadCount;
  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return AmansiBadged(
      count: unreadCount,
      badgeKey: const Key('unread-badge'),
      child: AmansiCircleButton(
        icon: AmansiIcons.notifications,
        diameter: 36,
        iconSize: 20,
        tooltip: tooltip,
        backgroundColor: Colors.white.withValues(alpha: 0.18),
        onPressed: onPressed,
      ),
    );
  }
}
