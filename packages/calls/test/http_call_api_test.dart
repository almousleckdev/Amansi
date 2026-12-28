import 'dart:convert';

import 'package:amansi_calls/amansi_calls.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/canned_http_adapter.dart';

void main() {
  late CannedHttpAdapter server;
  late HttpCallApi api;

  setUp(() {
    server = CannedHttpAdapter();
    api = HttpCallApi(
      dio: Dio(BaseOptions(baseUrl: 'https://api.test'))..httpClientAdapter = server,
      basePath: '/api/v1/driver',
    );
  });

  final body = jsonEncode({
    'id': 'call-1',
    'conversationId': 'c-1',
    'direction': 'INCOMING',
    'status': 'CONNECTING',
    'endReason': null,
    'counterpartName': 'Awa',
    'counterpartAvatarUrl': null,
    'counterpartPhone': '7******8',
    'createdAt': '2026-12-28T12:00:00Z',
    'connectedAt': null,
    'deadlineAt': '2026-12-28T12:00:20Z',
    'serverTime': '2026-12-28T12:00:00Z',
    'reconnecting': false,
    'joinKey': {'url': 'wss://calls.test', 'token': 'secret', 'expiresAt': '2026-12-28T12:05:00Z'},
  });

  test('accepting reads the call with its key', () async {
    server.answer(200, body);
    final call = await api.accept('call-1');
    expect(server.requests.single, 'POST /api/v1/driver/calls/call-1/accept');
    expect(call.outgoing, isFalse);
    expect(call.status, CallStatus.connecting);
    expect(call.deadlineAt!.difference(call.serverTime), const Duration(seconds: 20));
    expect(call.joinKey?.token, 'secret');
    expect(call.counterpartPhone, '7******8');
  });

  test('no running call is an empty answer', () async {
    server.answer(204, '');
    expect(await api.active(), isNull);
  });

  test('an Android phone is registered without an environment', () async {
    server.answer(204, '');
    await api.registerPhone(const CallToken(platform: 'ANDROID', value: 'one'));
    expect(server.requests.single, 'PUT /api/v1/driver/devices/call-token');
    expect(server.bodies.single, {'platform': 'ANDROID', 'token': 'one'});
  });

  test('refusals become problems a person understands', () async {
    Future<CallProblem> problem(int status, String? code) async {
      server.answer(status, jsonEncode({'code': code}));
      try {
        await api.start(conversationId: 'c-1', clientCallId: 'x');
      } on CallApiException catch (failure) {
        return failure.problem;
      }
      fail('the request was expected to be refused');
    }

    expect(await problem(409, 'CALL_BUSY'), CallProblem.busy);
    expect(await problem(409, 'CALL_NOT_SUPPORTED'), CallProblem.notSupported);
    expect(await problem(503, 'CALLS_UNAVAILABLE'), CallProblem.unavailable);
    expect(await problem(429, null), CallProblem.tooMany);
    expect(await problem(409, 'CHAT_ENDED'), CallProblem.notAllowed);
    expect(await problem(500, null), CallProblem.network);
  });
}
