import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class MapDestination {
  const MapDestination({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  String get coordinates => '$latitude,$longitude';
}

Uri directionsUri(TargetPlatform platform, MapDestination destination) => switch (platform) {
      TargetPlatform.iOS || TargetPlatform.macOS => Uri.https('maps.apple.com', '/', {
          'daddr': destination.coordinates,
          'dirflg': 'd',
        }),
      _ => Uri.https('www.google.com', '/maps/dir/', {'api': '1', 'destination': destination.coordinates}),
    };

Uri placeUri(MapDestination destination) =>
    Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': destination.coordinates});

Uri phoneUri(String phoneNumber) => Uri(scheme: 'tel', path: phoneNumber);

abstract interface class ExternalActions {
  Future<bool> call(String phoneNumber);

  Future<bool> openDirections(MapDestination destination);

  Future<void> share(String text);
}

class DeviceExternalActions implements ExternalActions {
  const DeviceExternalActions(this._platform);

  final TargetPlatform _platform;

  @override
  Future<bool> call(String phoneNumber) => _open(phoneUri(phoneNumber));

  @override
  Future<bool> openDirections(MapDestination destination) => _open(directionsUri(_platform, destination));

  @override
  Future<void> share(String text) async {
    await SharePlus.instance.share(ShareParams(text: text));
  }

  Future<bool> _open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Object {
      return false;
    }
  }
}
