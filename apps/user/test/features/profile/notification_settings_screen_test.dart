import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:amansi_push/testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_app/core/providers/external_actions_provider.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/core/push/push_preference.dart';
import 'package:user_app/features/booking/presentation/widgets/booking_reminders_card.dart';
import 'package:user_app/features/profile/presentation/screens/notification_settings_screen.dart';
import 'package:user_app/features/user_auth/presentation/providers/session_provider.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../../core/platform/support/fake_external_actions.dart';
import '../booking/support/fakes.dart';

class _Setup {
  _Setup({bool permission = true}) : gateway = FakePushGateway()..permission = permission;

  final FakePushGateway gateway;
  final FakeBookingRepository bookings = FakeBookingRepository();
  final FakeExternalActions actions = FakeExternalActions();
}

Future<ProviderContainer> _open(
  WidgetTester tester,
  _Setup setup, {
  Map<String, Object> saved = const {},
  bool signedIn = false,
}) async {
  SharedPreferences.setMockInitialValues(saved);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        pushGatewayProvider.overrideWithValue(setup.gateway),
        isSignedInProvider.overrideWithValue(signedIn),
        bookingRepositoryProvider.overrideWithValue(setup.bookings),
        externalActionsProvider.overrideWithValue(setup.actions),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const NotificationSettingsScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(NotificationSettingsScreen)));
}

void main() {
  Finder reminders() => find.descendant(of: find.byType(BookingRemindersCard), matching: find.byType(Switch));

  testWidgets('booking reminders are switched off alone', (tester) async {
    final setup = _Setup();
    final container = await _open(tester, setup, signedIn: true);
    expect(tester.widget<Switch>(reminders()).value, isTrue);

    await tester.tap(reminders());
    await tester.pumpAndSettle();

    expect(setup.bookings.reminders, isFalse);
    expect(tester.widget<Switch>(reminders()).value, isFalse);
    expect(await container.read(pushPreferenceProvider.future), isTrue);
  });

  testWidgets('a change the server did not save is put back', (tester) async {
    final setup = _Setup()..bookings.remindersError = const ApiException(kind: ApiErrorKind.network);
    await _open(tester, setup, signedIn: true);

    await tester.tap(reminders());
    await tester.pumpAndSettle();

    expect(tester.widget<Switch>(reminders()).value, isTrue);
  });

  testWidgets('somebody who is not signed in has no booking reminders to change', (tester) async {
    await _open(tester, _Setup());

    expect(find.byType(BookingRemindersCard), findsNothing);
  });

  testWidgets('shows push on and allowed by default', (tester) async {
    await _open(tester, _Setup());

    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    expect(find.text('Allowed on this phone'), findsOneWidget);
    expect(find.text('Open phone settings'), findsNothing);
  });

  testWidgets('turning the switch off saves the choice', (tester) async {
    final container = await _open(tester, _Setup());

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(await container.read(pushPreferenceProvider.future), isFalse);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
  });

  testWidgets('a saved choice to stay silent is shown as off', (tester) async {
    await _open(tester, _Setup(), saved: {'amansi.push.enabled': false});

    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
  });

  testWidgets('turning it back on asks the phone for permission', (tester) async {
    final setup = _Setup();
    final container = await _open(tester, setup, saved: {'amansi.push.enabled': false});
    final before = setup.gateway.permissionRequests;

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(await container.read(pushPreferenceProvider.future), isTrue);
    expect(setup.gateway.permissionRequests, before + 1);
  });

  testWidgets('turning it off does not ask the phone for anything', (tester) async {
    final setup = _Setup();
    await _open(tester, setup);
    final before = setup.gateway.permissionRequests;

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(setup.gateway.permissionRequests, before);
  });

  testWidgets('when the phone blocks notifications it says so and offers the phone settings', (tester) async {
    final setup = _Setup(permission: false);
    await _open(tester, setup);

    expect(find.text('Blocked in your phone settings'), findsOneWidget);
    expect(find.textContaining('Turn them on in the phone settings'), findsOneWidget);

    await tester.tap(find.text('Open phone settings'));
    await tester.pump();

    expect(setup.actions.openedAppSettings, 1);
  });
}
