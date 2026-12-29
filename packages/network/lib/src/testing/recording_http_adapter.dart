import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../api_client.dart';

class RecordingHttpAdapter implements HttpClientAdapter {
  String? method;
  String? path;
  Map<String, dynamic>? queryParameters;
  Object? body;
  Map<String, dynamic>? headers;
  int statusCode = 200;
  Object? nextResponse = const <String, dynamic>{};
  final Map<String, Object?> responsesByPath = {};
  final List<({String method, String path, Object? body})> requests = [];

  ApiClient get client => ApiClient(baseUrl: 'http://unused.invalid')..dio.httpClientAdapter = this;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    method = options.method;
    path = options.path;
    queryParameters = options.queryParameters;
    body = options.data;
    headers = options.headers;
    requests.add((method: options.method, path: options.path, body: options.data));
    return ResponseBody.fromString(
      jsonEncode(responsesByPath.containsKey(options.path) ? responsesByPath[options.path] : nextResponse),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
