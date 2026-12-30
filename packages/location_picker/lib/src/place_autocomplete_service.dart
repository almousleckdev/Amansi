import 'dart:math';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'app_identity_headers.dart';
import 'place_prediction.dart';
import 'resolved_place.dart';
import 'place_lookup_exception.dart';

class PlaceAutocompleteService {
  PlaceAutocompleteService({required this._apiKey, required this._identity, Dio? dio})
    : _dio = dio ?? Dio(BaseOptions(baseUrl: 'https://places.googleapis.com/v1'));

  final String _apiKey;
  final AppIdentityHeaders _identity;
  final Dio _dio;
  String? _sessionToken;

  String _currentSessionToken() {
    return _sessionToken ??= List.generate(16, (_) => Random().nextInt(16).toRadixString(16)).join();
  }

  Future<List<PlacePrediction>> suggest(
    String query, {
    required double biasLatitude,
    required double biasLongitude,
  }) async {
    if (query.trim().isEmpty) {
      return const [];
    }
    _requireApiKey();
    try {
      final response = await _dio.post<dynamic>(
        '/places:autocomplete',
        options: Options(headers: await _headers()),
        data: {
          'input': query,
          'sessionToken': _currentSessionToken(),
          'locationBias': {
            'circle': {
              'center': {'latitude': biasLatitude, 'longitude': biasLongitude},
              'radius': 20000.0,
            },
          },
        },
      );
      final suggestions = (response.data['suggestions'] as List?) ?? const [];
      return suggestions.map((entry) {
        final prediction = (entry as Map<String, dynamic>)['placePrediction'] as Map<String, dynamic>;
        final text = prediction['text'] as Map<String, dynamic>;
        return PlacePrediction(placeId: prediction['placeId'] as String, description: text['text'] as String);
      }).toList();
    } on DioException catch (error) {
      _logFailure('autocomplete', error);
      throw PlaceLookupException(error.message ?? 'places autocomplete failed');
    }
  }

  Future<Map<String, String>> _headers([Map<String, String> extra = const {}]) async => {
    'X-Goog-Api-Key': _apiKey,
    ...await _identity.load(),
    ...extra,
  };

  void _requireApiKey() {
    if (_apiKey.isNotEmpty) return;
    debugPrint('PlaceAutocompleteService: PLACES_API_KEY is not set. Run with --dart-define-from-file=env/dev.json');
    throw const PlaceLookupException('PLACES_API_KEY is not configured');
  }

  Future<ResolvedPlace> reverseGeocode(double latitude, double longitude) async {
    _requireApiKey();
    try {
      final response = await _dio.get<dynamic>(
        'https://maps.googleapis.com/maps/api/geocode/json',
        queryParameters: {'latlng': '$latitude,$longitude', 'key': _apiKey},
      );
      final data = response.data as Map<String, dynamic>;
      final results = (data['results'] as List?) ?? const [];
      if (results.isEmpty) {
        return ResolvedPlace(latitude: latitude, longitude: longitude);
      }
      final components = (results.first['address_components'] as List?) ?? const [];

      String? componentOfType(String type) {
        for (final entry in components) {
          final component = entry as Map<String, dynamic>;
          final types = (component['types'] as List).cast<String>();
          if (types.contains(type)) {
            return component['long_name'] as String;
          }
        }
        return null;
      }

      return ResolvedPlace(
        latitude: latitude,
        longitude: longitude,
        street: componentOfType('route'),
        neighborhood: componentOfType('sublocality') ?? componentOfType('neighborhood'),
        city: componentOfType('locality'),
        region: componentOfType('administrative_area_level_1'),
      );
    } on DioException catch (error) {
      _logFailure('reverseGeocode', error);
      throw PlaceLookupException(error.message ?? 'reverse geocoding failed');
    }
  }

  void _logFailure(String operation, DioException error) {
    debugPrint(
      'PlaceAutocompleteService.$operation failed: '
      'status=${error.response?.statusCode} '
      'body=${error.response?.data}',
    );
  }

  Future<ResolvedPlace> details(String placeId) async {
    _requireApiKey();
    try {
      final response = await _dio.get<dynamic>(
        '/places/$placeId',
        queryParameters: {'sessionToken': _currentSessionToken()},
        options: Options(headers: await _headers({'X-Goog-FieldMask': 'location,addressComponents'})),
      );
      _sessionToken = null;
      final data = response.data as Map<String, dynamic>;
      final location = data['location'] as Map<String, dynamic>;
      final components = (data['addressComponents'] as List?) ?? const [];

      String? componentOfType(String type) {
        for (final entry in components) {
          final component = entry as Map<String, dynamic>;
          final types = (component['types'] as List).cast<String>();
          if (types.contains(type)) {
            return component['longText'] as String;
          }
        }
        return null;
      }

      return ResolvedPlace(
        latitude: (location['latitude'] as num).toDouble(),
        longitude: (location['longitude'] as num).toDouble(),
        street: componentOfType('route'),
        neighborhood: componentOfType('sublocality') ?? componentOfType('neighborhood'),
        city: componentOfType('locality'),
        region: componentOfType('administrative_area_level_1'),
      );
    } on DioException catch (error) {
      _logFailure('details', error);
      throw PlaceLookupException(error.message ?? 'place details failed');
    }
  }
}
