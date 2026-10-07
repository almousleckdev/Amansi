import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/api_client.dart';
import 'package:user_app/core/network/api_error_kind.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/core/network/session_expired_marker.dart';

class _FixedAdapter implements HttpClientAdapter {
  _FixedAdapter(this.statusCode, this.body);

  final int statusCode;
  final Map<String, dynamic> body;
  String? lastMethod;
  String? lastPath;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastMethod = options.method;
    lastPath = options.path;
    return ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('get issues a GET request and returns the response', () async {
    final adapter = _FixedAdapter(200, const {'ok': true});
    final client = ApiClient(baseUrl: 'http://unused.invalid')
      ..dio.httpClientAdapter = adapter;

    await client.get('/api/v1/customer/addresses');

    expect(adapter.lastMethod, 'GET');
    expect(adapter.lastPath, '/api/v1/customer/addresses');
  });

  test('put issues a PUT request with a body', () async {
    final adapter = _FixedAdapter(200, const {'ok': true});
    final client = ApiClient(baseUrl: 'http://unused.invalid')
      ..dio.httpClientAdapter = adapter;

    await client.put('/api/v1/customer/addresses/a1', data: {'label': 'Home'});

    expect(adapter.lastMethod, 'PUT');
  });

  test('delete issues a DELETE request', () async {
    final adapter = _FixedAdapter(204, const {});
    final client = ApiClient(baseUrl: 'http://unused.invalid')
      ..dio.httpClientAdapter = adapter;

    await client.delete('/api/v1/customer/addresses/a1');

    expect(adapter.lastMethod, 'DELETE');
  });

  test(
    'a DioException carrying the session-expired marker maps to ApiErrorKind.sessionExpired',
    () async {
      final adapter = _FixedAdapter(401, const {'detail': 'unauthorized'});
      final client = ApiClient(baseUrl: 'http://unused.invalid')
        ..dio.httpClientAdapter = adapter
        ..dio.interceptors.add(
          InterceptorsWrapper(
            onError: (err, handler) => handler.reject(
              DioException(
                requestOptions: err.requestOptions,
                error: sessionExpiredMarker,
              ),
            ),
          ),
        );

      await expectLater(
        client.get('/api/v1/customer/addresses'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.kind,
            'kind',
            ApiErrorKind.sessionExpired,
          ),
        ),
      );
    },
  );

  test(
    'a 409 response carries the backend code and detail separately',
    () async {
      final adapter = _FixedAdapter(409, const {
        'code': 'CONFLICT',
        'detail': 'a customer may save at most 10 addresses',
      });
      final client = ApiClient(baseUrl: 'http://unused.invalid')
        ..dio.httpClientAdapter = adapter;

      await expectLater(
        client.post('/api/v1/customer/addresses'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.code, 'code', 'CONFLICT')
              .having(
                (e) => e.detail,
                'detail',
                'a customer may save at most 10 addresses',
              ),
        ),
      );
    },
  );
}
