import 'dart:async';

import 'package:amansi_network/amansi_network.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_token_store.dart';

void main() {
  late MemoryTokenStore tokens;
  late List<String> steps;

  setUp(() {
    tokens = MemoryTokenStore('access');
    steps = [];
  });

  Future<void> stopAlerts() async => steps.add('alerts');
  Future<void> logOut(String accessToken) async => steps.add('server:$accessToken');

  test('the alerts stop while the session is still valid, then the server and the phone forget it', () async {
    await endSession(tokens: tokens, stopAlerts: stopAlerts, logOut: logOut);

    expect(steps, ['alerts', 'server:access']);
    expect(tokens.accessToken, isNull);
  });

  test('a failure never keeps the person signed in, nor skips the server', () async {
    await endSession(
      tokens: tokens,
      stopAlerts: () async => throw const FormatException('push unavailable'),
      logOut: (accessToken) async {
        await logOut(accessToken);
        throw const ApiException(kind: ApiErrorKind.network);
      },
    );

    expect(steps, ['server:access']);
    expect(tokens.accessToken, isNull);
  });

  test('steps that never answer are given up', () {
    fakeAsync((time) {
      var ended = false;
      unawaited(
        endSession(
          tokens: tokens,
          stopAlerts: () => Completer<void>().future,
          logOut: (_) => Completer<void>().future,
        ).then((_) => ended = true),
      );

      time.elapse(const Duration(seconds: 11));

      expect(ended, isTrue);
      expect(tokens.accessToken, isNull);
    });
  });

  test('without a session the server is not called', () async {
    tokens.accessToken = null;
    await endSession(tokens: tokens, logOut: logOut);
    expect(steps, isEmpty);
  });
}
