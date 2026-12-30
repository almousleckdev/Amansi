import 'package:amansi_location_picker/amansi_location_picker.dart';

class FixedAppIdentityHeaders implements AppIdentityHeaders {
  const FixedAppIdentityHeaders([
    this.headers = const {'X-Android-Package': 'com.amansi.user', 'X-Android-Cert': 'AB12'},
  ]);

  final Map<String, String> headers;

  @override
  Future<Map<String, String>> load() async => headers;
}
