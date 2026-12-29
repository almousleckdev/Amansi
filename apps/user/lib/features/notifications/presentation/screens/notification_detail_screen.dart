import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../orders/presentation/screens/order_tracking_screen.dart';
import '../../../referrals/presentation/screens/invite_friends_screen.dart';
import '../../data/notification_dto.dart';
import '../notification_content.dart';
import '../notification_time.dart';
import '../widgets/notification_fact.dart';

class NotificationDetailScreen extends StatelessWidget {
  const NotificationDetailScreen({super.key, required this.notification});

  static const _badgeSize = 72.0;

  final NotificationDto notification;

  void _open(BuildContext context, Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    final content = NotificationContent.of(context, notification, now);
    final params = notification.params;
    final orderId = params['orderId'];
    final facts = [
      (l10n.notificationFactDate, describeNotificationTime(context, notification.createdAt, now)),
      (l10n.notificationFactOrder, params['orderReference']),
      (l10n.notificationFactRestaurant, params['businessName']),
      (l10n.notificationFactReason, params['reason']),
      (l10n.notificationFactCoupon, params['couponCode']),
    ];
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: l10n.notificationDetailTitle),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AmansiSpacing.l),
          children: [
            Center(
              child: Container(
                width: _badgeSize,
                height: _badgeSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(shape: BoxShape.circle, color: content.color),
                child: AmansiIcon(content.icon, color: AmansiColors.surface, size: 34),
              ),
            ),
            const SizedBox(height: AmansiSpacing.m),
            Text(
              content.title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AmansiColors.textPrimary),
            ),
            if (content.body.isNotEmpty) ...[
              const SizedBox(height: AmansiSpacing.s),
              Text(
                content.body,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, height: 1.4, color: AmansiColors.textMuted),
              ),
            ],
            const SizedBox(height: AmansiSpacing.l),
            for (final (label, value) in facts)
              if (value != null && value.isNotEmpty) NotificationFact(label: label, value: value),
            if (orderId != null) ...[
              const SizedBox(height: AmansiSpacing.l),
              AmansiButton(
                label: l10n.notificationOpenOrder,
                onPressed: () => _open(context, OrderTrackingScreen(orderId: orderId)),
              ),
            ] else if (notification.type?.isAboutInvitations ?? false) ...[
              const SizedBox(height: AmansiSpacing.l),
              AmansiButton(
                label: l10n.notificationOpenInvitations,
                onPressed: () => _open(context, const InviteFriendsScreen()),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
