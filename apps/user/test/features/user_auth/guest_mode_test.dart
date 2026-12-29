import 'package:amansi_network/testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/addresses/presentation/providers/address_list_provider.dart';
import 'package:user_app/features/cart/presentation/providers/cart_provider.dart';
import 'package:user_app/features/notifications/presentation/providers/unread_count_provider.dart';
import 'package:user_app/features/orders/presentation/providers/active_order_id_provider.dart';
import 'package:user_app/features/orders/presentation/screens/orders_screen.dart';
import 'package:user_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:user_app/features/user_auth/presentation/guest/auth_entry_route.dart';
import 'package:user_app/features/user_auth/presentation/guest/complete_sign_in.dart';
import 'package:user_app/features/user_auth/presentation/guest/require_sign_in.dart';
import 'package:user_app/features/user_auth/presentation/providers/session_provider.dart';
import 'package:user_app/features/user_auth/presentation/screens/phone_entry_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../addresses/support/fakes.dart';
import '../cart/support/fakes.dart';
import '../notifications/support/fake_notifications_repository.dart';
import '../checkout/support/fakes.dart' show FakeOrderRepository;
import 'support/fakes.dart';

Widget _app(Widget home, {required List<Override> overrides}) {
  return ProviderScope(
    overrides: [
      authTokenStoreProvider.overrideWithValue(FakeAuthTokenStore()),
      userAuthRepositoryProvider.overrideWithValue(FakeUserAuthRepository()),
      ...overrides,
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
}

void main() {
  group('a guest never calls the private endpoints', () {
    test('the cart is empty without asking the server', () async {
      final cart = FakeCartRepository()..fetchError = Exception('must not be called');
      final container = ProviderContainer(
        overrides: [isSignedInProvider.overrideWithValue(false), cartRepositoryProvider.overrideWithValue(cart)],
      );
      addTearDown(container.dispose);

      final loaded = await container.read(cartProvider.future);

      expect(loaded.isEmpty, isTrue);
    });

    test('there are no saved addresses, no unread notifications and no active order', () async {
      final addresses = FakeAddressRepository()..listError = Exception('must not be called');
      final notifications = FakeNotificationsRepository();
      final orders = FakeOrderRepository();
      final container = ProviderContainer(
        overrides: [
          isSignedInProvider.overrideWithValue(false),
          addressRepositoryProvider.overrideWithValue(addresses),
          notificationsRepositoryProvider.overrideWithValue(notifications),
          orderRepositoryProvider.overrideWithValue(orders),
        ],
      );
      addTearDown(container.dispose);

      expect(await container.read(addressListProvider.future), isEmpty);
      expect(await container.read(unreadCountProvider.future), 0);
      expect(await container.read(activeOrderIdProvider.future), isNull);
      expect(notifications.unreadCountCalls, 0);
    });

    test('a signed-in customer still loads the unread count', () async {
      final notifications = FakeNotificationsRepository();
      final container = ProviderContainer(
        overrides: [
          isSignedInProvider.overrideWithValue(true),
          notificationsRepositoryProvider.overrideWithValue(notifications),
        ],
      );
      addTearDown(container.dispose);

      expect(await container.read(unreadCountProvider.future), 1);
    });
  });

  group('the guest tabs', () {
    testWidgets('Orders invites the guest to sign in and opens the sign-in screen', (tester) async {
      await tester.pumpWidget(_app(const OrdersScreen(), overrides: [isSignedInProvider.overrideWithValue(false)]));
      await tester.pumpAndSettle();

      expect(find.text('Your orders will appear here'), findsOneWidget);

      await tester.tap(find.text('Sign in or create an account'));
      await tester.pumpAndSettle();

      expect(find.byType(PhoneEntryScreen), findsOneWidget);
    });

    testWidgets('Profile welcomes the guest and offers neither log out nor delete account', (tester) async {
      tester.view.physicalSize = const Size(1200, 3600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(const ProfileScreen(), overrides: [isSignedInProvider.overrideWithValue(false)]));
      await tester.pumpAndSettle();

      expect(find.text('Welcome to Naddina'), findsOneWidget);
      expect(find.text('Log out'), findsNothing);
      expect(find.text('Delete account'), findsNothing);
      expect(find.text('Sign in or create an account'), findsWidgets);
    });

    testWidgets('a guest can change the language but is sent to sign in for notifications', (tester) async {
      tester.view.physicalSize = const Size(1200, 3600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(const ProfileScreen(), overrides: [isSignedInProvider.overrideWithValue(false)]));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Language'));
      await tester.pumpAndSettle();
      expect(find.text('Français'), findsWidgets);
      expect(find.byType(PhoneEntryScreen), findsNothing);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Notifications'));
      await tester.pumpAndSettle();

      expect(find.byType(PhoneEntryScreen), findsOneWidget);
    });

    testWidgets('a guest who taps a saved-data tile on Profile is sent to sign in', (tester) async {
      tester.view.physicalSize = const Size(1200, 3600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(const ProfileScreen(), overrides: [isSignedInProvider.overrideWithValue(false)]));
      await tester.pumpAndSettle();

      await tester.tap(find.text('My addresses'));
      await tester.pumpAndSettle();

      expect(find.byType(PhoneEntryScreen), findsOneWidget);
    });
  });

  group('the sign-in gate', () {
    testWidgets('returns straight away when the customer is signed in', (tester) async {
      bool? result;
      await tester.pumpWidget(
        _app(
          Consumer(
            builder: (context, ref, _) => ElevatedButton(
              onPressed: () async => result = await requireSignIn(context, ref),
              child: const Text('act'),
            ),
          ),
          overrides: [isSignedInProvider.overrideWithValue(true)],
        ),
      );

      await tester.tap(find.text('act'));
      await tester.pumpAndSettle();

      expect(result, isTrue);
      expect(find.byType(PhoneEntryScreen), findsNothing);
    });

    testWidgets('shows the sign-in screen to a guest and reports false when it is closed', (tester) async {
      bool? result;
      await tester.pumpWidget(
        _app(
          Consumer(
            builder: (context, ref, _) => ElevatedButton(
              onPressed: () async => result = await requireSignIn(context, ref),
              child: const Text('act'),
            ),
          ),
          overrides: [isSignedInProvider.overrideWithValue(false)],
        ),
      );

      await tester.tap(find.text('act'));
      await tester.pumpAndSettle();
      expect(find.byType(PhoneEntryScreen), findsOneWidget);

      Navigator.of(tester.element(find.byType(PhoneEntryScreen))).pop();
      await tester.pumpAndSettle();

      expect(result, isFalse);
    });

    testWidgets('completing the sign-in goes back to the screen the guest came from', (tester) async {
      bool? result;
      await tester.pumpWidget(
        _app(
          Consumer(
            builder: (context, ref, _) => ElevatedButton(
              onPressed: () async {
                result = await Navigator.of(context).push<bool>(
                  MaterialPageRoute<bool>(
                    settings: const RouteSettings(name: authEntryRouteName),
                    builder: (_) => Consumer(
                      builder: (context, ref, _) => Scaffold(
                        body: Column(
                          children: [
                            ElevatedButton(
                              onPressed: () => Navigator.of(context).push<void>(
                                MaterialPageRoute<void>(
                                  builder: (_) => Consumer(
                                    builder: (context, ref, _) => ElevatedButton(
                                      onPressed: () => completeSignIn(context, ref),
                                      child: const Text('finish'),
                                    ),
                                  ),
                                ),
                              ),
                              child: const Text('next step'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
              child: const Text('act'),
            ),
          ),
          overrides: [],
        ),
      );

      await tester.tap(find.text('act'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('next step'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('finish'));
      await tester.pumpAndSettle();

      expect(result, isTrue);
      expect(find.text('act'), findsOneWidget);
      expect(find.text('finish'), findsNothing);
    });
  });
}
