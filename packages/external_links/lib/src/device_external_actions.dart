import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import 'contact_uris.dart';
import 'external_actions.dart';
import 'map_destination.dart';
import 'map_uris.dart';
import 'open_external_link.dart';

class DeviceExternalActions implements ExternalActions {
  const DeviceExternalActions(this._platform);

  final TargetPlatform _platform;

  @override
  Future<bool> call(String phoneNumber) => openExternalLink(phoneUri(phoneNumber));

  @override
  Future<bool> openDirections(MapDestination destination) => openExternalLink(directionsUri(_platform, destination));

  @override
  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<bool> openLink(Uri uri) => openExternalLink(uri);
}
