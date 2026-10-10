import 'dart:ui' show Size;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/app/rider_shell.dart';
import 'package:rider_app/app/session_gate.dart';
import 'package:rider_app/core/network/auth_token_store.dart';
import 'package:rider_app/core/session/session_controller.dart';
import 'package:rider_app/core/session/session_state.dart';
import 'package:rider_app/features/guest/presentation/guest_home_screen.dart';
import 'package:rider_app/features/guest/presentation/guest_profile_screen.dart';
import 'package:rider_app/features/home/presentation/screens/home_screen.dart';
import 'package:rider_app/features/rider_onboarding/presentation/screens/steps/phone_entry_step.dart';

import '../support/fake_auth_token_store.dart';
import '../support/rider_test_app.dart';

void main() {
  late RiderTestApp app;

  setUp(() => app = RiderTestApp());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('a driver with stored tokens lands in the app', (tester) async {
    await app.pump(tester, const SessionGate(), surface: const Size(3600, 3600));
    await settle(tester);

    expect(find.byType(RiderShell), findsOneWidget);
    expect(find.byType(PhoneEntryStep), findsNothing);
  });

  testWidgets('a visitor without tokens sees the guest home, not the sign-in flow', (tester) async {
    (app.tokenStore as FakeAuthTokenStore).accessToken = null;
    await app.pump(tester, const SessionGate(), surface: const Size(3600, 3600));
    await settle(tester);

    expect(find.byType(RiderShell), findsOneWidget);
    expect(find.byType(GuestHomeScreen), findsOneWidget);
    expect(find.byType(PhoneEntryStep), findsNothing);
    expect(find.byType(HomeScreen), findsNothing);
  });

  testWidgets('the guest home invites the visitor to sign in or apply and opens the sign-in flow', (tester) async {
    (app.tokenStore as FakeAuthTokenStore).accessToken = null;
    await app.pump(tester, const SessionGate(), surface: const Size(3600, 3600));
    await settle(tester);

    await tester.tap(find.text('Se connecter ou postuler'));
    await settle(tester);

    expect(find.byType(PhoneEntryStep), findsOneWidget);
  });

  testWidgets('the guest tabs ask for a sign-in and never call the server', (tester) async {
    (app.tokenStore as FakeAuthTokenStore).accessToken = null;
    await app.pump(tester, const SessionGate(), surface: const Size(3600, 3600));
    await settle(tester);

    await tester.tap(find.text('Commandes'));
    await settle(tester);
    expect(find.text('Vos livraisons apparaîtront ici'), findsOneWidget);

    await tester.tap(find.text('Gains'));
    await settle(tester);
    expect(find.text('Vos gains apparaîtront ici'), findsOneWidget);

    await tester.tap(find.text('Profil'));
    await settle(tester);
    expect(find.byType(GuestProfileScreen), findsOneWidget);
    expect(app.profile.deleteCalls, 0);
  });

  testWidgets('an expired session returns the driver to the guest home', (tester) async {
    await app.pump(tester, const SessionGate(), surface: const Size(3600, 3600));
    await settle(tester);

    ProviderScope.containerOf(tester.element(find.byType(SessionGate))).read(sessionProvider.notifier).expire();
    await settle(tester);

    expect(find.byType(GuestHomeScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
  });

  testWidgets('signing in opens the app', (tester) async {
    (app.tokenStore as FakeAuthTokenStore).accessToken = null;
    await app.pump(tester, const SessionGate(), surface: const Size(3600, 3600));
    await settle(tester);

    ProviderScope.containerOf(tester.element(find.byType(SessionGate))).read(sessionProvider.notifier).signIn();
    await settle(tester);

    expect(find.byType(RiderShell), findsOneWidget);
  });

  test('signing out forgets the tokens', () async {
    final container = app.container();
    expect(await container.read(sessionProvider.future), SessionState.signedIn);

    await container.read(sessionProvider.notifier).signOut();

    expect(container.read(sessionProvider).value, SessionState.signedOut);
    final AuthTokenStore store = app.tokenStore;
    expect(await store.readAccessToken(), isNull);
    expect(await store.readRefreshToken(), isNull);
  });
}
