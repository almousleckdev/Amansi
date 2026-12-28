import 'dart:typed_data';

import 'package:dio/dio.dart';

class CannedHttpAdapter implements HttpClientAdapter {
  final List<String> requests = [];
  final List<Object?> bodies = [];
  int _status = 200;
  String _body = '';

  void answer(int status, String body) {
    _status = status;
    _body = body;
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add('${options.method} ${options.path}');
    bodies.add(options.data);
    return ResponseBody.fromString(
      _body,
      _status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
