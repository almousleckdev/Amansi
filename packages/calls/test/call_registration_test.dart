import 'package:amansi_calls/amansi_calls.dart';
import 'package:amansi_calls/testing.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeCallApi api;
  late FakeCallTokenSource source;
  late CallRegistration registration;
  const token = CallToken(platform: 'ANDROID', value: 'one');

  setUp(() {
    api = FakeCallApi();
    source = FakeCallTokenSource();
    registration = CallRegistration(api: api, source: source);
  });

  test('the same token is sent once, a new one is sent again', () async {
    await registration.start();
    await registration.start();
    source.emit(token);
    source.emit(token);
    source.emit(const CallToken(platform: 'ANDROID', value: 'two'));
    await pumpEventQueue();
    expect(api.phones.map((phone) => phone.value), ['one', 'two']);
  });

  test('coming back to the app registers the phone again for the current sign-in', () async {
    await registration.start();
    source.emit(token);
    await registration.start();
    await pumpEventQueue();
    expect(api.phones.map((phone) => phone.value), ['one', 'one']);
  });

  test('a refused registration is tried again when the app comes back', () async {
    api.fail('phone', status: 401);
    await registration.start();
    source.emit(token);
    await pumpEventQueue();
    expect(api.phones, isEmpty);
    await registration.start();
    await pumpEventQueue();
    expect(api.phones, hasLength(1));
  });

  test('a token that could not be sent is sent at the next chance', () async {
    api.fail('phone');
    await registration.start();
    source.emit(token);
    await pumpEventQueue();
    expect(api.phones, isEmpty);
    source.emit(token);
    await pumpEventQueue();
    expect(api.phones, hasLength(1));
  });

  test('a token that could not be sent is tried again by itself', () {
    fakeAsync((time) {
      final registration = CallRegistration(api: api, source: source);
      api.fail('phone', times: 2);
      registration.start();
      source.emit(token);
      time.elapse(const Duration(seconds: 30));
      expect(api.phones, hasLength(1));
      api.fail('phone', times: 99);
      source.emit(const CallToken(platform: 'ANDROID', value: 'two'));
      time.flushMicrotasks();
      registration.stop();
      final asked = api.requests.length;
      time.elapse(const Duration(minutes: 5));
      expect(api.requests, hasLength(asked));
    });
  });

  test('the next account registers the same phone again', () async {
    await registration.start();
    source.emit(token);
    await registration.stop();
    source.emit(token);
    await registration.start();
    source.emit(token);
    await pumpEventQueue();
    expect(api.phones, hasLength(2));
  });
}
