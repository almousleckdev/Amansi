import 'dart:async';

import '../models/call_token.dart';
import '../registration/call_token_source.dart';

class FakeCallTokenSource implements CallTokenSource {
  final _tokens = StreamController<CallToken>.broadcast(sync: true);
  int starts = 0;
  int stops = 0;

  void emit(CallToken token) => _tokens.add(token);

  @override
  Stream<CallToken> get tokens => _tokens.stream;

  @override
  Future<void> start() async => starts++;

  @override
  Future<void> stop() async => stops++;
}
