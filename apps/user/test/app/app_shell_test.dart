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
import '../features/home/support/fakes.dart';
import '../features/profile/support/fakes.dart';

Widget _harness({FakeCartRepository? cart}) {
  return ProviderScope(
    overrides: [
      envConfigProvider.overrideWithValue(
        const EnvConfig(apiBaseUrl: 'http://localhost:8080', environment: 'test', placesApiKey: 'test-key'),
      ),
      addressRepositoryProvider.overrideWithValue(FakeAddressRepository()),
      selectedAddressStoreProvider.overrideWithValue(FakeSelectedAddressStore()),
      categoryRepositoryProvider.overrideWithValue(FakeCategoryRepository()),
      storefrontRepositoryProvider.overrideWithValue(FakeStorefrontRepository()),
      customerProfileRepositoryProvider.overrideWithValue(FakeCustomerProfileRepository()),
      cartRepositoryProvider.overrideWithValue(cart ?? FakeCartRepository()),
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
}
