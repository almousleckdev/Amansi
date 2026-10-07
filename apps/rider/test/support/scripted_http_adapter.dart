import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

class ScriptedHttpAdapter implements HttpClientAdapter {
  String protectedAcceptsToken = 'valid';
  int refreshStatus = 200;
  bool refreshNetworkFailure = false;
  int refreshCalls = 0;
  String? lastAuthorization;

  ResponseBody _json(Map<String, dynamic> body, int status) => ResponseBody.fromString(
    jsonEncode(body),
    status,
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
    if (options.path == '/api/v1/driver/auth/refresh') {
      refreshCalls++;
      if (refreshNetworkFailure) {
        throw DioException(requestOptions: options, type: DioExceptionType.connectionError);
      }
      if (refreshStatus != 200) return _json({'detail': 'invalid refresh token'}, refreshStatus);
      return _json({'accessToken': 'fresh-access', 'refreshToken': 'fresh-refresh'}, 200);
    }
    lastAuthorization = options.headers['Authorization'] as String?;
    final needsToken = options.path.startsWith('/api/v1/driver/') && !options.path.startsWith('/api/v1/driver/auth/');
    if (needsToken && lastAuthorization != 'Bearer $protectedAcceptsToken') {
      return _json({'detail': 'expired'}, 401);
    }
    return _json({'ok': true}, 200);
  }

  @override
  void close({bool force = false}) {}
}
