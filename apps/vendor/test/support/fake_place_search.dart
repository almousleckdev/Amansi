import 'package:amansi_location_picker/amansi_location_picker.dart';

class FakePlaceSearch implements PlaceAutocompleteService {
  @override
  Future<List<PlacePrediction>> suggest(
    String query, {
    required double biasLatitude,
    required double biasLongitude,
  }) async => const [PlacePrediction(placeId: 'badala', description: 'Badalabougou, Bamako')];

  @override
  Future<ResolvedPlace> details(String placeId) async => const ResolvedPlace(
    latitude: 12.62,
    longitude: -7.98,
    street: 'Rue 12',
    neighborhood: 'Badalabougou',
    city: 'Bamako',
  );

  @override
  Future<ResolvedPlace> reverseGeocode(double latitude, double longitude) async =>
      ResolvedPlace(latitude: latitude, longitude: longitude);
}
