import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/auth_token_store.dart';

import '../../support/recorded_keychain.dart';

void main() {
  const access = 'amansi.customer.accessToken';
  const refresh = 'amansi.customer.refreshToken';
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
    final store = AuthTokenStore(storage: keychain);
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
    final store = AuthTokenStore(storage: keychain);
    await expectLater(store.readAccessToken(), throwsA(anything));
    keychain.locked = false;
    await store.clear();
    expect(keychain.values, isEmpty);
  });

  test('a new login is never replaced by the old one', () async {
    keychain
      ..put(access, 'old')
      ..put(refresh, 'old');
    final store = AuthTokenStore(storage: keychain);
    await Future.wait([store.readAccessToken(), store.saveTokenPair(accessToken: 'new', refreshToken: 'new')]);
    expect(keychain.values.values.toSet(), {'new'});
  });

  test('Android keeps its storage as it is', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    keychain.put(access, 'a');
    expect(await AuthTokenStore(storage: keychain).readAccessToken(), 'a');
    expect(keychain.writes, 0);
  });
}
