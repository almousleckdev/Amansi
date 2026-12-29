import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../data/notification_dto.dart';
import '../notification_content.dart';
import '../notification_time.dart';

class NotificationTile extends StatelessWidget {
  const NotificationTile({super.key, required this.notification, required this.now, required this.onTap});

  static const _badgeSize = 44.0;

  final NotificationDto notification;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final content = NotificationContent.of(context, notification, now);
    return AmansiTappable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s + 2),
        child: Row(
          children: [
            Container(
              width: _badgeSize,
              height: _badgeSize,
              decoration: BoxDecoration(shape: BoxShape.circle, color: content.color),
              child: AmansiIcon(content.icon, color: AmansiColors.surface, size: 22),
            ),
            const SizedBox(width: AmansiSpacing.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    content.title,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.textPrimary),
                  ),
                  if (content.body.isNotEmpty)
                    Text(content.body, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
                  Text(
                    describeNotificationTime(context, notification.createdAt, now),
                    style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted),
                  ),
                ],
              ),
            ),
            if (!notification.read)
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: AmansiColors.primary),
              ),
          ],
        ),
      ),
    );
  }
}
