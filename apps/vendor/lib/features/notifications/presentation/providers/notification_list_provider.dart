import 'package:amansi_push/amansi_push.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/notification_type.dart';
import 'unread_count_provider.dart';

final notificationListProvider = InboxListController.provider<NotificationType>(
  inbox: notificationsRepositoryProvider,
  unreadCount: unreadCountProvider,
);
