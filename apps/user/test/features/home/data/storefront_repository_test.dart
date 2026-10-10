import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/network/api_client.dart';
import 'package:user_app/features/home/data/storefront_repository.dart';

class _RecordingAdapter implements HttpClientAdapter {
  String? method;
  String? path;
  Map<String, dynamic>? queryParameters;
  Map<String, dynamic> nextResponse = const {'items': [], 'page': 0, 'size': 20, 'total': 0};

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

Map<String, dynamic> _location() => {
      'id': 'loc-1',
      'name': 'Chez Fatou - ACI 2000',
      'address': 'ACI 2000',
      'city': 'Bamako',
      'province': 'District',
      'business': {'id': 'biz-1', 'displayName': 'Chez Fatou', 'logoUrl': null, 'type': 'RESTAURANT'},
      'availability': 'OPEN',
      'nextOpensAt': null,
      'distanceMeters': 1200.0,
      'deliverable': true,
      'canOrder': true,
      'cannotOrderReason': null,
    };

void main() {
  test('lists nearby locations mapping every item', () async {
    final adapter = _RecordingAdapter()
      ..nextResponse = {'items': [_location()], 'page': 0, 'size': 20, 'total': 1};
    final client = ApiClient(baseUrl: 'http://unused.invalid')..dio.httpClientAdapter = adapter;
    final repository = StorefrontRepository(client);

    final result = await repository.listNearby(latitude: 12.6392, longitude: -8.0029);

    expect(adapter.method, 'GET');
    expect(adapter.path, '/api/v1/customer/storefront/locations');
    expect(adapter.queryParameters, {'lat': 12.6392, 'lng': -8.0029});
    expect(result, hasLength(1));
    expect(result.first.businessDisplayName, 'Chez Fatou');
  });

  test('omits lat/lng query params when neither is provided', () async {
    final adapter = _RecordingAdapter();
    final client = ApiClient(baseUrl: 'http://unused.invalid')..dio.httpClientAdapter = adapter;
    final repository = StorefrontRepository(client);

    await repository.listNearby();

    expect(adapter.queryParameters, isEmpty);
  });
}
