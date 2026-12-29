import 'package:amansi_network/testing.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const path = '/api/v1/driver/devices/push-token';
  late RecordingHttpAdapter adapter;

  setUp(() => adapter = RecordingHttpAdapter());

  test('registering sends the phone token, platform and language', () async {
    await ApiPushTokenApi(adapter.client, path: path).register(token: 't', platform: 'IOS', locale: 'fr');

    expect(adapter.method, 'PUT');
    expect(adapter.path, path);
    expect(adapter.body, {'token': 't', 'platform': 'IOS', 'locale': 'fr'});
    expect(adapter.headers?['Authorization'], isNull);
  });

  test('unregistering removes the phone', () async {
    await ApiPushTokenApi(adapter.client, path: path).unregister();

    expect(adapter.method, 'DELETE');
    expect(adapter.path, path);
  });

  test('a rider still applying uses the application token', () async {
    final api = ApiPushTokenApi(adapter.client, path: path, bearerToken: 'applicant');

    await api.register(token: 't', platform: 'ANDROID', locale: 'fr');
    expect(adapter.headers?['Authorization'], 'Bearer applicant');
    await api.unregister();
    expect(adapter.headers?['Authorization'], 'Bearer applicant');
  });
}
