import 'package:dio/dio.dart';
import '../../features/user_auth/data/token_pair.dart';
import 'auth_token_store.dart';
import 'session_expired_marker.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor({required this._dio, required this._tokenStore});

  final Dio _dio;
  final AuthTokenStore _tokenStore;
  Future<TokenPair>? _refreshInFlight;

  static bool _needsAutoAuth(RequestOptions options) =>
      options.path.startsWith('/api/v1/customer/') &&
      !options.path.contains('/customer/auth/');

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_needsAutoAuth(options) && options.headers['Authorization'] == null) {
      final token = await _tokenStore.readAccessToken();
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    if (err.response?.statusCode != 401 || !_needsAutoAuth(options)) {
      handler.next(err);
      return;
    }

    if (options.extra['amansi.retried'] == true) {
      await _tokenStore.clear();
      handler.reject(
        DioException(requestOptions: options, error: sessionExpiredMarker),
      );
      return;
    }

    final TokenPair refreshed;
    try {
      refreshed = await _refresh();
    } on StateError {
      await _tokenStore.clear();
      handler.reject(
        DioException(requestOptions: options, error: sessionExpiredMarker),
      );
      return;
    } on DioException catch (refreshError) {
      final status = refreshError.response?.statusCode;
      if (status == 401 || status == 400) {
        await _tokenStore.clear();
        handler.reject(
          DioException(requestOptions: options, error: sessionExpiredMarker),
        );
      } else {
        handler.next(err);
      }
      return;
    } catch (_) {
      handler.next(err);
      return;
    }

    options
      ..headers['Authorization'] = 'Bearer ${refreshed.accessToken}'
      ..extra['amansi.retried'] = true;
    try {
      final response = await _dio.fetch<dynamic>(options);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  Future<TokenPair> _refresh() {
    return _refreshInFlight ??= _performRefresh().whenComplete(
      () => _refreshInFlight = null,
    );
  }

  Future<TokenPair> _performRefresh() async {
    final refreshToken = await _tokenStore.readRefreshToken();
    if (refreshToken == null) {
      throw StateError('no refresh token stored');
    }
    final response = await _dio.post<dynamic>(
      '/api/v1/customer/auth/refresh',
      data: {'refreshToken': refreshToken},
    );
    final pair = TokenPair.fromJson(response.data as Map<String, dynamic>);
    await _tokenStore.saveTokenPair(
      accessToken: pair.accessToken,
      refreshToken: pair.refreshToken,
    );
    return pair;
  }
}
