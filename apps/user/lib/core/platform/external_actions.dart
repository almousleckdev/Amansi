import 'package:flutter/foundation.dart';
import 'map_destination.dart';

abstract interface class ExternalActions {
  Future<bool> call(String phoneNumber);

  Future<bool> sendSms(String phoneNumber);

  Future<bool> openDirections(MapDestination destination);

  Future<void> share(String text);

  Future<void> shareImage({required Uint8List bytes, required String fileName, required String text});

  Future<bool> saveImage({required Uint8List bytes, required String fileName});

  Future<bool> openAppSettings();

  Future<bool> openLink(Uri uri);
}

Uri directionsUri(TargetPlatform platform, MapDestination destination) => switch (platform) {
  TargetPlatform.iOS ||
  TargetPlatform.macOS => Uri.https('maps.apple.com', '/', {'daddr': destination.coordinates, 'dirflg': 'd'}),
  _ => Uri.https('www.google.com', '/maps/dir/', {'api': '1', 'destination': destination.coordinates}),
};

Uri placeUri(MapDestination destination) =>
    Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': destination.coordinates});

Uri phoneUri(String phoneNumber) => Uri(scheme: 'tel', path: phoneNumber);

Uri smsUri(String phoneNumber) => Uri(scheme: 'sms', path: phoneNumber);
