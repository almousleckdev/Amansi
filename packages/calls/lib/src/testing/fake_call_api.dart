import '../data/call_api.dart';
import '../models/call_api_exception.dart';
import '../models/call_availability.dart';
import '../models/call_join_key.dart';
import '../models/call_status.dart';
import '../models/call_token.dart';
import '../models/voice_call.dart';
import 'call_fixtures.dart';

class FakeCallApi implements CallApi {
  VoiceCall current = voiceCall();
  VoiceCall? live;
  bool available = true;
  final Map<String, List<CallApiException>> failures = {};
  final List<String> requests = [];
  final List<String> clientCallIds = [];
  final List<CallToken> phones = [];

  void fail(String request, {int status = 0, String? code, int times = 1}) =>
      failures[request] = [for (var index = 0; index < times; index++) CallApiException(status: status, code: code)];

  Future<T> _answer<T>(String request, T Function() result) async {
    requests.add(request);
    final waiting = failures[request.split(':').first];
    if (waiting != null && waiting.isNotEmpty) throw waiting.removeAt(0);
    return result();
  }

  @override
  Future<CallAvailability> availability() =>
      _answer('availability', () => CallAvailability(available: available, topic: '/topic/calls.party.CUSTOMER.1'));

  @override
  Future<VoiceCall> start({required String conversationId, required String clientCallId}) {
    clientCallIds.add(clientCallId);
    return _answer('start:$conversationId', () => current);
  }

  @override
  Future<VoiceCall?> active() => _answer('active', () => live);

  @override
  Future<VoiceCall> call(String callId) => _answer('call:$callId', () => current);

  @override
  Future<VoiceCall> accept(String callId) => _answer(
    'accept:$callId',
    () => current = voiceCall(
      id: callId,
      outgoing: false,
      status: CallStatus.connecting,
      serverTime: current.serverTime,
      joinKey: const CallJoinKey(url: 'wss://calls.test', token: 'from-accept'),
    ),
  );

  @override
  Future<VoiceCall> reject(String callId) => _answer('reject:$callId', () => voiceCall(status: CallStatus.ended));

  @override
  Future<VoiceCall> hangUp(String callId) => _answer('hang-up:$callId', () => voiceCall(status: CallStatus.ended));

  @override
  Future<CallJoinKey> joinKey(String callId) =>
      _answer('join-key:$callId', () => const CallJoinKey(url: 'wss://calls.test', token: 'join'));

  @override
  Future<void> registerPhone(CallToken token) => _answer('phone', () => phones.add(token));
}
