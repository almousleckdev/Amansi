import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<Object?> shown;

  setUp(() {
    shown = [];
    TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger.setMockMethodCallHandler(AppIcon.channel, (
      call,
    ) async {
      shown.add(call.arguments);
      return null;
    });
  });

  Future<void> pump(WidgetTester tester, int? count) =>
      tester.pumpWidget(UnreadOnAppIcon(count: count, child: const SizedBox()));

  testWidgets('an iPhone shows each new unread number, and none when all is read', (tester) async {
    await pump(tester, null);
    expect(shown, isEmpty);
    await pump(tester, 3);
    await pump(tester, 3);
    await pump(tester, 0);
    expect(shown, [3, 0]);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('Android is left alone', (tester) async {
    await pump(tester, 3);
    expect(shown, isEmpty);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
