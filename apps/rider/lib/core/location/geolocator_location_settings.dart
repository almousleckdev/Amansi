import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import 'background_tracking_notice.dart';

class GeolocatorLocationSettings {
  const GeolocatorLocationSettings._();

  static const _deliveryInterval = Duration(seconds: 4);
  static const _currentFixTimeLimit = Duration(seconds: 15);

  static LocationSettings current() =>
      const LocationSettings(accuracy: LocationAccuracy.best, timeLimit: _currentFixTimeLimit);

  static LocationSettings stream({required TargetPlatform platform, BackgroundTrackingNotice? backgroundNotice}) {
    if (backgroundNotice == null) {
      return const LocationSettings(accuracy: LocationAccuracy.best);
    }
    return switch (platform) {
      TargetPlatform.android => AndroidSettings(
        accuracy: LocationAccuracy.best,
        intervalDuration: _deliveryInterval,
        foregroundNotificationConfig: ForegroundNotificationConfig(
          notificationTitle: backgroundNotice.title,
          notificationText: backgroundNotice.text,
          notificationChannelName: backgroundNotice.title,
          enableWakeLock: true,
          setOngoing: true,
        ),
      ),
      TargetPlatform.iOS => AppleSettings(
        accuracy: LocationAccuracy.best,
        activityType: ActivityType.automotiveNavigation,
        pauseLocationUpdatesAutomatically: false,
        showBackgroundLocationIndicator: true,
        allowBackgroundLocationUpdates: true,
      ),
      _ => const LocationSettings(accuracy: LocationAccuracy.best),
    };
  }
}
