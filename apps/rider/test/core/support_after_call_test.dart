import 'package:amansi_calls/amansi_calls.dart';
import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_chat/testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/app/rider_shell.dart';
import 'package:rider_app/core/calls/rider_call_overrides.dart';

import '../support/rider_test_app.dart';

void main() {
  Future<void> askForSupport(WidgetTester tester, RiderTestApp app) async {
    await app.pump(
      tester,
      const RiderShell(),
      extraOverrides: [riderCallOverrides().last],
      preferences: {CallPermissionPrompt.microphoneKey: true},
    );
    ProviderScope.containerOf(tester.element(find.byType(RiderShell))).read(callHelpProvider)!();
    for (var step = 0; step < 6; step++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('the support chat opens above the app', (tester) async {
    final app = RiderTestApp();
    app.chatApi.list = [chatConversation(id: 'support', isSupport: true)];
    app.chatApi.detail = chatConversation(id: 'support', isSupport: true);
    await askForSupport(tester, app);
    expect(find.byType(ChatConversationScreen), findsOneWidget);
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('a support chat that cannot open is explained on ${platform.name}', (tester) async {
      await askForSupport(tester, RiderTestApp(platform: platform));
      expect(find.text("Cette conversation n'est pas disponible pour le moment."), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    });
  }
}
