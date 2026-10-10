import 'package:flutter/foundation.dart';
import 'package:gal/gal.dart';
import 'package:geolocator/geolocator.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'map_destination.dart';
import 'external_actions.dart';

class DeviceExternalActions implements ExternalActions {
  const DeviceExternalActions(this._platform);

  final TargetPlatform _platform;

  @override
  Future<bool> call(String phoneNumber) => _open(phoneUri(phoneNumber));

  @override
  Future<bool> sendSms(String phoneNumber) => _open(smsUri(phoneNumber));

  @override
  Future<bool> openDirections(MapDestination destination) => _open(directionsUri(_platform, destination));

  @override
  Future<void> share(String text) async {
    await SharePlus.instance.share(ShareParams(text: text));
  }

  @override
  Future<void> shareImage({required Uint8List bytes, required String fileName, required String text}) async {
    await SharePlus.instance.share(
      ShareParams(
        text: text,
        files: [XFile.fromData(bytes, mimeType: 'image/png', name: fileName)],
        fileNameOverrides: [fileName],
      ),
    );
  }

  @override
  Future<bool> openLink(Uri uri) => _open(uri);

  @override
  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<bool> saveImage({required Uint8List bytes, required String fileName}) async {
    try {
      await Gal.putImageBytes(bytes, name: fileName);
      return true;
    } on Object {
      return false;
    }
  }

  Future<bool> _open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Object {
      return false;
    }
  }
}
