import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/rider_page.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/notification_dto.dart';
import '../providers/notification_list_controller.dart';
import '../widgets/notification_tile.dart';
import 'notification_detail_screen.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  static const _loadMoreThreshold = 300.0;

  bool _markedRead = false;
  final _opened = <String>{};

  void _open(NotificationDto notification) {
    setState(() => _opened.add(notification.id));
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => NotificationDetailScreen(notification: notification)));
  }

  Future<void> _loadMore() async {
    try {
      await ref.read(notificationListProvider.notifier).loadMore();
    } on ApiException {
      if (mounted) {
        showAmansiMessage(context, AppLocalizations.of(context).loadMoreFailed, tone: AmansiMessageTone.error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)();
    final list = ref.watch(notificationListProvider);
    ref.listen(notificationListProvider, (_, next) {
      if (next.hasValue && !_markedRead) {
        _markedRead = true;
        ref.read(notificationListProvider.notifier).markAllRead();
      }
    });
    return RiderPage(
      title: l10n.notificationsTitle,
      showBack: true,
      body: list.when(
        loading: () => const ShimmerListView(itemCount: 6),
        error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(notificationListProvider)),
        data: (state) {
          if (state.items.isEmpty) {
            return Center(
              child: Text(l10n.noNotifications, style: const TextStyle(color: AmansiColors.textMuted)),
            );
          }
          return NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification.metrics.extentAfter < _loadMoreThreshold) _loadMore();
              return false;
            },
            child: ListView.separated(
              padding: EdgeInsets.zero,
              itemCount: state.items.length,
              separatorBuilder: (_, _) => const AmansiDivider(),
              itemBuilder: (context, index) {
                final notification = state.items[index];
                return NotificationTile(
                  notification: notification,
                  now: now,
                  unread: !notification.read && !_opened.contains(notification.id),
                  onTap: () => _open(notification),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
