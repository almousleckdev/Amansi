import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class PlacePrediction {
  const PlacePrediction({required this.placeId, required this.description});

  final String placeId;
  final String description;
}

class ResolvedPlace {
  const ResolvedPlace({
    required this.latitude,
    required this.longitude,
    this.street,
    this.neighborhood,
    this.city,
  });

  final double latitude;
  final double longitude;
  final String? street;
  final String? neighborhood;
  final String? city;
}

class PlaceLookupException implements Exception {
  const PlaceLookupException(this.message);

  final String message;

  @override
  String toString() => 'PlaceLookupException($message)';
}

class PlaceAutocompleteService {
  PlaceAutocompleteService({required this._apiKey, Dio? dio})
    : _dio =
          dio ?? Dio(BaseOptions(baseUrl: 'https://places.googleapis.com/v1'));

  final String _apiKey;
  final Dio _dio;
  String? _sessionToken;

  String _currentSessionToken() {
    return _sessionToken ??= List.generate(
      16,
      (_) => Random().nextInt(16).toRadixString(16),
    ).join();
  }

  Future<List<PlacePrediction>> suggest(
    String query, {
    required double biasLatitude,
    required double biasLongitude,
  }) async {
    if (query.trim().isEmpty) {
      return const [];
    }
    try {
      final response = await _dio.post<dynamic>(
        '/places:autocomplete',
        options: Options(headers: {'X-Goog-Api-Key': _apiKey}),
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
        final prediction =
            (entry as Map<String, dynamic>)['placePrediction']
                as Map<String, dynamic>;
        final text = prediction['text'] as Map<String, dynamic>;
        return PlacePrediction(
          placeId: prediction['placeId'] as String,
          description: text['text'] as String,
        );
      }).toList();
    } on DioException catch (error) {
      _logFailure('autocomplete', error);
      throw PlaceLookupException(error.message ?? 'places autocomplete failed');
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
    try {
      final response = await _dio.get<dynamic>(
        '/places/$placeId',
        queryParameters: {'sessionToken': _currentSessionToken()},
        options: Options(
          headers: {
            'X-Goog-Api-Key': _apiKey,
            'X-Goog-FieldMask': 'location,addressComponents',
          },
        ),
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
        neighborhood:
            componentOfType('sublocality') ?? componentOfType('neighborhood'),
        city: componentOfType('locality'),
      );
    } on DioException catch (error) {
      _logFailure('details', error);
      throw PlaceLookupException(error.message ?? 'place details failed');
    }
  }
}
