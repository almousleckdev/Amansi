import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../location/geo_position.dart';
import '../location/location_permission_status.dart';
import 'location_service_provider.dart';

final currentDeviceLocationProvider = FutureProvider.autoDispose<GeoPosition?>((ref) async {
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
