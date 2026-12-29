import 'package:amansi_external_links/amansi_external_links.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import 'external_actions.dart';
import 'external_uris.dart';
import 'map_destination.dart';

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
