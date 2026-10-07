import 'package:flutter/foundation.dart';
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

  Future<bool> _open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Object {
      return false;
    }
  }
}
