import 'package:amansi_push/amansi_push.dart';
import 'package:amansi_push/testing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakePushGateway gateway;
  late FakePushTokenApi api;
  late PushRegistration registration;

  setUp(() {
    gateway = FakePushGateway();
    api = FakePushTokenApi();
    registration = PushRegistration(gateway: gateway, api: api, platformName: () => 'ANDROID');
  });

  test('registers the device token with its platform and language once permission is given', () async {
    await registration.start(locale: 'fr');

    expect(api.calls, ['register:token-1:ANDROID:fr']);
  });

  test('registers nothing when the user refuses notifications', () async {
    gateway.permission = false;

    await registration.start(locale: 'fr');

    expect(api.calls, isEmpty);
  });

  test('registers nothing when the phone gives no token, for example on a simulator', () async {
    gateway.currentToken = null;

    await registration.start(locale: 'fr');

    expect(api.calls, isEmpty);
  });

  test('registers when the phone gives its token late, as an iPhone can on its first start', () async {
    gateway.currentToken = null;
    await registration.start(locale: 'fr');

    gateway.refreshController.add('late-token');
    await Future<void>.delayed(Duration.zero);

    expect(api.calls, ['register:late-token:ANDROID:fr']);
  });

  test('registers again when the token is renewed', () async {
    await registration.start(locale: 'en');

    gateway.refreshController.add('token-2');
    await Future<void>.delayed(Duration.zero);

    expect(api.calls, ['register:token-1:ANDROID:en', 'register:token-2:ANDROID:en']);
  });

  test('a failing server call never throws and the next start tries again', () async {
    api.failure = Exception('offline');
    await registration.start(locale: 'fr');
    api.failure = null;
    await registration.start(locale: 'fr');

    expect(api.calls, ['register:token-1:ANDROID:fr', 'register:token-1:ANDROID:fr']);
  });

  test('stopping tells the server, forgets the phone token and ignores later renewals', () async {
    await registration.start(locale: 'fr');

    await registration.stop();
    gateway.refreshController.add('token-3');
    await Future<void>.delayed(Duration.zero);

    expect(api.calls, ['register:token-1:ANDROID:fr', 'unregister']);
    expect(gateway.deletedTokens, 1);
  });

  test('stopping still forgets the phone token when the server cannot be reached', () async {
    await registration.start(locale: 'fr');
    api.failure = Exception('offline');

    await registration.stop();

    expect(gateway.deletedTokens, 1);
  });

  test('starting twice does not leave two listeners behind', () async {
    await registration.start(locale: 'fr');
    await registration.start(locale: 'fr');
    api.calls.clear();

    gateway.refreshController.add('token-4');
    await Future<void>.delayed(Duration.zero);

    expect(api.calls, ['register:token-4:ANDROID:fr']);
  });
}
