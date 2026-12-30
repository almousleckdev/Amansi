import 'package:amansi_push/amansi_push.dart';

import 'notification_type.dart';

abstract interface class NotificationsRepository implements NotificationInbox<NotificationType> {
  Future<void> clear();
}
