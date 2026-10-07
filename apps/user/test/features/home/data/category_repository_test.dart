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
  test('lists the top-level categories from the categories endpoint', () async {
    final adapter = _RecordingAdapter()
      ..nextResponse = [
        {
          'id': 'cat-1',
          'parentId': null,
          'name': 'Food & Dining',
          'slug': 'food-and-dining',
          'iconUrl': 'https://files.example/food.png',
          'imageUrl': null,
        },
        {'id': 'cat-2', 'parentId': null, 'name': 'Groceries', 'slug': 'groceries'},
      ];
    final client = ApiClient(baseUrl: 'http://unused.invalid')..dio.httpClientAdapter = adapter;
    final repository = CategoryRepository(client);

    final categories = await repository.listTopLevelCategories();

    expect(adapter.method, 'GET');
    expect(adapter.path, '/api/v1/categories');
    expect(adapter.queryParameters, isEmpty);
    expect(categories.map((c) => c.name), ['Food & Dining', 'Groceries']);
    expect(categories.first.iconUrl, 'https://files.example/food.png');
    expect(categories.last.iconUrl, isNull);
  });
}
