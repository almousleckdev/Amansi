import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/addresses/data/place_autocomplete_service.dart';

class _FixedAdapter implements HttpClientAdapter {
  _FixedAdapter(this.body, {this.statusCode = 200});

  final Map<String, dynamic> body;
  final int statusCode;
  String? lastPath;
  Map<String, dynamic>? lastHeaders;
  Object? lastData;
  Map<String, dynamic>? lastQueryParameters;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastPath = options.path;
    lastHeaders = options.headers;
    lastData = options.data;
    lastQueryParameters = options.queryParameters;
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
  test(
    'suggest returns an empty list for a blank query without calling the API',
    () async {
      final adapter = _FixedAdapter(const {'suggestions': []});
      final dio = Dio(BaseOptions(baseUrl: 'https://places.googleapis.com/v1'))
        ..httpClientAdapter = adapter;
      final service = PlaceAutocompleteService(apiKey: 'test-key', dio: dio);

      final results = await service.suggest(
        '   ',
        biasLatitude: 12.6,
        biasLongitude: -8.0,
      );

      expect(results, isEmpty);
      expect(adapter.lastPath, isNull);
    },
  );

  test('suggest sends the API key header and maps predictions', () async {
    final adapter = _FixedAdapter({
      'suggestions': [
        {
          'placePrediction': {
            'placeId': 'place-1',
            'text': {'text': 'ACI 2000, Bamako'},
          },
        },
      ],
    });
    final dio = Dio(BaseOptions(baseUrl: 'https://places.googleapis.com/v1'))
      ..httpClientAdapter = adapter;
    final service = PlaceAutocompleteService(apiKey: 'test-key', dio: dio);

    final results = await service.suggest(
      'ACI',
      biasLatitude: 12.6,
      biasLongitude: -8.0,
    );

    expect(adapter.lastPath, '/places:autocomplete');
    expect(adapter.lastHeaders?['X-Goog-Api-Key'], 'test-key');
    expect(results, hasLength(1));
    expect(results.first.placeId, 'place-1');
    expect(results.first.description, 'ACI 2000, Bamako');
  });

  test('details resolves coordinates and address components', () async {
    final adapter = _FixedAdapter({
      'location': {'latitude': 12.65, 'longitude': -8.01},
      'addressComponents': [
        {
          'longText': 'Rue 123',
          'types': ['route'],
        },
        {
          'longText': 'ACI 2000',
          'types': ['sublocality'],
        },
        {
          'longText': 'Bamako',
          'types': ['locality'],
        },
      ],
    });
    final dio = Dio(BaseOptions(baseUrl: 'https://places.googleapis.com/v1'))
      ..httpClientAdapter = adapter;
    final service = PlaceAutocompleteService(apiKey: 'test-key', dio: dio);

    final resolved = await service.details('place-1');

    expect(resolved.latitude, 12.65);
    expect(resolved.longitude, -8.01);
    expect(resolved.street, 'Rue 123');
    expect(resolved.neighborhood, 'ACI 2000');
    expect(resolved.city, 'Bamako');
  });

  test('suggest sends a non-empty sessionToken', () async {
    final adapter = _FixedAdapter(const {'suggestions': []});
    final dio = Dio(BaseOptions(baseUrl: 'https://places.googleapis.com/v1'))
      ..httpClientAdapter = adapter;
    final service = PlaceAutocompleteService(apiKey: 'test-key', dio: dio);

    await service.suggest('ACI', biasLatitude: 12.6, biasLongitude: -8.0);

    final data = adapter.lastData as Map<String, dynamic>;
    expect(data['sessionToken'], isA<String>());
    expect((data['sessionToken'] as String).isNotEmpty, isTrue);
  });

  test(
    'details reuses the same sessionToken as the preceding suggest, then a new one starts',
    () async {
      final adapter = _FixedAdapter({'suggestions': []});
      final dio = Dio(BaseOptions(baseUrl: 'https://places.googleapis.com/v1'))
        ..httpClientAdapter = adapter;
      final service = PlaceAutocompleteService(apiKey: 'test-key', dio: dio);

      await service.suggest('ACI', biasLatitude: 12.6, biasLongitude: -8.0);
      final suggestToken =
          (adapter.lastData as Map<String, dynamic>)['sessionToken'] as String;

      adapter.body['location'] = {'latitude': 12.65, 'longitude': -8.01};
      adapter.body['addressComponents'] = const [];
      await service.details('place-1');
      final detailsToken =
          adapter.lastQueryParameters?['sessionToken'] as String?;
      expect(detailsToken, suggestToken);

      await service.suggest(
        'Hamdallaye',
        biasLatitude: 12.6,
        biasLongitude: -8.0,
      );
      final nextSuggestToken =
          (adapter.lastData as Map<String, dynamic>)['sessionToken'] as String;
      expect(nextSuggestToken, isNot(suggestToken));
    },
  );

  test('a failing request throws PlaceLookupException', () async {
    final adapter = _FixedAdapter(const {'error': 'boom'}, statusCode: 500);
    final dio = Dio(BaseOptions(baseUrl: 'https://places.googleapis.com/v1'))
      ..httpClientAdapter = adapter;
    final service = PlaceAutocompleteService(apiKey: 'test-key', dio: dio);

    await expectLater(
      service.suggest('ACI', biasLatitude: 12.6, biasLongitude: -8.0),
      throwsA(isA<PlaceLookupException>()),
    );
  });
}
