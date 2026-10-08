import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';

class ChatBell extends StatelessWidget {
  const ChatBell({super.key, required this.unreadCount, required this.onPressed});

  static const badgeKey = Key('chat_unread_badge');

  static const _size = 40.0;

  final int unreadCount;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        AmansiCircleButton(
          icon: AmansiIcons.chat,
          tooltip: AppLocalizations.of(context).chatTooltip,
          backgroundColor: AmansiColors.surface,
          iconColor: AmansiColors.primary,
          diameter: _size,
          onPressed: onPressed,
        ),
        if (unreadCount > 0)
          Positioned(
            top: -2,
            right: -2,
            child: Container(
              key: badgeKey,
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: AmansiColors.danger,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AmansiColors.surface, width: 1.5),
              ),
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
