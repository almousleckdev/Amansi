import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/notification_dto.dart';
import '../notification_content.dart';

class NotificationDetailScreen extends ConsumerWidget {
  const NotificationDetailScreen({super.key, required this.notification});

  final NotificationDto notification;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)();
    final content = NotificationContent.of(context, notification, now);
    final params = notification.params;
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: l10n.notificationDetailTitle),
      body: AmansiNoticeDetails(
        icon: content.icon,
        color: content.color,
        title: content.title,
        body: content.body,
        facts: [
          (l10n.notificationDateFact, amansiMomentLabel(context, notification.createdAt, now)),
          (l10n.notificationOrderFact, params['orderReference']),
          (l10n.notificationPlaceFact, params['locationName']),
          (l10n.notificationTableFact, content.table),
          (l10n.notificationGuestsFact, params['partySize']),
          (l10n.reasonTitle, params['reason']),
        ],
      ),
    );
  }
}
