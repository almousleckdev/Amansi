import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/rider_page.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../notification_content.dart';
import '../providers/notification_list_provider.dart';
import 'notification_detail_screen.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)();
    return RiderPage(
      title: l10n.notificationsTitle,
      showBack: true,
      trailing: InboxClearButton(
        inbox: notificationListProvider,
        describeError: localizeApiError,
        color: AmansiColors.surface,
      ),
      body: InboxView(
        inbox: notificationListProvider,
        emptyMessage: l10n.noNotifications,
        now: now,
        noticeOf: (notification) => NotificationContent.of(context, notification),
        onOpen: (notification) => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => NotificationDetailScreen(notification: notification))),
        describeError: localizeApiError,
        errorView: (error, onRetry) => ErrorRetryView(error: error, onRetry: onRetry),
      ),
    );
  }
}
