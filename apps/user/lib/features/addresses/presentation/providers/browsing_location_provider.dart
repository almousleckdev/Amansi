import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/address_dto.dart';
import '../../data/browsing_location.dart';
import '../../data/browsing_source.dart';
import '../../data/lat_lng.dart';
import '../../data/location_unavailable.dart';
import 'chosen_address_provider.dart';
import 'current_device_location_provider.dart';
import 'selected_address_provider.dart';

const _atAddressMeters = 500.0;

LatLng _positionOf(AddressDto address) => LatLng(latitude: address.latitude, longitude: address.longitude);

Future<AddressDto?> _chosenAddress(Ref ref) async {
  try {
    return await ref.watch(chosenAddressProvider.future);
  } catch (_) {
    return null;
  }
}

final browsingLocationProvider = FutureProvider.autoDispose<BrowsingLocation>((ref) async {
  final chosen = await _chosenAddress(ref);
  if (chosen != null) {
    return BrowsingLocation(position: _positionOf(chosen), source: BrowsingSource.savedAddress);
  }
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
  final saved = _positionOf(address);
  if (device == null || device.metersTo(saved) <= _atAddressMeters) {
    return BrowsingLocation(position: saved, source: BrowsingSource.savedAddress);
  }
  return BrowsingLocation(position: device, source: BrowsingSource.device);
});
