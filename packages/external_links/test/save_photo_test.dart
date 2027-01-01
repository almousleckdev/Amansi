import 'package:amansi_external_links/amansi_external_links.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const gallery = MethodChannel('gal');

  Future<(bool, List<String>)> save({String? refusal}) async {
    final calls = <String>[];
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(gallery, (call) async {
      calls.add(call.method);
      if (call.method == 'requestAccess') return refusal != 'ACCESS_DENIED';
      if (refusal != null) throw PlatformException(code: refusal);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(gallery, null));
    return (await savePhoto(bytes: Uint8List.fromList([1, 2, 3]), name: 'Table 1'), calls);
  }

  test('the phone is asked first, then the picture is saved', () async {
    final (saved, calls) = await save();
    expect(saved, isTrue);
    expect(calls, ['requestAccess', 'putImageBytes']);
  });

  for (final refusal in ['ACCESS_DENIED', 'NOT_ENOUGH_SPACE']) {
    test('$refusal is reported, not hidden', () async {
      final (saved, _) = await save(refusal: refusal);
      expect(saved, isFalse);
    });
  }
}
