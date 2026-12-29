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
    return AmansiBadged(
      count: unreadCount,
      badgeKey: badgeKey,
      child: AmansiCircleButton(
        icon: AmansiIcons.chat,
        tooltip: AppLocalizations.of(context).chatTooltip,
        backgroundColor: AmansiColors.surface,
        iconColor: AmansiColors.primary,
        diameter: _size,
        onPressed: onPressed,
      ),
    );
  }
}
