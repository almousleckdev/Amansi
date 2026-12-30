import 'package:amansi_network/testing.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late RecordingHttpAdapter adapter;
  late ApiNotificationInbox<String> inbox;

  setUp(() {
    adapter = RecordingHttpAdapter();
    inbox = ApiNotificationInbox(adapter.client, path: '/inbox', parseType: (value) => value == 'KNOWN' ? value : null);
  });

  Map<String, dynamic> pageOf(List<String> types, {required int total}) => {
    'items': [
      for (final type in types)
        {
          'id': type,
          'type': type,
          'params': {'orderId': 'o-1'},
          'createdAt': '2026-12-30T10:00:00Z',
          'read': false,
        },
    ],
    'page': 0,
    'size': 2,
    'total': total,
  };

  test('reads a page and keeps a type it does not know', () async {
    adapter.nextResponse = pageOf(['KNOWN', 'NEWER'], total: 3);

    final page = await inbox.page(size: 2);

    expect(adapter.path, '/inbox');
    expect(adapter.queryParameters, {'page': 0, 'size': 2});
    expect(page.items.map((item) => item.type), ['KNOWN', null]);
    expect(page.items.first.params, {'orderId': 'o-1'});
    expect(page.hasMore, isTrue);
  });

  test('knows the last page', () async {
    adapter.nextResponse = pageOf(['KNOWN'], total: 1);

    expect((await inbox.page(size: 2)).hasMore, isFalse);
  });

  test('marks one or every notification as read', () async {
    await inbox.markRead('n-1');
    expect((adapter.method, adapter.path), ('POST', '/inbox/n-1/read'));

    await inbox.markAllRead();
    expect((adapter.method, adapter.path), ('POST', '/inbox/read-all'));
  });
}
