import 'dart:convert';
import 'dart:typed_data';

import 'package:amansi_location_picker/amansi_location_picker.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fixed_app_identity_headers.dart';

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
  test('suggest returns an empty list for a blank query without calling the API', () async {
    final adapter = _FixedAdapter(const {'suggestions': []});
    final dio = Dio(BaseOptions(baseUrl: 'https://places.googleapis.com/v1'))..httpClientAdapter = adapter;
    final service = PlaceAutocompleteService(apiKey: 'test-key', identity: const FixedAppIdentityHeaders(), dio: dio);

    final results = await service.suggest('   ', biasLatitude: 12.6, biasLongitude: -8.0);

    expect(results, isEmpty);
    expect(adapter.lastPath, isNull);
  });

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
    final dio = Dio(BaseOptions(baseUrl: 'https://places.googleapis.com/v1'))..httpClientAdapter = adapter;
    final service = PlaceAutocompleteService(apiKey: 'test-key', identity: const FixedAppIdentityHeaders(), dio: dio);

    final results = await service.suggest('ACI', biasLatitude: 12.6, biasLongitude: -8.0);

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
        {
          'longText': 'District de Bamako',
          'types': ['administrative_area_level_1', 'political'],
        },
      ],
    });
    final dio = Dio(BaseOptions(baseUrl: 'https://places.googleapis.com/v1'))..httpClientAdapter = adapter;
    final service = PlaceAutocompleteService(apiKey: 'test-key', identity: const FixedAppIdentityHeaders(), dio: dio);

    final resolved = await service.details('place-1');

    expect(resolved.latitude, 12.65);
    expect(resolved.longitude, -8.01);
    expect(resolved.street, 'Rue 123');
    expect(resolved.neighborhood, 'ACI 2000');
    expect(resolved.city, 'Bamako');
    expect(resolved.region, 'District de Bamako');
  });

  test('suggest sends a non-empty sessionToken', () async {
    final adapter = _FixedAdapter(const {'suggestions': []});
    final dio = Dio(BaseOptions(baseUrl: 'https://places.googleapis.com/v1'))..httpClientAdapter = adapter;
    final service = PlaceAutocompleteService(apiKey: 'test-key', identity: const FixedAppIdentityHeaders(), dio: dio);

    await service.suggest('ACI', biasLatitude: 12.6, biasLongitude: -8.0);

    final data = adapter.lastData as Map<String, dynamic>;
    expect(data['sessionToken'], isA<String>());
    expect((data['sessionToken'] as String).isNotEmpty, isTrue);
  });

  test('details reuses the same sessionToken as the preceding suggest, then a new one starts', () async {
    final adapter = _FixedAdapter({'suggestions': []});
    final dio = Dio(BaseOptions(baseUrl: 'https://places.googleapis.com/v1'))..httpClientAdapter = adapter;
    final service = PlaceAutocompleteService(apiKey: 'test-key', identity: const FixedAppIdentityHeaders(), dio: dio);

    await service.suggest('ACI', biasLatitude: 12.6, biasLongitude: -8.0);
    final suggestToken = (adapter.lastData as Map<String, dynamic>)['sessionToken'] as String;

    adapter.body['location'] = {'latitude': 12.65, 'longitude': -8.01};
    adapter.body['addressComponents'] = const [];
    await service.details('place-1');
    final detailsToken = adapter.lastQueryParameters?['sessionToken'] as String?;
    expect(detailsToken, suggestToken);

    await service.suggest('Hamdallaye', biasLatitude: 12.6, biasLongitude: -8.0);
    final nextSuggestToken = (adapter.lastData as Map<String, dynamic>)['sessionToken'] as String;
    expect(nextSuggestToken, isNot(suggestToken));
  });

  test('a failing request throws PlaceLookupException', () async {
    final adapter = _FixedAdapter(const {'error': 'boom'}, statusCode: 500);
    final dio = Dio(BaseOptions(baseUrl: 'https://places.googleapis.com/v1'))..httpClientAdapter = adapter;
    final service = PlaceAutocompleteService(apiKey: 'test-key', identity: const FixedAppIdentityHeaders(), dio: dio);

    await expectLater(
      service.suggest('ACI', biasLatitude: 12.6, biasLongitude: -8.0),
      throwsA(isA<PlaceLookupException>()),
    );
  });

  test('identifies the app to Google so a key restricted to the Android app is accepted', () async {
    final adapter = _FixedAdapter(const {'suggestions': []});
    final dio = Dio(BaseOptions(baseUrl: 'https://places.googleapis.com/v1'))..httpClientAdapter = adapter;
    final service = PlaceAutocompleteService(apiKey: 'test-key', identity: const FixedAppIdentityHeaders(), dio: dio);

    await service.suggest('Bamako', biasLatitude: 12.6, biasLongitude: -8.0);

    expect(adapter.lastHeaders?['X-Goog-Api-Key'], 'test-key');
    expect(adapter.lastHeaders?['X-Android-Package'], 'com.amansi.user');
    expect(adapter.lastHeaders?['X-Android-Cert'], 'AB12');
  });

  test('sends the same identity together with the field mask when resolving a place', () async {
    final adapter = _FixedAdapter(const {
      'location': {'latitude': 12.6, 'longitude': -8.0},
      'addressComponents': [],
    });
    final dio = Dio(BaseOptions(baseUrl: 'https://places.googleapis.com/v1'))..httpClientAdapter = adapter;
    final service = PlaceAutocompleteService(apiKey: 'test-key', identity: const FixedAppIdentityHeaders(), dio: dio);

    await service.details('place-1');

    expect(adapter.lastHeaders?['X-Android-Cert'], 'AB12');
    expect(adapter.lastHeaders?['X-Goog-FieldMask'], 'location,addressComponents');
  });

  test('reverseGeocode resolves the address components at a pinned coordinate', () async {
    final adapter = _FixedAdapter({
      'results': [
        {
          'address_components': [
            {
              'long_name': 'Rue 123',
              'types': ['route'],
            },
            {
              'long_name': 'ACI 2000',
              'types': ['sublocality'],
            },
            {
              'long_name': 'Bamako',
              'types': ['locality'],
            },
            {
              'long_name': 'District de Bamako',
              'types': ['administrative_area_level_1', 'political'],
            },
          ],
        },
      ],
    });
    final dio = Dio(BaseOptions(baseUrl: 'https://places.googleapis.com/v1'))..httpClientAdapter = adapter;
    final service = PlaceAutocompleteService(apiKey: 'test-key', identity: const FixedAppIdentityHeaders(), dio: dio);

    final resolved = await service.reverseGeocode(12.65, -8.01);

    expect(adapter.lastPath, 'https://maps.googleapis.com/maps/api/geocode/json');
    expect(adapter.lastQueryParameters?['latlng'], '12.65,-8.01');
    expect(adapter.lastQueryParameters?['key'], 'test-key');
    expect(resolved.latitude, 12.65);
    expect(resolved.longitude, -8.01);
    expect(resolved.street, 'Rue 123');
    expect(resolved.neighborhood, 'ACI 2000');
    expect(resolved.city, 'Bamako');
    expect(resolved.region, 'District de Bamako');
  });

  test('reverseGeocode returns bare coordinates when Google finds no address there', () async {
    final adapter = _FixedAdapter(const {'results': []});
    final dio = Dio(BaseOptions(baseUrl: 'https://places.googleapis.com/v1'))..httpClientAdapter = adapter;
    final service = PlaceAutocompleteService(apiKey: 'test-key', identity: const FixedAppIdentityHeaders(), dio: dio);

    final resolved = await service.reverseGeocode(12.65, -8.01);

    expect(resolved.latitude, 12.65);
    expect(resolved.longitude, -8.01);
    expect(resolved.street, isNull);
  });

  test('a failing reverseGeocode request throws PlaceLookupException', () async {
    final adapter = _FixedAdapter(const {'error': 'boom'}, statusCode: 500);
    final dio = Dio(BaseOptions(baseUrl: 'https://places.googleapis.com/v1'))..httpClientAdapter = adapter;
    final service = PlaceAutocompleteService(apiKey: 'test-key', identity: const FixedAppIdentityHeaders(), dio: dio);

    await expectLater(service.reverseGeocode(12.65, -8.01), throwsA(isA<PlaceLookupException>()));
  });

  test('fails fast with a clear error, without calling Google, when no API key is configured', () async {
    final adapter = _FixedAdapter(const {'suggestions': []});
    final dio = Dio(BaseOptions(baseUrl: 'https://places.googleapis.com/v1'))..httpClientAdapter = adapter;
    final service = PlaceAutocompleteService(apiKey: '', identity: const FixedAppIdentityHeaders(), dio: dio);

    await expectLater(
      service.suggest('Bamako', biasLatitude: 12.6, biasLongitude: -8.0),
      throwsA(isA<PlaceLookupException>()),
    );
    await expectLater(service.details('place-1'), throwsA(isA<PlaceLookupException>()));
    await expectLater(service.reverseGeocode(12.65, -8.01), throwsA(isA<PlaceLookupException>()));
    expect(adapter.lastPath, isNull);
  });
}
