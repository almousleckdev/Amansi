import 'dart:async';

import 'package:flutter/foundation.dart';

import 'push_gateway.dart';
import 'push_token_api.dart';

class PushRegistration {
  PushRegistration({required this.gateway, required this.api, String Function()? platformName})
    : _platformName = platformName ?? _currentPlatformName;

  final PushGateway gateway;
  final PushTokenApi api;
  final String Function() _platformName;
  StreamSubscription<String>? _refreshes;

  static String _currentPlatformName() => defaultTargetPlatform == TargetPlatform.iOS ? 'IOS' : 'ANDROID';

  Future<void> start({required String locale}) async {
    await _refreshes?.cancel();
    _refreshes = null;
    if (!await gateway.requestPermission()) return;
    final token = await gateway.token();
    if (token == null) return;
    await _register(token, locale);
    _refreshes = gateway.tokenRefreshes.listen((fresh) => _register(fresh, locale));
  }

  Future<void> stop() async {
    await _refreshes?.cancel();
    _refreshes = null;
    try {
      await api.unregister();
    } on Exception {
      return;
    } finally {
      await gateway.deleteToken();
    }
  }

  Future<void> _register(String token, String locale) async {
    try {
      await api.register(token: token, platform: _platformName(), locale: locale);
    } on Exception {
      return;
    }
  }
}
