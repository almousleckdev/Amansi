import 'package:amansi_network/amansi_network.dart';

import 'inbox_page.dart';
import 'notification_inbox.dart';

class ApiNotificationInbox<T> implements NotificationInbox<T> {
  const ApiNotificationInbox(this.client, {required this.path, required this.parseType});

  final ApiClient client;
  final String path;
  final T? Function(String value) parseType;

  @override
  Future<InboxPage<T>> page({int page = 0, int size = 20}) async => InboxPage.fromJson(
    (await client.get(path, queryParameters: {'page': page, 'size': size})).data as Map<String, dynamic>,
    parseType,
  );

  @override
  Future<int> unreadCount() async =>
      (((await client.get('$path/unread-count')).data as Map<String, dynamic>)['unread'] as num).toInt();

  @override
  Future<void> markRead(String notificationId) async {
    await client.post('$path/$notificationId/read');
  }

  @override
  Future<void> markAllRead() async {
    await client.post('$path/read-all');
  }

  @override
  Future<void> clear() async {
    await client.delete(path);
  }
}
