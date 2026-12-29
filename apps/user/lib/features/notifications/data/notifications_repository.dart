import 'package:amansi_network/amansi_network.dart';

import 'notification_page_dto.dart';

class NotificationsRepository {
  NotificationsRepository(this._client);

  static const _base = '/api/v1/customer/notifications';

  final ApiClient _client;

  Future<NotificationPageDto> page({int page = 0, int size = 20}) async => NotificationPageDto.fromJson(
    (await _client.get(_base, queryParameters: {'page': page, 'size': size})).data as Map<String, dynamic>,
  );

  Future<int> unreadCount() async =>
      (((await _client.get('$_base/unread-count')).data as Map<String, dynamic>)['unread'] as num).toInt();

  Future<void> markRead(String notificationId) async {
    await _client.post('$_base/$notificationId/read');
  }

  Future<void> markAllRead() async {
    await _client.post('$_base/read-all');
  }

  Future<void> clear() async {
    await _client.delete(_base);
  }
}
