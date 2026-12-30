import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/network/api_error_retry.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../orders/presentation/open_order_details.dart';
import '../../data/notification_dto.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../notification_content.dart';
import '../notification_destination.dart';
import '../providers/notification_list_controller.dart';
import 'notification_detail_screen.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> with ApiActionRunner {
  void _open(NotificationDto notification) {
    if (notification.params['orderId'] case final orderId?) {
      unawaited(run(() => _openOrder(orderId)));
      return;
    }
    final destination = notificationDestination(notification.type, ref.read(vendorAccountProvider).valueOrNull);
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => destination ?? NotificationDetailScreen(notification: notification)),
    );
  }

  Future<void> _openOrder(String orderId) async {
    final order = await ref.read(orderRepositoryProvider).fetch(orderId);
    if (mounted) openOrderDetails(context, order);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)();
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: l10n.notificationsTitle),
      body: ref
          .watch(notificationListProvider)
          .when(
            loading: () => const ShimmerListView(),
            error: (error, _) => ApiErrorRetry(error: error, onRetry: () => ref.invalidate(notificationListProvider)),
            data: (state) => InboxList(
              state: state,
              emptyMessage: l10n.notificationsEmpty,
              onShown: ref.read(notificationListProvider.notifier).markAllRead,
              onLoadMore: () => run(ref.read(notificationListProvider.notifier).loadMore),
              onOpen: _open,
              tileOf: (notification, {required unread, required onTap}) {
                final content = NotificationContent.of(context, notification, now);
                return AmansiNoticeTile(
                  icon: content.icon,
                  color: content.color,
                  title: content.title,
                  body: content.body,
                  time: amansiMomentLabel(context, notification.createdAt, now),
                  unread: unread,
                  onTap: onTap,
                );
              },
            ),
          ),
    );
  }
}
