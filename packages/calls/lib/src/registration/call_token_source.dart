import '../models/call_token.dart';

abstract interface class CallTokenSource {
  Stream<CallToken> get tokens;

  Future<void> start();

  Future<void> stop();
}
