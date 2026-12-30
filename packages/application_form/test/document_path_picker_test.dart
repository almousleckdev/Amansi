import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const channel = MethodChannel('plugins.flutter.io/image_picker');
  late List<String> calls;

  setUp(() {
    calls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return switch (call.method) {
        'pickMultiImage' => ['/1.jpg', '/2.jpg', '/3.jpg', '/4.jpg'],
        _ => '/one.jpg',
      };
    });
  });

  Future<List<String>> pick(WidgetTester tester, {required int limit, required String source}) async {
    var picked = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => picked = await const DocumentPathPicker().pickPhotos(context, limit: limit),
            child: const Text('Ouvrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining(source));
    await tester.pumpAndSettle();
    return picked;
  }

  testWidgets('the gallery gives several photos, never more than the limit', (tester) async {
    expect(await pick(tester, limit: 3, source: 'gallery'), ['/1.jpg', '/2.jpg', '/3.jpg']);
    expect(calls, ['pickMultiImage']);
  });

  testWidgets('one photo is asked for when only one is left, and from the camera', (tester) async {
    expect(await pick(tester, limit: 1, source: 'gallery'), ['/one.jpg']);
    expect(await pick(tester, limit: 6, source: 'photo'), ['/one.jpg']);
    expect(calls, ['pickImage', 'pickImage']);
  });
}
