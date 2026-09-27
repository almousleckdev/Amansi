import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/api_client.dart';
import 'package:user_app/features/home/data/category_repository.dart';

class _RecordingAdapter implements HttpClientAdapter {
  String? method;
  String? path;
  Map<String, dynamic>? queryParameters;
  List<Map<String, dynamic>> nextResponse = const [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    method = options.method;
    path = options.path;
    queryParameters = options.queryParameters;
    return ResponseBody.fromString(
      jsonEncode(nextResponse),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('lists cuisine categories from the categories endpoint', () async {
    final adapter = _RecordingAdapter()
      ..nextResponse = [
        {'id': 'cat-1', 'kind': 'CUISINE', 'name': 'African cuisine', 'displayOrder': 0, 'status': 'ACTIVE'},
        {'id': 'cat-2', 'kind': 'CUISINE', 'name': 'Desserts', 'displayOrder': 1, 'status': 'ACTIVE'},
      ];
    final client = ApiClient(baseUrl: 'http://unused.invalid')..dio.httpClientAdapter = adapter;
    final repository = CategoryRepository(client);

    final categories = await repository.listCuisineCategories();

    expect(adapter.method, 'GET');
    expect(adapter.path, '/api/v1/categories');
    expect(adapter.queryParameters, {'kind': 'CUISINE'});
    expect(categories.map((c) => c.name), ['African cuisine', 'Desserts']);
  });
}
