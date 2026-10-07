import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/app/app_shell.dart';
import 'package:user_app/app/shell_providers.dart';
import 'package:user_app/features/cart/presentation/screens/cart_screen.dart';
import 'package:user_app/features/restaurant/presentation/screens/restaurant_screen.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:user_app/core/config/env_config.dart';
import 'package:user_app/core/providers/env_config_provider.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/addresses/presentation/providers/selected_address_provider.dart';
import 'package:user_app/features/explore/presentation/screens/explore_screen.dart';
import 'package:user_app/features/home/presentation/screens/home_screen.dart';
import 'package:user_app/features/orders/presentation/screens/orders_screen.dart';
import 'package:user_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../features/addresses/support/fakes.dart';
import '../features/cart/support/fakes.dart';
import '../features/checkout/support/fakes.dart';
import '../features/orders/support/order_fakes.dart';
import '../features/home/support/fakes.dart';
import '../features/notifications/support/fake_notifications_repository.dart';
import '../features/promotions/support/fake_promotions_repository.dart';
import '../features/profile/support/fakes.dart';
import '../features/restaurant/support/fakes.dart';

Widget _harness({FakeCartRepository? cart, FakeStorefrontRepository? storefront}) {
  return ProviderScope(
    overrides: [
      envConfigProvider.overrideWithValue(
        const EnvConfig(apiBaseUrl: 'http://localhost:8080', environment: 'test', placesApiKey: 'test-key'),
      ),
      addressRepositoryProvider.overrideWithValue(FakeAddressRepository()),
      selectedAddressStoreProvider.overrideWithValue(FakeSelectedAddressStore()),
      categoryRepositoryProvider.overrideWithValue(FakeCategoryRepository()),
      storefrontRepositoryProvider.overrideWithValue(storefront ?? FakeStorefrontRepository()),
      customerProfileRepositoryProvider.overrideWithValue(FakeCustomerProfileRepository()),
      cartRepositoryProvider.overrideWithValue(cart ?? FakeCartRepository()),
      orderRepositoryProvider.overrideWithValue(FakeOrderRepository()),
      deliveryTrackingRepositoryProvider.overrideWithValue(FakeDeliveryTrackingRepository()),
      promotionsRepositoryProvider.overrideWithValue(FakePromotionsRepository()),
      notificationsRepositoryProvider.overrideWithValue(FakeNotificationsRepository()..unread = 0),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const AppShell(),
    ),
  );
}

void main() {
  testWidgets('starts on the Home tab', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('switches to Explore, Orders, and Profile when their tabs are tapped', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(AppShell)));

    await tester.tap(find.text(l10n.exploreTabLabel));
    await tester.pumpAndSettle();
    expect(find.byType(ExploreScreen), findsOneWidget);

    await tester.tap(find.text(l10n.ordersTabLabel));
    await tester.pumpAndSettle();
    expect(find.byType(OrdersScreen), findsOneWidget);

    await tester.tap(find.text(l10n.profileTabLabel));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
  });

  group('floating cart', () {
    FakeCartRepository filledCart() => FakeCartRepository()..cart = buildCart(lines: [buildLine(id: 'l1', quantity: 2), buildLine(id: 'l2')]);

    testWidgets('is hidden while the cart is empty', (tester) async {
      await tester.pumpWidget(_harness());
      await tester.pumpAndSettle();

      expect(find.byType(AmansiFloatingCartButton), findsNothing);
    });

    testWidgets('floats over Home with the number of items in the cart', (tester) async {
      await tester.pumpWidget(_harness(cart: filledCart()));
      await tester.pumpAndSettle();

      expect(find.byType(AmansiFloatingCartButton), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('floats over Explore too, but not over Orders or Profile', (tester) async {
      await tester.pumpWidget(_harness(cart: filledCart()));
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(tester.element(find.byType(AppShell)));

      await tester.tap(find.text(l10n.exploreTabLabel));
      await tester.pumpAndSettle();
      expect(find.byType(AmansiFloatingCartButton), findsOneWidget);

      await tester.tap(find.text(l10n.ordersTabLabel));
      await tester.pumpAndSettle();
      expect(find.byType(AmansiFloatingCartButton), findsNothing);

      await tester.tap(find.text(l10n.profileTabLabel));
      await tester.pumpAndSettle();
      expect(find.byType(AmansiFloatingCartButton), findsNothing);
    });

    testWidgets('opens the cart', (tester) async {
      await tester.pumpWidget(_harness(cart: filledCart()));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.shopping_cart_outlined));
      await tester.pumpAndSettle();

      expect(find.byType(CartScreen), findsOneWidget);
      expect(find.byType(RestaurantScreen), findsNothing);
    });
  });

  testWidgets('a request from Home switches to the Explore tab', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(tester.element(find.byType(AppShell)));

    container.read(shellTabProvider.notifier).state = ShellTab.explore;
    await tester.pumpAndSettle();

    expect(find.byType(ExploreScreen), findsOneWidget);
  });

  testWidgets('asks for the restaurants again every minute so a card never keeps a stale Closed', (tester) async {
    final storefront = FakeStorefrontRepository();
    await tester.pumpWidget(_harness(storefront: storefront));
    await tester.pumpAndSettle();
    expect(storefront.listCalls, 1);

    await tester.pump(const Duration(seconds: 59));
    expect(storefront.listCalls, 1);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(storefront.listCalls, 2);
  });

  testWidgets('shows the restaurant as open once the refresh says it opened', (tester) async {
    final storefront = FakeStorefrontRepository()
      ..locations = [buildLocation(availability: 'CLOSED', canOrder: false, cannotOrderReason: 'LOCATION_CLOSED')];
    await tester.pumpWidget(_harness(storefront: storefront));
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(tester.element(find.byType(AppShell)));
    expect(find.text(l10n.openStatusLabel), findsNothing);

    storefront.locations = [buildLocation()];
    await tester.pump(const Duration(minutes: 1, seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text(l10n.openStatusLabel), findsWidgets);
  });

  testWidgets('keeps the cards on screen while the refresh is running', (tester) async {
    final storefront = FakeStorefrontRepository()..locations = [buildLocation()];
    await tester.pumpWidget(_harness(storefront: storefront));
    await tester.pumpAndSettle();

    await tester.pump(const Duration(minutes: 1, seconds: 1));

    expect(find.byType(ShimmerCard), findsNothing);
    expect(find.text('Chez Fatou'), findsWidgets);
  });

  testWidgets('asks again when the app comes back to the foreground', (tester) async {
    final storefront = FakeStorefrontRepository();
    await tester.pumpWidget(_harness(storefront: storefront));
    await tester.pumpAndSettle();

    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();

    expect(storefront.listCalls, 2);
  });

  testWidgets('asks again when the customer comes back to the Home tab', (tester) async {
    final storefront = FakeStorefrontRepository();
    await tester.pumpWidget(_harness(storefront: storefront));
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(tester.element(find.byType(AppShell)));

    await tester.tap(find.text(l10n.ordersTabLabel));
    await tester.pumpAndSettle();
    expect(storefront.listCalls, 1);
    await tester.tap(find.text(l10n.homeTabLabel));
    await tester.pumpAndSettle();

    expect(storefront.listCalls, 2);
  });

  testWidgets('stops refreshing when the shell is gone', (tester) async {
    final storefront = FakeStorefrontRepository();
    await tester.pumpWidget(_harness(storefront: storefront));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 3));

    expect(storefront.listCalls, 1);
  });
}
