import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import 'external_actions.dart';
import 'external_uris.dart';
import 'map_destination.dart';

class DeviceExternalActions implements ExternalActions {
  const DeviceExternalActions(this._platform);

  final TargetPlatform _platform;

  @override
  Future<bool> call(String phoneNumber) => _open(phoneUri(phoneNumber));

  @override
  Future<bool> openDirections(MapDestination destination) => _open(directionsUri(_platform, destination));

  @override
  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<bool> openLink(Uri uri) => _open(uri);

  Future<bool> _open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Object {
      return false;
    }
  }
}
