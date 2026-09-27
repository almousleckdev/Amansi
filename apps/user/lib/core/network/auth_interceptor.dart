import 'package:dio/dio.dart';
import '../../features/user_auth/data/token_pair.dart';
import 'auth_token_store.dart';
import 'session_expired_marker.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor({required Dio dio, required AuthTokenStore tokenStore})
      : _dio = dio,
        _tokenStore = tokenStore;

  final Dio _dio;
  final AuthTokenStore _tokenStore;
  Future<TokenPair>? _refreshInFlight;

  static bool _needsAutoAuth(RequestOptions options) =>
      options.path.startsWith('/api/v1/customer/') && !options.path.contains('/customer/auth/');

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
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

    try {
      final refreshed = await _refresh();
      options.headers['Authorization'] = 'Bearer ${refreshed.accessToken}';
      final response = await _dio.fetch<dynamic>(options);
      handler.resolve(response);
    } catch (_) {
      await _tokenStore.clear();
      handler.reject(DioException(requestOptions: options, error: sessionExpiredMarker));
    }
  }

  Future<TokenPair> _refresh() {
    return _refreshInFlight ??= _performRefresh().whenComplete(() => _refreshInFlight = null);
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
    await _tokenStore.saveTokenPair(accessToken: pair.accessToken, refreshToken: pair.refreshToken);
    return pair;
  }
}
