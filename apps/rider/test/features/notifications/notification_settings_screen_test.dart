import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/push/push_preference.dart';
import 'package:rider_app/features/notifications/presentation/screens/notification_settings_screen.dart';

import '../../support/rider_test_app.dart';

void main() {
  late RiderTestApp app;

  setUp(() => app = RiderTestApp());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<ProviderContainer> open(WidgetTester tester, {Map<String, Object> saved = const {}}) async {
    await app.pump(tester, const NotificationSettingsScreen(), preferences: saved);
    await settle(tester);
    return ProviderScope.containerOf(tester.element(find.byType(NotificationSettingsScreen)));
  }

  testWidgets('shows push on and allowed by default', (tester) async {
    await open(tester);

    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    expect(find.text('Autorisées sur ce téléphone'), findsOneWidget);
    expect(find.text('Ouvrir les réglages du téléphone'), findsNothing);
  });

  testWidgets('turning the switch off saves the choice and warns about missed deliveries', (tester) async {
    final container = await open(tester);

    await tester.tap(find.byType(Switch));
    await settle(tester);

    expect(await container.read(pushPreferenceProvider.future), isFalse);
    expect(find.textContaining('nouvelles livraisons lorsque l'), findsOneWidget);
  });

  testWidgets('a saved choice to stay silent is shown as off', (tester) async {
    await open(tester, saved: {'amansi.driver.push.enabled': false});

    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
  });

  testWidgets('turning it back on asks the phone for permission', (tester) async {
    final container = await open(tester, saved: {'amansi.driver.push.enabled': false});
    final before = app.pushGateway.permissionRequests;

    await tester.tap(find.byType(Switch));
    await settle(tester);

    expect(await container.read(pushPreferenceProvider.future), isTrue);
    expect(app.pushGateway.permissionRequests, before + 1);
  });

  testWidgets('when the phone blocks notifications it offers the phone settings', (tester) async {
    app.pushGateway.permission = false;
    await open(tester);

    expect(find.text('Bloquées dans les réglages du téléphone'), findsOneWidget);

    await tester.tap(find.text('Ouvrir les réglages du téléphone'));
    await settle(tester);

    expect(app.external.openedAppSettings, 1);
  });

  test('the push status type is shared with the customer app', () {
    expect(PushPermissionStatus.values, hasLength(3));
  });
}
