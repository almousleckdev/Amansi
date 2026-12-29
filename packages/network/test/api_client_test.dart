import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_network/testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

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

  test('each verb is sent with its path, body and explicit token', () async {
    final client = adapter.client;
    final calls = {
      'GET': () => client.get('/x', bearerToken: 't'),
      'POST': () => client.post('/x', data: {'a': 1}, bearerToken: 't'),
      'PUT': () => client.put('/x', data: {'a': 1}, bearerToken: 't'),
      'PATCH': () => client.patch('/x', data: {'a': 1}, bearerToken: 't'),
      'DELETE': () => client.delete('/x', bearerToken: 't'),
    };
    String? authorization;
    client.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          authorization = options.headers['Authorization'] as String?;
          handler.next(options);
        },
      ),
    );

    for (final MapEntry(key: verb, value: send) in calls.entries) {
      authorization = null;
      await send();

      expect(adapter.method, verb);
      expect(adapter.path, '/x');
      expect(adapter.body, verb == 'GET' || verb == 'DELETE' ? isNull : {'a': 1});
      expect(authorization, 'Bearer t');
    }
  });

  test('only a failure that can pass on its own is temporary', () {
    const temporary = {ApiErrorKind.network, ApiErrorKind.rateLimited, ApiErrorKind.forbidden, ApiErrorKind.unknown};

    for (final kind in ApiErrorKind.values) {
      expect(ApiException(kind: kind).isTemporary, temporary.contains(kind), reason: '$kind');
    }
  });

  test('a closed account and a missing password are told apart from a plain 403', () async {
    expect((await failureOf(403, {'code': 'ACCOUNT_REMOVED'})).kind, ApiErrorKind.accountRemoved);
    expect((await failureOf(403, {'code': 'ACCOUNT_BLOCKED'})).kind, ApiErrorKind.accountBlocked);
    expect((await failureOf(403, {'code': 'ACCOUNT_DELETED'})).kind, ApiErrorKind.accountDeleted);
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
