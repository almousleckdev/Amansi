import 'package:amansi_location_picker/amansi_location_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'env_config_provider.dart';

final deviceLocationProvider = Provider<LocationService>((ref) => GeolocatorLocationService());

final placeSearchProvider = Provider<PlaceAutocompleteService>(
  (ref) =>
      PlaceAutocompleteService(apiKey: ref.watch(envConfigProvider).placesApiKey, identity: DeviceAppIdentityHeaders()),
);
