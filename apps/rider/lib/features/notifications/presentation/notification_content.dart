import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../core/formatting/distance_format.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/notification_dto.dart';
import '../data/notification_type.dart';

class NotificationContent {
  const NotificationContent({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
    this.amount,
    this.distance,
  });

  factory NotificationContent.of(BuildContext context, NotificationDto notification) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final params = notification.params;
    final amount = _amount(params, localeName);
    final distance = _distance(params, localeName);
    final (icon, color, title, body) = switch (notification.type) {
      NotificationType.newDeliveryOffer => (
        AmansiIcons.restaurant,
        AmansiColors.success,
        l10n.notificationNewDeliveryTitle,
        l10n.notificationNewDeliveryBody(params['pickupName'] ?? '', distance ?? ''),
      ),
      NotificationType.earningAdded => (
        AmansiIcons.wallet,
        AmansiColors.success,
        l10n.notificationEarningTitle,
        l10n.notificationEarningBody(params['orderReference'] ?? '', amount ?? ''),
      ),
      NotificationType.tipReceived => (
        AmansiIcons.favoriteFilled,
        AmansiColors.success,
        l10n.notificationTipTitle,
        l10n.notificationTipBody(params['orderReference'] ?? '', amount ?? ''),
      ),
      NotificationType.withdrawalPaid => (
        AmansiIcons.card,
        AmansiColors.success,
        l10n.notificationPaidTitle,
        l10n.notificationPaidBody(amount ?? ''),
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
      NotificationType.applicationApproved => (
        AmansiIcons.check,
        AmansiColors.success,
        l10n.notificationApplicationApprovedTitle,
        l10n.notificationApplicationApprovedBody,
      ),
      NotificationType.applicationRejected => (
        AmansiIcons.cancelled,
        AmansiColors.danger,
        l10n.notificationApplicationRejectedTitle,
        params['reason'] ?? '',
      ),
      NotificationType.accountSuspended => (
        AmansiIcons.blocked,
        AmansiColors.danger,
        l10n.notificationAccountSuspendedTitle,
        params['reason'] ?? '',
      ),
      NotificationType.accountReactivated => (
        AmansiIcons.check,
        AmansiColors.success,
        l10n.notificationAccountReactivatedTitle,
        l10n.notificationAccountReactivatedBody,
      ),
      NotificationType.accountDeactivated => (
        AmansiIcons.blocked,
        AmansiColors.danger,
        l10n.notificationAccountDeactivatedTitle,
        params['reason'] ?? '',
      ),
      NotificationType.supportRequestResolved => (
        AmansiIcons.support,
        AmansiColors.success,
        l10n.notificationSupportResolvedTitle,
        l10n.notificationSupportResolvedBody,
      ),
      null => (AmansiIcons.notifications, AmansiColors.primary, l10n.notificationUnknownTitle, ''),
    };
    return NotificationContent(icon: icon, color: color, title: title, body: body, amount: amount, distance: distance);
  }

  final AmansiIconData icon;
  final Color color;
  final String title;
  final String body;
  final String? amount;
  final String? distance;

  static String? _amount(Map<String, String> params, String localeName) {
    final minorUnits = int.tryParse(params['amountMinorUnits'] ?? '');
    final currency = params['currency'];
    if (minorUnits == null || currency == null) return null;
    return MoneyDto(amountMinorUnits: minorUnits, currency: currency).formatWithCode(localeName);
  }

  static String? _distance(Map<String, String> params, String localeName) {
    final meters = int.tryParse(params['distanceMeters'] ?? '');
    return meters == null ? null : formatKilometers(meters / 1000, localeName);
  }
}
