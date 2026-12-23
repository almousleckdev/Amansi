import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../data/lat_lng.dart';
import '../../data/location_permission_status.dart';

final currentDeviceLocationProvider = FutureProvider.autoDispose<LatLng?>((ref) async {
  final locationService = ref.watch(locationServiceProvider);
  try {
    if (!await locationService.isLocationServiceEnabled()) return null;
    var permission = await locationService.checkPermission();
    if (permission == LocationPermissionStatus.notRequested || permission == LocationPermissionStatus.denied) {
      permission = await locationService.requestPermission();
    }
    if (permission != LocationPermissionStatus.granted) return null;
    return await locationService.currentPosition();
  } catch (_) {
    return null;
  }
});
