import '../models/call_availability.dart';
import '../models/call_join_key.dart';
import '../models/call_token.dart';
import '../models/voice_call.dart';

abstract interface class CallApi {
  Future<CallAvailability> availability();

  Future<VoiceCall> start({required String conversationId, required String clientCallId});

  Future<VoiceCall?> active();

  Future<VoiceCall> call(String callId);

  Future<VoiceCall> accept(String callId);

  Future<VoiceCall> reject(String callId);

  Future<VoiceCall> hangUp(String callId);

  Future<CallJoinKey> joinKey(String callId);

  Future<void> registerPhone(CallToken token);
}
