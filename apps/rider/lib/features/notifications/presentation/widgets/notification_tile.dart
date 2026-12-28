import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../core/formatting/distance_format.dart';
import '../../../../core/money/money_dto.dart';
import '../../../../core/time/relative_time.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/notification_dto.dart';
import '../../data/notification_type.dart';

class NotificationTile extends StatelessWidget {
  const NotificationTile({super.key, required this.notification, required this.now});

  static const _badgeSize = 48.0;

  final NotificationDto notification;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final params = notification.params;
    MoneyDto amount() => MoneyDto(
      amountMinorUnits: int.tryParse(params['amountMinorUnits'] ?? '') ?? 0,
      currency: params['currency'] ?? 'XOF',
    );
    final (icon, color, title, body) = switch (notification.type) {
      NotificationType.newDeliveryOffer => (
        AmansiIcons.restaurant,
        AmansiColors.success,
        l10n.notificationNewDeliveryTitle,
        l10n.notificationNewDeliveryBody(
          params['pickupName'] ?? '',
          formatKilometers((int.tryParse(params['distanceMeters'] ?? '') ?? 0) / 1000, localeName),
        ),
      ),
      NotificationType.earningAdded => (
        AmansiIcons.wallet,
        AmansiColors.success,
        l10n.notificationEarningTitle,
        l10n.notificationEarningBody(params['orderReference'] ?? '', amount().format(localeName)),
      ),
      NotificationType.tipReceived => (
        AmansiIcons.favoriteFilled,
        AmansiColors.success,
        l10n.notificationTipTitle,
        l10n.notificationTipBody(params['orderReference'] ?? '', amount().format(localeName)),
      ),
      NotificationType.withdrawalPaid => (
        AmansiIcons.card,
        AmansiColors.success,
        l10n.notificationPaidTitle,
        l10n.notificationPaidBody(amount().format(localeName)),
      ),
      NotificationType.withdrawalRejected => (
        AmansiIcons.cancelled,
        AmansiColors.danger,
        l10n.notificationRejectedTitle,
        l10n.notificationRejectedBody(params['reason'] ?? ''),
      ),
      NotificationType.deliveryCancelled => (
        AmansiIcons.cancelled,
        AmansiColors.danger,
        l10n.notificationDeliveryCancelledTitle,
        l10n.notificationDeliveryCancelledBody(params['orderReference'] ?? ''),
      ),
      NotificationType.deliveryAssignedByAdmin => (
        AmansiIcons.deliveries,
        AmansiColors.primary,
        l10n.notificationDeliveryAssignedTitle,
        l10n.notificationDeliveryAssignedBody(params['orderReference'] ?? ''),
      ),
      NotificationType.deliveryCodeUnlocked => (
        AmansiIcons.check,
        AmansiColors.success,
        l10n.notificationCodeUnlockedTitle,
        l10n.notificationCodeUnlockedBody(params['orderReference'] ?? ''),
      ),
      NotificationType.driverSetOffline => (
        AmansiIcons.locationOff,
        AmansiColors.danger,
        l10n.notificationSetOfflineTitle,
        l10n.notificationSetOfflineBody,
      ),
      null => (AmansiIcons.notifications, AmansiColors.primary, l10n.notificationUnknownTitle, ''),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s + 2),
      child: Row(
        children: [
          Container(
            width: _badgeSize,
            height: _badgeSize,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
            child: AmansiIcon(icon, color: AmansiColors.surface, size: 24),
          ),
          const SizedBox(width: AmansiSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: notification.read ? FontWeight.w600 : FontWeight.w600,
                    color: AmansiColors.textPrimary,
                  ),
                ),
                if (body.isNotEmpty) Text(body, style: const TextStyle(fontSize: 14, color: AmansiColors.textMuted)),
                Text(
                  relativeTime(l10n, notification.createdAt, now),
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
    );
  }
}
