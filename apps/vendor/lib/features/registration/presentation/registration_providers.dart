import 'package:amansi_location_picker/amansi_location_picker.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/env_config_provider.dart';
import '../../../core/providers/network_providers.dart';
import '../data/business_category.dart';

final businessCategoriesProvider = FutureProvider.autoDispose<List<BusinessCategory>>(
  (ref) => ref.watch(registrationRepositoryProvider).categories(),
);

final registeredSessionProvider = StateProvider.autoDispose.family<TokenPair?, String>((ref, onboardingToken) => null);

final deviceLocationProvider = Provider<LocationService>((ref) => GeolocatorLocationService());

final placeSearchProvider = Provider<PlaceAutocompleteService>(
  (ref) =>
      PlaceAutocompleteService(apiKey: ref.watch(envConfigProvider).placesApiKey, identity: DeviceAppIdentityHeaders()),
);
