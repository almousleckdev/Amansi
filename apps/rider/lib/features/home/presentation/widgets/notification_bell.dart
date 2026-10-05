import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';

class NotificationBell extends StatelessWidget {
  static const unreadDotKey = Key('notification_unread_dot');

  const NotificationBell({super.key, required this.hasUnread, required this.onPressed});

  static const _size = 44.0;
  static const _dotSize = 10.0;
  static const _unreadDot = Color(0xFF7C4DFF);

  final bool hasUnread;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        AmansiCircleButton(
          icon: AmansiIcons.notifications,
          tooltip: AppLocalizations.of(context).notificationsTooltip,
          backgroundColor: AmansiColors.surface.withValues(alpha: 0.16),
          iconColor: AmansiColors.surface,
          diameter: _size,
          onPressed: onPressed,
        ),
        if (hasUnread)
          Positioned(
            top: 6,
            right: 6,
            child: Container(
              key: unreadDotKey,
              width: _dotSize,
              height: _dotSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _unreadDot,
                border: Border.all(color: AmansiColors.primary, width: 1.5),
              ),
            ),
          ),
      ],
    );
  }
}
