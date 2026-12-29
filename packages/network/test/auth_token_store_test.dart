import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_network/testing.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const access = 'amansi.driver.accessToken';
  const refresh = 'amansi.driver.refreshToken';
  late RecordedKeychain keychain;

  setUp(() {
    keychain = RecordedKeychain();
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
  });
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('a login saved by an older version stays and becomes readable on a locked iPhone', () async {
    keychain
      ..put(access, 'a')
      ..put(refresh, 'r');
    final store = AuthTokenStore(actor: ApiActor.driver, storage: keychain);
    expect(await store.readAccessToken(), 'a');
    expect(await store.readRefreshToken(), 'r');
    expect(keychain.accessibility.values.toSet(), {'first_unlock'});
    keychain.locked = true;
    expect(await store.readAccessToken(), 'a');
    expect(keychain.writes, 2);
  });

  test('signing out removes a login saved by an older version', () async {
    keychain
      ..put(access, 'a')
      ..put(refresh, 'r')
      ..locked = true;
    final store = AuthTokenStore(actor: ApiActor.driver, storage: keychain);
    await expectLater(store.readAccessToken(), throwsA(anything));
    keychain.locked = false;
    await store.clear();
    expect(keychain.values, isEmpty);
  });

  test('a new login is never replaced by the old one', () async {
    keychain
      ..put(access, 'old')
      ..put(refresh, 'old');
    final store = AuthTokenStore(actor: ApiActor.driver, storage: keychain);
    await Future.wait([store.readAccessToken(), store.saveTokenPair(accessToken: 'new', refreshToken: 'new')]);
    expect(keychain.values.values.toSet(), {'new'});
  });

  test('each app keeps the key names of the logins already on phones', () async {
    const keys = {
      ApiActor.customer: {'amansi.customer.accessToken', 'amansi.customer.refreshToken'},
      ApiActor.driver: {'amansi.driver.accessToken', 'amansi.driver.refreshToken'},
      ApiActor.vendor: {'amansi.vendor.accessToken', 'amansi.vendor.refreshToken'},
    };
    for (final MapEntry(key: actor, value: names) in keys.entries) {
      final phone = RecordedKeychain();
      await AuthTokenStore(actor: actor, storage: phone).saveTokenPair(accessToken: 'a', refreshToken: 'r');
      expect(phone.values.keys.toSet(), names);
    }
  });

  test('Android keeps its storage as it is', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    keychain.put(access, 'a');
    expect(await AuthTokenStore(actor: ApiActor.driver, storage: keychain).readAccessToken(), 'a');
    expect(keychain.writes, 0);
  });
}
