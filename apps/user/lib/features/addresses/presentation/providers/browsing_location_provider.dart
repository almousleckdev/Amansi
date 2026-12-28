import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/address_dto.dart';
import '../../data/browsing_location.dart';
import '../../data/browsing_source.dart';
import '../../data/lat_lng.dart';
import '../../data/location_unavailable.dart';
import 'current_device_location_provider.dart';
import 'selected_address_provider.dart';

const _atAddressMeters = 500.0;

final browsingLocationProvider = FutureProvider.autoDispose<BrowsingLocation>((ref) async {
  final LatLng? device;
  try {
    device = await ref.watch(currentDeviceLocationProvider.future);
  } on LocationUnavailable {
    return const BrowsingLocation(position: null, source: BrowsingSource.searching);
  }
  final AddressDto? address;
  try {
    address = await ref.watch(selectedAddressProvider.future);
  } catch (_) {
    if (device == null) rethrow;
    return BrowsingLocation(position: device, source: BrowsingSource.device);
  }
  if (address == null) {
    return BrowsingLocation(position: device, source: device == null ? BrowsingSource.none : BrowsingSource.device);
  }
  final saved = LatLng(latitude: address.latitude, longitude: address.longitude);
  if (device == null || device.metersTo(saved) <= _atAddressMeters) {
    return BrowsingLocation(position: saved, source: BrowsingSource.savedAddress);
  }
  return BrowsingLocation(position: device, source: BrowsingSource.device);
});
