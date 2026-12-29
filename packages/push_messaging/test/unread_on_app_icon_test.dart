import 'package:amansi_push/amansi_push.dart';
import 'package:amansi_push/testing.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<Object?> shown;
  late FakeAlertPresenter alerts;

  setUp(() {
    shown = [];
    alerts = FakeAlertPresenter();
    TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger.setMockMethodCallHandler(AppIcon.channel, (
      call,
    ) async {
      shown.add(call.arguments);
      return null;
    });
  });

  Future<void> pump(WidgetTester tester, int? count) =>
      tester.pumpWidget(UnreadOnAppIcon(count: count, presenter: alerts, child: const SizedBox()));

  testWidgets('an iPhone shows each new unread number, and none when all is read', (tester) async {
    await pump(tester, null);
    expect(shown, isEmpty);
    await pump(tester, 3);
    await pump(tester, 3);
    await pump(tester, 0);
    expect(shown, [3, 0]);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('the alerts leave the phone once everything is read, and not before', (tester) async {
    await pump(tester, null);
    await pump(tester, 2);
    await pump(tester, 1);
    expect(alerts.clears, 0);

    await pump(tester, 0);
    expect(alerts.clears, 1);
  }, variant: const TargetPlatformVariant({TargetPlatform.android, TargetPlatform.iOS}));

  testWidgets('leaving the app does not clear an alert that has just arrived', (tester) async {
    await pump(tester, 0);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(alerts.clears, 1);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  });

  testWidgets('Android gets no number from the app', (tester) async {
    await pump(tester, 3);
    expect(shown, isEmpty);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
