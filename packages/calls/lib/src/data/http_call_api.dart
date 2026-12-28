import 'package:dio/dio.dart';

import '../models/call_api_exception.dart';
import '../models/call_availability.dart';
import '../models/call_join_key.dart';
import '../models/call_token.dart';
import '../models/voice_call.dart';
import 'call_api.dart';

class HttpCallApi implements CallApi {
  HttpCallApi({required this.dio, required this.basePath});

  static const _answerWithin = Duration(seconds: 10);

  final Dio dio;
  final String basePath;

  String get _calls => '$basePath/calls';

  @override
  Future<CallAvailability> availability() async =>
      CallAvailability.fromJson((await _send('GET', '$_calls/availability'))!);

  @override
  Future<VoiceCall> start({required String conversationId, required String clientCallId}) =>
      _call('POST', _calls, {'conversationId': conversationId, 'clientCallId': clientCallId});

  @override
  Future<VoiceCall?> active() async {
    final json = await _send('GET', '$_calls/active');
    return json == null ? null : VoiceCall.fromJson(json);
  }

  @override
  Future<VoiceCall> call(String callId) => _call('GET', '$_calls/$callId');

  @override
  Future<VoiceCall> accept(String callId) => _call('POST', '$_calls/$callId/accept');

  @override
  Future<VoiceCall> reject(String callId) => _call('POST', '$_calls/$callId/reject');

  @override
  Future<VoiceCall> hangUp(String callId) => _call('POST', '$_calls/$callId/hang-up');

  @override
  Future<CallJoinKey> joinKey(String callId) async =>
      CallJoinKey.fromJson((await _send('POST', '$_calls/$callId/join-key'))!);

  @override
  Future<void> registerPhone(CallToken token) => _send('PUT', '$basePath/devices/call-token', {
    'platform': token.platform,
    'token': token.value,
    'environment': ?token.environment,
  });

  Future<VoiceCall> _call(String method, String path, [Object? data]) async =>
      VoiceCall.fromJson((await _send(method, path, data))!);

  Future<Map<String, dynamic>?> _send(String method, String path, [Object? data]) async {
    try {
      final response = await dio.request<dynamic>(
        path,
        data: data,
        options: Options(
          method: method,
          sendTimeout: data == null ? null : _answerWithin,
          receiveTimeout: _answerWithin,
        ),
      );
      final body = response.data;
      return body is Map<String, dynamic> ? body : null;
    } on DioException catch (failure) {
      final body = failure.response?.data;
      throw CallApiException(
        status: failure.response?.statusCode ?? CallApiException.networkStatus,
        code: body is Map ? body['code'] as String? : null,
      );
    }
  }
}
