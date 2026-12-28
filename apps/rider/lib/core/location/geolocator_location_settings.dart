import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import 'background_tracking_notice.dart';
import 'tracking_mode.dart';

class GeolocatorLocationSettings {
  const GeolocatorLocationSettings._();

  static const _deliveryInterval = Duration(seconds: 4);
  static const _idleInterval = Duration(seconds: 30);
  static const _idleDistanceFilterMeters = 50;
  static const _currentFixTimeLimit = Duration(seconds: 15);

  static LocationSettings current() =>
      const LocationSettings(accuracy: LocationAccuracy.best, timeLimit: _currentFixTimeLimit);

  static LocationSettings stream({
    required TargetPlatform platform,
    required TrackingMode mode,
    BackgroundTrackingNotice? backgroundNotice,
  }) {
    final idle = mode == TrackingMode.idle;
    final accuracy = idle ? LocationAccuracy.high : LocationAccuracy.best;
    final distanceFilter = idle ? _idleDistanceFilterMeters : 0;
    if (backgroundNotice == null) {
      return LocationSettings(accuracy: accuracy, distanceFilter: distanceFilter);
    }
    return switch (platform) {
      TargetPlatform.android => AndroidSettings(
        accuracy: accuracy,
        distanceFilter: distanceFilter,
        intervalDuration: idle ? _idleInterval : _deliveryInterval,
        foregroundNotificationConfig: ForegroundNotificationConfig(
          notificationTitle: backgroundNotice.title,
          notificationText: backgroundNotice.text,
          notificationChannelName: backgroundNotice.title,
          enableWakeLock: true,
          setOngoing: true,
        ),
      ),
      TargetPlatform.iOS => AppleSettings(
        accuracy: accuracy,
        distanceFilter: distanceFilter,
        activityType: ActivityType.automotiveNavigation,
        pauseLocationUpdatesAutomatically: false,
        showBackgroundLocationIndicator: true,
        allowBackgroundLocationUpdates: true,
      ),
      _ => LocationSettings(accuracy: accuracy, distanceFilter: distanceFilter),
    };
  }
}
