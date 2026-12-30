import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_location_picker/amansi_location_picker.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/network_providers.dart';
import '../data/business_category.dart';

final businessCategoriesProvider = FutureProvider.autoDispose<List<BusinessCategory>>(
  (ref) => ref.watch(registrationRepositoryProvider).categories(),
);

final registeredSessionProvider = StateProvider.autoDispose.family<TokenPair?, String>((ref, onboardingToken) => null);

final documentPickerProvider = Provider<DocumentPathPicker>((ref) => const DocumentPathPicker());

final deviceLocationProvider = Provider<LocationService>((ref) => GeolocatorLocationService());
