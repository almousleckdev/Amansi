import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api_actor.dart';

class AuthTokenStore {
  AuthTokenStore({required ApiActor actor, FlutterSecureStorage? storage})
    : _accessTokenKey = '${actor.storagePrefix}.accessToken',
      _refreshTokenKey = '${actor.storagePrefix}.refreshToken',
      _storage = storage ?? const FlutterSecureStorage();

  static const _readableWhileLocked = IOSOptions(accessibility: KeychainAccessibility.first_unlock);

  final String _accessTokenKey;
  final String _refreshTokenKey;
  final FlutterSecureStorage _storage;
  Future<bool>? _prepared;

  List<String> get _keys => [_accessTokenKey, _refreshTokenKey];

  bool get _onIphone => defaultTargetPlatform == TargetPlatform.iOS;

  Future<void> saveTokenPair({required String accessToken, required String refreshToken}) async {
    await _prepare();
    await _write(_accessTokenKey, accessToken);
    await _write(_refreshTokenKey, refreshToken);
  }

  Future<String?> readAccessToken() => _read(_accessTokenKey);

  Future<String?> readRefreshToken() => _read(_refreshTokenKey);

  Future<void> clear() async {
    await _prepare();
    for (final key in _keys) {
      await _storage.delete(key: key, iOptions: _readableWhileLocked);
      if (_onIphone) await _storage.delete(key: key, iOptions: IOSOptions.defaultOptions);
    }
  }

  Future<String?> _read(String key) async {
    await _prepare();
    return _storage.read(key: key);
  }

  Future<void> _write(String key, String value) =>
      _storage.write(key: key, value: value, iOptions: _readableWhileLocked);

  Future<void> _prepare() async {
    if (!_onIphone) return;
    if (!await (_prepared ??= _makeReadableWhileLocked())) _prepared = null;
  }

  Future<bool> _makeReadableWhileLocked() async {
    try {
      for (final key in _keys) {
        final value = await _storage.read(key: key);
        if (value != null) await _write(key, value);
      }
      return true;
    } on PlatformException {
      return false;
    }
  }
}
