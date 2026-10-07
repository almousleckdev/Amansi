import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/auth_interceptor.dart';
import 'package:user_app/core/network/auth_token_store.dart';
import 'package:user_app/core/network/session_expired_marker.dart';

class _FakeAuthTokenStore extends AuthTokenStore {
  String? accessToken = 'expired-access';
  String? refreshToken = 'valid-refresh';

  @override
  Future<void> saveTokenPair({
    required String accessToken,
    required String refreshToken,
  }) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
  }

  @override
  Future<String?> readAccessToken() async => accessToken;

  @override
  Future<String?> readRefreshToken() async => refreshToken;

  @override
  Future<void> clear() async {
    accessToken = null;
    refreshToken = null;
  }
}

class _ScriptedAdapter implements HttpClientAdapter {
  _ScriptedAdapter({
    this.refreshShouldFail = false,
    this.refreshNetworkFailure = false,
    this.protectedRetryStatusCode,
    this.protectedAlwaysUnauthorized = false,
  });

  final bool refreshShouldFail;
  final bool refreshNetworkFailure;
  final int? protectedRetryStatusCode;
  final bool protectedAlwaysUnauthorized;
  int refreshCallCount = 0;
  int protectedCallCount = 0;

  ResponseBody _json(Map<String, dynamic> body, int statusCode) =>
      ResponseBody.fromString(
        jsonEncode(body),
        statusCode,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path == '/api/v1/customer/auth/refresh') {
      refreshCallCount++;
      if (refreshNetworkFailure) {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        );
      }
      if (refreshShouldFail) {
        return _json({'detail': 'invalid refresh token'}, 401);
      }
      return _json({
        'accessToken': 'fresh-access',
        'refreshToken': 'fresh-refresh',
      }, 200);
    }

    if (options.path != '/api/v1/customer/addresses') {
      return _json({'ok': true}, 200);
    }

    protectedCallCount++;
    final isRetry = options.extra['amansi.retried'] == true;
    if (protectedAlwaysUnauthorized) {
      return _json({'detail': 'unauthorized'}, 401);
    }
    if (isRetry && protectedRetryStatusCode != null) {
      return _json({'detail': 'conflict'}, protectedRetryStatusCode!);
    }
    final header = options.headers['Authorization'] as String?;
    if (header == 'Bearer fresh-access') {
      return _json({'ok': true}, 200);
    }
    return _json({'detail': 'unauthorized'}, 401);
  }

  @override
  void close({bool force = false}) {}
}

Dio _buildDio(_ScriptedAdapter adapter, _FakeAuthTokenStore tokenStore, {void Function()? onSessionExpired}) {
  final dio = Dio(BaseOptions(baseUrl: 'http://unused.invalid'));
  dio.httpClientAdapter = adapter;
  dio.interceptors.add(
    AuthInterceptor(dio: dio, tokenStore: tokenStore, onSessionExpired: onSessionExpired ?? () {}),
  );
  return dio;
}

