import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_error_retry.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../orders/presentation/open_order_by_id.dart';
import '../../data/notification_dto.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../notification_content.dart';
import '../notification_destination.dart';
import '../providers/notification_list_provider.dart';
import 'notification_detail_screen.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> with ApiActionRunner {
  void _open(NotificationDto notification) {
    final type = notification.type;
    final orderId = notification.params['orderId'];
    if (type != null && type.isAboutAnOrder && orderId != null) {
      unawaited(run(() => openOrderById(context, ref, orderId)));
      return;
    }
    final destination = notificationDestination(
      type,
      ref.read(vendorAccountProvider).valueOrNull,
      visitId: notification.params['visitId'],
      partyId: notification.params['partyId'],
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => destination ?? NotificationDetailScreen(notification: notification)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)();
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(
        title: l10n.notificationsTitle,
        actions: [
          InboxClearButton(inbox: notificationListProvider, describeError: localizeApiError, sharedByTeam: true),
        ],
      ),
      body: InboxView(
        inbox: notificationListProvider,
        emptyMessage: l10n.notificationsEmpty,
        now: now,
        noticeOf: (notification) => NotificationContent.of(context, notification, now),
        onOpen: _open,
        describeError: localizeApiError,
        errorView: (error, onRetry) => ApiErrorRetry(error: error, onRetry: onRetry),
      ),
    );
  }
}
