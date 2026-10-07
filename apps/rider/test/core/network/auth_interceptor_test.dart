import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/network/auth_interceptor.dart';
import 'package:rider_app/core/network/session_expired_marker.dart';

import '../../support/fake_auth_token_store.dart';
import '../../support/scripted_http_adapter.dart';

void main() {
  late FakeAuthTokenStore store;
  late ScriptedHttpAdapter adapter;
  late Dio dio;
  late int expiredCalls;

  setUp(() {
    store = FakeAuthTokenStore(accessToken: 'expired-access', refreshToken: 'valid-refresh');
    adapter = ScriptedHttpAdapter();
    expiredCalls = 0;
    dio = Dio(BaseOptions(baseUrl: 'http://unused.invalid'))..httpClientAdapter = adapter;
    dio.interceptors.add(AuthInterceptor(dio: dio, tokenStore: store, onSessionExpired: () => expiredCalls++));
  });

  test('adds the stored access token to a driver request', () async {
    adapter.protectedAcceptsToken = 'expired-access';

    final response = await dio.get<dynamic>('/api/v1/driver/presence');

    expect(response.statusCode, 200);
    expect(adapter.lastAuthorization, 'Bearer expired-access');
  });

  test('refreshes once on a 401 and retries with the new token', () async {
    adapter.protectedAcceptsToken = 'fresh-access';

    final response = await dio.get<dynamic>('/api/v1/driver/presence');

    expect(response.statusCode, 200);
    expect(adapter.refreshCalls, 1);
    expect(store.accessToken, 'fresh-access');
    expect(store.refreshToken, 'fresh-refresh');
    expect(expiredCalls, 0);
  });

  test('several parallel 401s share a single refresh', () async {
    adapter.protectedAcceptsToken = 'fresh-access';

    await Future.wait([
      dio.get<dynamic>('/api/v1/driver/presence'),
      dio.get<dynamic>('/api/v1/driver/offers/current'),
      dio.get<dynamic>('/api/v1/driver/summary/today'),
    ]);

    expect(adapter.refreshCalls, 1);
  });

  test('a refresh the server refuses signs the driver out', () async {
    adapter
      ..protectedAcceptsToken = 'fresh-access'
      ..refreshStatus = 401;

    await expectLater(
      dio.get<dynamic>('/api/v1/driver/presence'),
      throwsA(isA<DioException>().having((error) => error.error, 'error', sessionExpiredMarker)),
    );

    expect(store.accessToken, isNull);
    expect(expiredCalls, 1);
  });

  test('a driver without a refresh token is signed out', () async {
    store.refreshToken = null;
    adapter.protectedAcceptsToken = 'fresh-access';

    await expectLater(dio.get<dynamic>('/api/v1/driver/presence'), throwsA(isA<DioException>()));

    expect(expiredCalls, 1);
  });

  test('a network failure while refreshing keeps the session', () async {
    adapter
      ..protectedAcceptsToken = 'fresh-access'
      ..refreshNetworkFailure = true;

    await expectLater(dio.get<dynamic>('/api/v1/driver/presence'), throwsA(isA<DioException>()));

    expect(store.accessToken, 'expired-access');
    expect(expiredCalls, 0);
  });

  test('a token that is still refused after the refresh signs the driver out', () async {
    adapter.protectedAcceptsToken = 'never';

    await expectLater(dio.get<dynamic>('/api/v1/driver/presence'), throwsA(isA<DioException>()));

    expect(expiredCalls, 1);
  });

  test('authentication calls are left alone', () async {
    adapter.protectedAcceptsToken = 'never';

    final response = await dio.post<dynamic>('/api/v1/driver/auth/password/login', data: {});

    expect(response.statusCode, 200);
    expect(adapter.lastAuthorization, isNull);
  });

  test('other apis are left alone', () async {
    final response = await dio.get<dynamic>('/api/v1/customer/orders');

    expect(adapter.lastAuthorization, isNull);
    expect(response.statusCode, 200);
  });
}
