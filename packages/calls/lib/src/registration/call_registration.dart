import 'dart:async';

import '../data/call_api.dart';
import '../models/call_api_exception.dart';
import '../models/call_token.dart';
import '../state/call_backoff.dart';
import 'call_token_source.dart';

class CallRegistration {
  CallRegistration({required this.api, required this.source});

  final CallApi api;
  final CallTokenSource source;
  StreamSubscription<CallToken>? _tokens;
  final CallBackoff _backoff = CallBackoff();
  String? _registered;
  CallToken? _latest;

  Future<void> start() async {
    _tokens ??= source.tokens.listen(_register);
    final known = _latest;
    if (known != null) {
      _registered = null;
      unawaited(_register(known));
    }
    await source.start();
  }

  Future<void> stop() async {
    _registered = null;
    _latest = null;
    _backoff.reset();
    unawaited(_tokens?.cancel());
    _tokens = null;
    await source.stop();
  }

  Future<void> _register(CallToken token) async {
    _latest = token;
    if (_registered == token.value) return;
    _registered = token.value;
    try {
      await api.registerPhone(token);
      if (_registered == token.value) _backoff.reset();
    } on CallApiException catch (failure) {
      if (_registered != token.value) return;
      _registered = null;
      if (!failure.isRefused) _backoff.retry(() => _register(token));
    }
  }
}
