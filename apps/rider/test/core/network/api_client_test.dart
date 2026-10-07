import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/network/api_exception.dart';
import 'package:rider_app/core/network/session_expired_marker.dart';

import '../../support/recording_http_adapter.dart';

void main() {
  late RecordingHttpAdapter adapter;

  setUp(() => adapter = RecordingHttpAdapter());

  Future<ApiException> failureOf(int status, [Map<String, dynamic> body = const {}]) async {
    adapter
      ..statusCode = status
      ..nextResponse = body;
    try {
      await adapter.client.get('/x');
    } on ApiException catch (error) {
      return error;
    }
    throw StateError('expected a failure');
  }

  test('maps each status to its kind and keeps the server code and detail', () async {
    final cases = {
      400: ApiErrorKind.validation,
      401: ApiErrorKind.invalidCredentials,
      404: ApiErrorKind.accountNotFound,
      403: ApiErrorKind.forbidden,
      409: ApiErrorKind.conflict,
      410: ApiErrorKind.expired,
      422: ApiErrorKind.domainRuleViolated,
      429: ApiErrorKind.rateLimited,
      500: ApiErrorKind.unknown,
    };

    for (final entry in cases.entries) {
      final error = await failureOf(entry.key, {'detail': 'why', 'code': 'SOME_CODE'});

      expect(error.kind, entry.value, reason: '${entry.key}');
      expect(error.detail, 'why');
      expect(error.code, 'SOME_CODE');
    }
  });

  test('a removed account and a missing password are told apart from a plain 403', () async {
    expect((await failureOf(403, {'code': 'ACCOUNT_REMOVED'})).kind, ApiErrorKind.accountRemoved);
    expect((await failureOf(403, {'detail': 'PASSWORD_NOT_SET'})).kind, ApiErrorKind.passwordNotSet);
  });

  test('keeps the field errors of a validation failure', () async {
    final error = await failureOf(400, {
      'errors': ['code: must not be blank'],
    });

    expect(error.fieldErrors, ['code: must not be blank']);
  });

  test('an expired session reported by the interceptor becomes a session error', () async {
    final client = adapter.client;
    client.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) =>
            handler.reject(DioException(requestOptions: options, error: sessionExpiredMarker)),
      ),
    );

    await expectLater(
      client.get('/x'),
      throwsA(isA<ApiException>().having((error) => error.kind, 'kind', ApiErrorKind.sessionExpired)),
    );
  });

  test('a connection problem is a network error', () async {
    final client = adapter.client;
    client.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) =>
            handler.reject(DioException(requestOptions: options, type: DioExceptionType.connectionError)),
      ),
    );

    await expectLater(
      client.post('/x'),
      throwsA(isA<ApiException>().having((error) => error.kind, 'kind', ApiErrorKind.network)),
    );
  });
}
