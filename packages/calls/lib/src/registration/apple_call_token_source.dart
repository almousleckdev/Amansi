import '../models/call_token.dart';
import '../phone/apple_call_bridge.dart';
import '../strings/call_strings.dart';
import 'call_token_source.dart';

class AppleCallTokenSource implements CallTokenSource {
  AppleCallTokenSource(this._bridge, {required this.language});

  final AppleCallBridge _bridge;
  final String Function() language;

  @override
  Stream<CallToken> get tokens => _bridge.tokens;

  @override
  Future<void> start() => _bridge.receiveCalls(label: CallStrings.forLanguage(language()).naddinaCall);

  @override
  Future<void> stop() => _bridge.stopReceivingCalls();
}
