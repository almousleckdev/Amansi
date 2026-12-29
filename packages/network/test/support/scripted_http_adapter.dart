import 'dart:convert';
import 'dart:typed_data';

import 'package:amansi_network/amansi_network.dart';
import 'package:dio/dio.dart';

class ScriptedHttpAdapter implements HttpClientAdapter {
  ScriptedHttpAdapter(this.actor);

  final ApiActor actor;
  String protectedAcceptsToken = 'valid';
  int refreshStatus = 200;
  Object refreshBody = const {'accessToken': 'fresh-access', 'refreshToken': 'fresh-refresh'};
  bool refreshNetworkFailure = false;
  int? retryStatus;
  int refreshCalls = 0;
  String? lastAuthorization;

  ResponseBody _json(Object body, int status) => ResponseBody.fromString(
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
    if (options.path == '${actor.apiRoot}/auth/refresh') {
      refreshCalls++;
      if (refreshNetworkFailure) {
        throw DioException(requestOptions: options, type: DioExceptionType.connectionError);
      }
      if (refreshStatus != 200) return _json({'detail': 'invalid refresh token'}, refreshStatus);
      return _json(refreshBody, 200);
    }
    lastAuthorization = options.headers['Authorization'] as String?;
    final needsToken =
        options.path.startsWith('${actor.apiRoot}/') && !options.path.startsWith('${actor.apiRoot}/auth/');
    if (needsToken && lastAuthorization != 'Bearer $protectedAcceptsToken') {
      return _json({'detail': 'expired'}, 401);
    }
    if (options.extra['amansi.retried'] == true && retryStatus != null) return _json({'detail': 'no'}, retryStatus!);
    return _json({'ok': true}, 200);
  }

  @override
  void close({bool force = false}) {}
}
