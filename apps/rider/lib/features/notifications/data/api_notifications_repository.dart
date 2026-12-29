import 'package:amansi_network/amansi_network.dart';

import 'notification_page_dto.dart';
import 'notifications_repository.dart';

class ApiNotificationsRepository implements NotificationsRepository {
  ApiNotificationsRepository(this._client);

  static const _base = '/api/v1/driver/notifications';

  final ApiClient _client;

  @override
  Future<NotificationPageDto> page({int page = 0, int size = 20}) async => NotificationPageDto.fromJson(
    (await _client.get(_base, queryParameters: {'page': page, 'size': size})).data as Map<String, dynamic>,
  );

  @override
  Future<int> unreadCount() async =>
      (((await _client.get('$_base/unread-count')).data as Map<String, dynamic>)['unread'] as num).toInt();

  @override
  Future<void> markRead(String notificationId) async {
    await _client.post('$_base/$notificationId/read');
  }

  @override
  Future<void> markAllRead() async {
    await _client.post('$_base/read-all');
  }
}
