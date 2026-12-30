import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_push/amansi_push.dart';

import 'notification_type.dart';

class ApiNotificationsRepository extends ApiNotificationInbox<NotificationType> {
  ApiNotificationsRepository(super.client)
    : super(path: '${ApiActor.vendor.apiRoot}/notifications', parseType: NotificationType.tryParse);
}
