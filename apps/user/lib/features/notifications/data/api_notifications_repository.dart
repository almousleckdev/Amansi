import 'package:amansi_push/amansi_push.dart';

import 'notification_type.dart';

class ApiNotificationsRepository extends ApiNotificationInbox<NotificationType> {
  const ApiNotificationsRepository(super.client)
    : super(path: '/api/v1/customer/notifications', parseType: NotificationType.tryParse);
}
