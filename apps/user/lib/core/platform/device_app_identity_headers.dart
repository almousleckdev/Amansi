import 'dart:io';

import 'package:amansi_location_picker/amansi_location_picker.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'android_signing_certificate.dart';

class DeviceAppIdentityHeaders implements AppIdentityHeaders {
  DeviceAppIdentityHeaders([this._certificate = const AndroidSigningCertificate()]);

  final AndroidSigningCertificate _certificate;
  Map<String, String>? _cached;

  @override
  Future<Map<String, String>> load() async => _cached ??= await _resolve();

  Future<Map<String, String>> _resolve() async {
    final package = await PackageInfo.fromPlatform();
    if (Platform.isAndroid) {
      final sha1 = await _certificate.sha1();
      return {'X-Android-Package': package.packageName, 'X-Android-Cert': ?sha1};
    }
    if (Platform.isIOS) {
      return {'X-Ios-Bundle-Identifier': package.packageName};
    }
    return const {};
  }
}
