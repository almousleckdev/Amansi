import 'dart:async';

import 'package:dio/dio.dart';

import 'auth_token_store.dart';
import 'session_expired_marker.dart';
import 'token_pair.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor({required this._dio, required this._tokenStore, required this._onSessionExpired});

  static const _retriedFlag = 'amansi.retried';
  static const _refreshPath = '/api/v1/driver/auth/refresh';

  final Dio _dio;
  final AuthTokenStore _tokenStore;
  final void Function() _onSessionExpired;
  Future<TokenPair>? _refreshInFlight;

  static bool _needsAutoAuth(RequestOptions options) =>
      options.path.startsWith('/api/v1/driver/') && !options.path.startsWith('/api/v1/driver/auth/');

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (_needsAutoAuth(options) && options.headers['Authorization'] == null) {
      final token = await _tokenStore.readAccessToken();
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    if (err.response?.statusCode != 401 || !_needsAutoAuth(options)) {
      handler.next(err);
      return;
    }
    if (options.extra[_retriedFlag] == true) {
      await _expire(handler, options);
      return;
    }
    final TokenPair refreshed;
    try {
      refreshed = await _refresh();
    } on StateError {
      await _expire(handler, options);
      return;
    } on DioException catch (refreshError) {
      final status = refreshError.response?.statusCode;
      if (status == 401 || status == 400) {
        await _expire(handler, options);
      } else {
        handler.next(err);
      }
      return;
    }
    options
      ..headers['Authorization'] = 'Bearer ${refreshed.accessToken}'
      ..extra[_retriedFlag] = true;
    try {
      handler.resolve(await _dio.fetch<dynamic>(options));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  Future<void> _expire(ErrorInterceptorHandler handler, RequestOptions options) async {
    await _tokenStore.clear();
    _onSessionExpired();
    handler.reject(DioException(requestOptions: options, error: sessionExpiredMarker));
  }

  Future<TokenPair> _refresh() => _refreshInFlight ??= _performRefresh().whenComplete(() => _refreshInFlight = null);

  Future<TokenPair> _performRefresh() async {
    final refreshToken = await _tokenStore.readRefreshToken();
    if (refreshToken == null) throw StateError('no refresh token stored');
    final response = await _dio.post<dynamic>(_refreshPath, data: {'refreshToken': refreshToken});
    final pair = TokenPair.fromJson(response.data as Map<String, dynamic>);
    await _tokenStore.saveTokenPair(accessToken: pair.accessToken, refreshToken: pair.refreshToken);
    return pair;
  }
}
