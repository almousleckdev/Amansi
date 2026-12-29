import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_network/testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/scripted_http_adapter.dart';

void main() {
  for (final actor in ApiActor.values) {
    group('${actor.name} app', () {
      late FakeAuthTokenStore store;
      late ScriptedHttpAdapter adapter;
      late Dio dio;
      late int expiredCalls;

      setUp(() {
        store = FakeAuthTokenStore(accessToken: 'expired-access', refreshToken: 'valid-refresh');
        adapter = ScriptedHttpAdapter(actor);
        expiredCalls = 0;
        dio = Dio(BaseOptions(baseUrl: 'http://unused.invalid'))..httpClientAdapter = adapter;
        dio.interceptors.add(
          AuthInterceptor(actor: actor, dio: dio, tokenStore: store, onSessionExpired: () => expiredCalls++),
        );
      });

      test('adds the stored access token to a protected request', () async {
        adapter.protectedAcceptsToken = 'expired-access';

        final response = await dio.get<dynamic>('${actor.apiRoot}/presence');

        expect(response.statusCode, 200);
        expect(adapter.lastAuthorization, 'Bearer expired-access');
      });

      test('refreshes once on a 401 and retries with the new token', () async {
        adapter.protectedAcceptsToken = 'fresh-access';

        final response = await dio.get<dynamic>('${actor.apiRoot}/presence');

        expect(response.statusCode, 200);
        expect(adapter.refreshCalls, 1);
        expect(store.accessToken, 'fresh-access');
        expect(store.refreshToken, 'fresh-refresh');
        expect(expiredCalls, 0);
      });

      test('several parallel 401s share a single refresh', () async {
        adapter.protectedAcceptsToken = 'fresh-access';

        await Future.wait([
          dio.get<dynamic>('${actor.apiRoot}/presence'),
          dio.get<dynamic>('${actor.apiRoot}/offers/current'),
          dio.get<dynamic>('${actor.apiRoot}/summary/today'),
        ]);

        expect(adapter.refreshCalls, 1);
      });

      test('a refresh the server refuses signs the person out', () async {
        adapter
          ..protectedAcceptsToken = 'fresh-access'
          ..refreshStatus = 401;

        await expectLater(
          dio.get<dynamic>('${actor.apiRoot}/presence'),
          throwsA(isA<DioException>().having((error) => error.error, 'error', sessionExpiredMarker)),
        );

        expect(store.accessToken, isNull);
        expect(expiredCalls, 1);
      });

      test('a person without a refresh token is signed out', () async {
        store.refreshToken = null;
        adapter.protectedAcceptsToken = 'fresh-access';

        await expectLater(dio.get<dynamic>('${actor.apiRoot}/presence'), throwsA(isA<DioException>()));

        expect(expiredCalls, 1);
      });

      test('a network failure while refreshing keeps the session', () async {
        adapter
          ..protectedAcceptsToken = 'fresh-access'
          ..refreshNetworkFailure = true;

        await expectLater(dio.get<dynamic>('${actor.apiRoot}/presence'), throwsA(isA<DioException>()));

        expect(store.accessToken, 'expired-access');
        expect(expiredCalls, 0);
      });

      test('a token that is still refused after the refresh signs the person out', () async {
        adapter.protectedAcceptsToken = 'never';

        await expectLater(dio.get<dynamic>('${actor.apiRoot}/presence'), throwsA(isA<DioException>()));

        expect(expiredCalls, 1);
      });

      test('authentication calls are left alone', () async {
        adapter.protectedAcceptsToken = 'never';

        final response = await dio.post<dynamic>('${actor.apiRoot}/auth/password/login', data: {});

        expect(response.statusCode, 200);
        expect(adapter.lastAuthorization, isNull);
      });

      test('other apis are left alone', () async {
        final response = await dio.get<dynamic>('/api/v1/public/orders');

        expect(adapter.lastAuthorization, isNull);
        expect(response.statusCode, 200);
      });

      test('several requests refused together report the end of the session once', () async {
        adapter.refreshStatus = 401;

        final results = await Future.wait([
          for (var i = 0; i < 3; i++)
            dio.get<dynamic>('${actor.apiRoot}/presence').then((_) => 'ok').catchError((_) => 'failed'),
        ]);

        expect(results, everyElement('failed'));
        expect(expiredCalls, 1);
      });

      test('a person who is not signed in is not reported as an ended session', () async {
        store
          ..accessToken = null
          ..refreshToken = null;

        await expectLater(dio.get<dynamic>('${actor.apiRoot}/presence'), throwsA(isA<DioException>()));

        expect(adapter.refreshCalls, 0);
        expect(expiredCalls, 0);
      });

      test('another failure on the retry is passed on and keeps the session', () async {
        adapter
          ..protectedAcceptsToken = 'fresh-access'
          ..retryStatus = 409;

        await expectLater(
          dio.get<dynamic>('${actor.apiRoot}/presence'),
          throwsA(isA<DioException>().having((error) => error.response?.statusCode, 'status', 409)),
        );

        expect(store.accessToken, 'fresh-access');
        expect(expiredCalls, 0);
      });

      test('a refresh answer that cannot be read keeps the session', () async {
        adapter.refreshBody = const {'unexpected': true};

        await expectLater(
          dio.get<dynamic>('${actor.apiRoot}/presence'),
          throwsA(isA<DioException>().having((error) => error.response?.statusCode, 'status', 401)),
        );

        expect(store.accessToken, 'expired-access');
        expect(expiredCalls, 0);
      });

      test('an explicit token is never replaced', () async {
        adapter.protectedAcceptsToken = 'explicit';

        await dio.get<dynamic>(
          '${actor.apiRoot}/presence',
          options: Options(headers: {'Authorization': 'Bearer explicit'}),
        );

        expect(adapter.lastAuthorization, 'Bearer explicit');
      });
    });
  }
}
