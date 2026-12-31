import 'dart:async';

import 'package:amansi_calls/amansi_calls.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_order_progress/amansi_order_progress.dart';

import 'order_progress_api.dart';

class OrderProgressRegistration {
  OrderProgressRegistration({required this.api, required this.display, required this.environment});

  final OrderProgressApi api;
  final OrderProgressDisplay display;
  final Future<String> Function() environment;
  final CallBackoff _backoff = CallBackoff();
  final Map<ProgressTarget?, OrderProgressToken> _waiting = {};
  StreamSubscription<OrderProgressToken>? _tokens;
  bool _retrying = false;

  Future<void> start() async {
    _tokens ??= display.tokens.listen((token) {
      _waiting[token.target] = token;
      unawaited(_register(token));
    });
    await display.start();
  }

  Future<void> stop() async {
    unawaited(_tokens?.cancel());
    _tokens = null;
    _waiting.clear();
    _backoff.reset();
    _retrying = false;
    await display.clear();
  }

  Future<void> _register(OrderProgressToken token) async {
    try {
      await api.register(token, environment: await environment());
      _forget(token);
    } on ApiException catch (failure) {
      if (!failure.isTemporary) return _forget(token);
      _retryLater();
    }
  }

  void _retryLater() {
    if (_retrying || _waiting.isEmpty) return;
    _retrying = true;
    _backoff.retry(() {
      _retrying = false;
      _waiting.values.toList().forEach(_register);
    });
  }

  void _forget(OrderProgressToken token) {
    if (identical(_waiting[token.target], token)) _waiting.remove(token.target);
    if (_waiting.isEmpty) _backoff.reset();
  }
}
