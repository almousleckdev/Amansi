import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/time/relative_time.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/notification_dto.dart';
import '../notification_content.dart';

class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    required this.notification,
    required this.now,
    required this.unread,
    required this.onTap,
  });

  final NotificationDto notification;
  final DateTime now;
  final bool unread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final content = NotificationContent.of(context, notification);
    return AmansiNoticeTile(
      icon: content.icon,
      color: content.color,
      title: content.title,
      body: content.body,
      time: relativeTime(AppLocalizations.of(context), notification.createdAt, now),
      unread: unread,
      onTap: onTap,
    );
  }
}
