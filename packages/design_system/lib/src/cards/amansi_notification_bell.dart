import 'package:flutter/widgets.dart';

import '../adaptive/amansi_circle_button.dart';
import '../icons/amansi_icons.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_badged.dart';

class AmansiNotificationBell extends StatelessWidget {
  const AmansiNotificationBell({super.key, required this.unreadCount, required this.tooltip, required this.onPressed});

  static const badgeKey = Key('notification_unread_badge');
  static const _size = 40.0;

  final int unreadCount;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => AmansiBadged(
    count: unreadCount,
    badgeKey: badgeKey,
    child: AmansiCircleButton(
      icon: AmansiIcons.notifications,
      tooltip: tooltip,
      backgroundColor: AmansiColors.surface,
      iconColor: AmansiColors.primary,
      diameter: _size,
      onPressed: onPressed,
    ),
  );
}
