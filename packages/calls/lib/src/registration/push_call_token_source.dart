import 'dart:async';

import 'package:amansi_push/amansi_push.dart';

import '../models/call_token.dart';
import 'call_token_source.dart';

class PushCallTokenSource implements CallTokenSource {
  PushCallTokenSource(this._gateway);

  final PushGateway _gateway;
  final _tokens = StreamController<CallToken>.broadcast();
  StreamSubscription<String>? _refreshes;

  @override
  Stream<CallToken> get tokens => _tokens.stream;

  @override
  Future<void> start() async {
    _refreshes ??= _gateway.tokenRefreshes.listen(_add);
    final token = await _gateway.token();
    if (token != null) _add(token);
  }

  @override
  Future<void> stop() async {
    unawaited(_refreshes?.cancel());
    _refreshes = null;
  }

  void _add(String token) => _tokens.add(CallToken(platform: 'ANDROID', value: token));
}
