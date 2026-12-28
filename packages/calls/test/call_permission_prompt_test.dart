import 'package:amansi_calls/amansi_calls.dart';
import 'package:amansi_calls/testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    FakeFullScreenCallAccess access, {
    bool available = true,
    FakeMicrophoneAccess? microphone,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: callTestOverrides(
          api: FakeCallApi()..available = available,
          fullScreen: access,
          microphone: microphone,
        ),
        child: const MaterialApp(home: CallPermissionPrompt(child: Text('home'))),
      ),
    );
    await ProviderScope.containerOf(
      tester.element(find.text('home')),
    ).read(callAvailabilityProvider.notifier).refresh();
    await tester.pumpAndSettle();
  }

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('the locked-screen permission is explained once', (tester) async {
    final access = FakeFullScreenCallAccess()..missing = true;
    await pump(tester, access);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(access.requests, 1);
    await tester.pumpWidget(const SizedBox());
    await pump(tester, access);
    expect(find.text('Settings'), findsNothing);
  });

  testWidgets('the microphone is asked for once, before the first call can arrive', (tester) async {
    final microphone = FakeMicrophoneAccess();
    await pump(tester, FakeFullScreenCallAccess(), microphone: microphone);
    await tester.pumpWidget(const SizedBox());
    await pump(tester, FakeFullScreenCallAccess(), microphone: microphone);
    expect(microphone.requests, 1);
  });

  testWidgets('nothing is asked while calls are switched off', (tester) async {
    final microphone = FakeMicrophoneAccess();
    await pump(tester, FakeFullScreenCallAccess()..missing = true, available: false, microphone: microphone);
    expect(microphone.requests, 0);
    expect(find.text('Settings'), findsNothing);
  });
}
