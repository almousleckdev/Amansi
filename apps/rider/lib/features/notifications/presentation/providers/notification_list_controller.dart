import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/notification_type.dart';
import 'unread_count_provider.dart';

class NotificationListController extends InboxListController<NotificationType> {
  @override
  NotificationInbox<NotificationType> get inbox => ref.read(notificationsRepositoryProvider);

  @override
  void onAllRead() => ref.invalidate(unreadCountProvider);
}

final notificationListProvider =
    AsyncNotifierProvider.autoDispose<NotificationListController, PagedList<InboxNotification<NotificationType>>>(
      NotificationListController.new,
    );