void main() {
  test('attaches the stored access token to a customer request', () async {
    final adapter = _ScriptedAdapter();
    final tokenStore = _FakeAuthTokenStore()..accessToken = 'fresh-access';
    final dio = _buildDio(adapter, tokenStore);

    await dio.get<dynamic>('/api/v1/customer/addresses');

    expect(adapter.protectedCallCount, 1);
  });

  test(
    'leaves a request that already carries an explicit Authorization header untouched',
    () async {
      final adapter = _ScriptedAdapter();
      final tokenStore = _FakeAuthTokenStore()
        ..accessToken = 'stale-token-never-used';
      final dio = _buildDio(adapter, tokenStore);

      await dio.post<dynamic>(
        '/api/v1/customer/auth/verify-phone/otp/request',
        options: Options(
          headers: {'Authorization': 'Bearer explicit-verification-token'},
        ),
        data: {'phoneNumber': '+22370000000'},
      );

      expect(adapter.refreshCallCount, 0);
    },
  );

  test(
    'refreshes once on a 401 and retries the original request with the new token',
    () async {
      final adapter = _ScriptedAdapter();
      final tokenStore = _FakeAuthTokenStore();
      final dio = _buildDio(adapter, tokenStore);

      final response = await dio.get<dynamic>('/api/v1/customer/addresses');

      expect(response.statusCode, 200);
      expect(adapter.refreshCallCount, 1);
      expect(tokenStore.accessToken, 'fresh-access');
      expect(tokenStore.refreshToken, 'fresh-refresh');
    },
  );

  test('concurrent 401s share exactly one refresh call', () async {
    final adapter = _ScriptedAdapter();
    final tokenStore = _FakeAuthTokenStore();
    final dio = _buildDio(adapter, tokenStore);

    final results = await Future.wait([
      dio.get<dynamic>('/api/v1/customer/addresses'),
      dio.get<dynamic>('/api/v1/customer/addresses'),
      dio.get<dynamic>('/api/v1/customer/addresses'),
    ]);

    expect(results.every((r) => r.statusCode == 200), isTrue);
    expect(adapter.refreshCallCount, 1);
  });

  test(
    'a failed refresh clears the token store and rejects with the session-expired marker',
    () async {
      final adapter = _ScriptedAdapter(refreshShouldFail: true);
      final tokenStore = _FakeAuthTokenStore();
      final dio = _buildDio(adapter, tokenStore);

      await expectLater(
        dio.get<dynamic>('/api/v1/customer/addresses'),
        throwsA(
          isA<DioException>().having(
            (e) => e.error,
            'error',
            sessionExpiredMarker,
          ),
        ),
      );
      expect(tokenStore.accessToken, isNull);
      expect(tokenStore.refreshToken, isNull);
    },
  );

  test('a session replaced on another device is reported once even when several requests fail together', () async {
    final adapter = _ScriptedAdapter(refreshShouldFail: true);
    final tokenStore = _FakeAuthTokenStore();
    var expiredCount = 0;
    final dio = _buildDio(adapter, tokenStore, onSessionExpired: () => expiredCount++);

    final results = await Future.wait([
      dio.get<dynamic>('/api/v1/customer/addresses').then<Object?>((_) => null).catchError((_) => 'failed'),
      dio.get<dynamic>('/api/v1/customer/addresses').then<Object?>((_) => null).catchError((_) => 'failed'),
    ]);

    expect(results, ['failed', 'failed']);
    expect(expiredCount, 1);
  });

  test(
    'a missing refresh token rejects with the session-expired marker without calling refresh',
    () async {
      final adapter = _ScriptedAdapter();
      final tokenStore = _FakeAuthTokenStore()..refreshToken = null;
      final dio = _buildDio(adapter, tokenStore);

      await expectLater(
        dio.get<dynamic>('/api/v1/customer/addresses'),
        throwsA(
          isA<DioException>().having(
            (e) => e.error,
            'error',
            sessionExpiredMarker,
          ),
        ),
      );
      expect(adapter.refreshCallCount, 0);
    },
  );

  test(
    'a non-401 failure on the retried request is passed through, not treated as session expiry',
    () async {
      final adapter = _ScriptedAdapter(protectedRetryStatusCode: 409);
      final tokenStore = _FakeAuthTokenStore();
      final dio = _buildDio(adapter, tokenStore);

      await expectLater(
        dio.get<dynamic>('/api/v1/customer/addresses'),
        throwsA(
          isA<DioException>()
              .having((e) => e.response?.statusCode, 'statusCode', 409)
              .having((e) => e.error, 'error', isNot(sessionExpiredMarker)),
        ),
      );
      expect(tokenStore.accessToken, 'fresh-access');
      expect(tokenStore.refreshToken, 'fresh-refresh');
    },
  );

  test('a retried request that 401s again clears the session', () async {
    final adapter = _ScriptedAdapter(protectedAlwaysUnauthorized: true);
    final tokenStore = _FakeAuthTokenStore();
    final dio = _buildDio(adapter, tokenStore);

    await expectLater(
      dio.get<dynamic>('/api/v1/customer/addresses'),
      throwsA(
        isA<DioException>().having(
          (e) => e.error,
          'error',
          sessionExpiredMarker,
        ),
      ),
    );
    expect(adapter.refreshCallCount, 1);
    expect(tokenStore.accessToken, isNull);
    expect(tokenStore.refreshToken, isNull);
  });

  test(
    'a network failure while refreshing does not clear a still-valid session',
    () async {
      final adapter = _ScriptedAdapter(refreshNetworkFailure: true);
      final tokenStore = _FakeAuthTokenStore();
      final dio = _buildDio(adapter, tokenStore);

      await expectLater(
        dio.get<dynamic>('/api/v1/customer/addresses'),
        throwsA(
          isA<DioException>()
              .having((e) => e.response?.statusCode, 'statusCode', 401)
              .having((e) => e.error, 'error', isNot(sessionExpiredMarker)),
        ),
      );
      expect(tokenStore.accessToken, 'expired-access');
      expect(tokenStore.refreshToken, 'valid-refresh');
    },
  );
}
