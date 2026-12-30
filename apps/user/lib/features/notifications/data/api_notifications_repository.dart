import 'package:amansi_push/amansi_push.dart';

import 'notification_type.dart';
import 'notifications_repository.dart';

class ApiNotificationsRepository extends ApiNotificationInbox<NotificationType> implements NotificationsRepository {
  const ApiNotificationsRepository(super.client)
    : super(path: '/api/v1/customer/notifications', parseType: NotificationType.tryParse);

  @override
  Future<void> clear() async {
    await client.delete(path);
  }
}
