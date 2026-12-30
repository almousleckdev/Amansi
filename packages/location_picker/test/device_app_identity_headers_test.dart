import 'package:amansi_location_picker/amansi_location_picker.dart';
import 'package:amansi_location_picker/src/android_signing_certificate.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('asks Android for the fingerprint the app is signed with', () async {
    const channel = MethodChannel('amansi/app_signature');
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async => call.method == 'sha1' ? 'AB12' : null);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    expect(await const AndroidSigningCertificate().sha1(), 'AB12');
    expect(DeviceAppIdentityHeaders(), isA<AppIdentityHeaders>());
  });
}
