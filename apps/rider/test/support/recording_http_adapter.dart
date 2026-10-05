import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:rider_app/core/network/api_client.dart';

class RecordingHttpAdapter implements HttpClientAdapter {
  String? method;
  String? path;
  Map<String, dynamic>? queryParameters;
  Object? body;
  int statusCode = 200;
  Object? nextResponse = const <String, dynamic>{};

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
    return ResponseBody.fromString(
      jsonEncode(nextResponse),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
