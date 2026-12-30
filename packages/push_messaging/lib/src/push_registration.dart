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
    _stopRefreshes();
    if (!await gateway.requestPermission()) return;
    _stopRefreshes();
    _refreshes = gateway.tokenRefreshes.listen((fresh) => _register(fresh, locale));
    final token = await gateway.token();
    if (token != null) await _register(token, locale);
  }

  Future<void> stop() async {
    _stopRefreshes();
    try {
      await api.unregister();
    } on Exception {
      return;
    } finally {
      await gateway.deleteToken();
    }
  }

  void _stopRefreshes() {
    unawaited(_refreshes?.cancel());
    _refreshes = null;
  }

  Future<void> _register(String token, String locale) async {
    try {
      await api.register(token: token, platform: _platformName(), locale: locale);
    } on Exception {
      return;
    }
  }
}
