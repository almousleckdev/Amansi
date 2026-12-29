import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';

class NotificationBell extends StatelessWidget {
  static const badgeKey = Key('notification_unread_badge');

  const NotificationBell({super.key, required this.unreadCount, required this.onPressed});

  static const _size = 40.0;

  final int unreadCount;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return AmansiBadged(
      count: unreadCount,
      badgeKey: badgeKey,
      child: AmansiCircleButton(
        icon: AmansiIcons.notifications,
        tooltip: AppLocalizations.of(context).notificationsTooltip,
        backgroundColor: AmansiColors.surface,
        iconColor: AmansiColors.primary,
        diameter: _size,
        onPressed: onPressed,
      ),
    );
  }
}
