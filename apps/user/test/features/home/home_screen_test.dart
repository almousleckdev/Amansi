import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/config/env_config.dart';
import 'package:user_app/core/providers/env_config_provider.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/core/widgets/error_retry_view.dart';
import 'package:user_app/features/addresses/presentation/providers/selected_address_provider.dart';
import 'package:user_app/features/home/data/category_dto.dart';
import 'package:user_app/features/home/data/storefront_location_dto.dart';
import 'package:user_app/features/home/presentation/screens/home_screen.dart';
import 'package:user_app/features/restaurant/presentation/screens/restaurant_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../addresses/support/fakes.dart';
import '../cart/support/fakes.dart';
import '../restaurant/support/fakes.dart';
import 'support/fakes.dart';

Widget _harness({
  List<CategoryDto> categories = const [],
  List<StorefrontLocationDto> restaurants = const [],
  FakeAddressRepository? addressRepository,
  FakeCategoryRepository? categoryRepository,
  FakeStorefrontRepository? storefrontRepository,
}) {
  final categoryRepo = categoryRepository ?? (FakeCategoryRepository()..categories = categories);
  final storefrontRepo = storefrontRepository ?? (FakeStorefrontRepository()..locations = restaurants);
  return ProviderScope(
    overrides: [
      envConfigProvider.overrideWithValue(
        const EnvConfig(apiBaseUrl: 'http://localhost:8080', environment: 'test', placesApiKey: 'test-key'),
      ),
      addressRepositoryProvider.overrideWithValue(addressRepository ?? FakeAddressRepository()),
      selectedAddressStoreProvider.overrideWithValue(FakeSelectedAddressStore()),
      categoryRepositoryProvider.overrideWithValue(categoryRepo),
      storefrontRepositoryProvider.overrideWithValue(storefrontRepo),
      cartRepositoryProvider.overrideWithValue(FakeCartRepository()),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const HomeScreen(),
    ),
  );
}

void main() {
  testWidgets('shows the selected address landmark in the header', (tester) async {
    final addressRepository = FakeAddressRepository()
      ..addresses = [buildAddress(landmark: 'ACI 2000', isDefault: true)];
    await tester.pumpWidget(_harness(addressRepository: addressRepository));
    await tester.pumpAndSettle();

    expect(find.text('ACI 2000'), findsOneWidget);
  });

  testWidgets('shows a fallback header when there is no saved address yet', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
    expect(find.text(l10n.noSavedAddressesYet), findsOneWidget);
  });

  testWidgets('renders each category with its icon', (tester) async {
    await tester.pumpWidget(
      _harness(categories: const [CategoryDto(id: 'c1', name: 'Desserts')]),
    );
    await tester.pumpAndSettle();

    expect(find.text('Desserts'), findsOneWidget);
    expect(find.byIcon(Icons.icecream_outlined), findsOneWidget);
  });

  testWidgets('shows an empty-categories message when none exist', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
    expect(find.text(l10n.allCategoriesEmptyMessage), findsOneWidget);
  });

  testWidgets('renders nearby restaurants from the storefront provider', (tester) async {
    await tester.pumpWidget(
      _harness(
        restaurants: const [
          StorefrontLocationDto(
            id: 'loc-1',
            name: 'Main branch',
            address: 'ACI 2000',
            latitude: 12.6392,
            longitude: -8.0029,
            phoneNumber: '+22370000000',
            businessDisplayName: 'Chez Fatou',
            availability: 'OPEN',
            distanceMeters: 1200,
            canOrder: true,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chez Fatou'), findsOneWidget);
  });

  testWidgets('shows a localized reason, never the raw backend enum code, for a closed restaurant', (tester) async {
    await tester.pumpWidget(
      _harness(
        restaurants: const [
          StorefrontLocationDto(
            id: 'loc-1',
            name: 'Main branch',
            address: 'ACI 2000',
            latitude: 12.6392,
            longitude: -8.0029,
            phoneNumber: '+22370000000',
            businessDisplayName: 'Far Kitchen',
            availability: 'OPEN',
            canOrder: false,
            cannotOrderReason: 'OUTSIDE_DELIVERY_AREA',
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
    expect(find.text(l10n.reasonOutsideDeliveryAreaMessage), findsOneWidget);
    expect(find.text('OUTSIDE_DELIVERY_AREA'), findsNothing);
  });

  testWidgets('shows an empty-restaurants message when none are nearby', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
    expect(find.text(l10n.noNearbyRestaurantsMessage), findsOneWidget);
  });

  testWidgets('shows a retry button when categories fail to load', (tester) async {
    final categoryRepo = FakeCategoryRepository()..listError = Exception('boom');
    await tester.pumpWidget(_harness(categoryRepository: categoryRepo));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
    expect(find.byType(ErrorRetryView), findsOneWidget);

    categoryRepo.listError = null;
    categoryRepo.categories = [const CategoryDto(id: 'c1', name: 'Desserts')];
    await tester.tap(find.text(l10n.tryAgainAction));
    await tester.pumpAndSettle();

    expect(find.text('Desserts'), findsOneWidget);
  });

  testWidgets('shows a retry button when nearby restaurants fail to load', (tester) async {
    final storefrontRepo = FakeStorefrontRepository()..listError = Exception('boom');
    await tester.pumpWidget(_harness(storefrontRepository: storefrontRepo));
    await tester.pumpAndSettle();

    expect(find.byType(ErrorRetryView), findsOneWidget);

    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
    storefrontRepo.listError = null;
    storefrontRepo.locations = const [
      StorefrontLocationDto(
        id: 'loc-1',
        name: 'Main branch',
        address: 'ACI 2000',
        latitude: 12.6392,
        longitude: -8.0029,
        phoneNumber: '+22370000000',
        businessDisplayName: 'Chez Fatou',
        availability: 'OPEN',
        canOrder: true,
      ),
    ];
    await tester.tap(find.text(l10n.tryAgainAction));
    await tester.pumpAndSettle();

    expect(find.text('Chez Fatou'), findsOneWidget);
  });

  testWidgets('tapping the search bar shows a coming-soon message, not a keyboard', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AmansiTextField), warnIfMissed: false);
    await tester.pump();

    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
    expect(find.text(l10n.searchComingSoonMessage), findsOneWidget);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('tapping an open restaurant opens its page', (tester) async {
    final storefrontRepo = FakeStorefrontRepository()
      ..locations = [buildLocation()]
      ..menu = buildMenu();
    await tester.pumpWidget(_harness(storefrontRepository: storefrontRepo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Chez Fatou'));
    await tester.pumpAndSettle();

    expect(find.byType(RestaurantScreen), findsOneWidget);
    expect(storefrontRepo.lastMenuLocationId, 'loc-1');
    expect(find.text('Cheeseburger'), findsOneWidget);
  });

  testWidgets('a restaurant that cannot take orders still opens so the customer sees why', (tester) async {
    final storefrontRepo = FakeStorefrontRepository()
      ..locations = [buildLocation(canOrder: false, cannotOrderReason: 'LOCATION_CLOSED')]
      ..menu = buildMenu(
        location: buildLocation(canOrder: false, cannotOrderReason: 'LOCATION_CLOSED'),
      );
    await tester.pumpWidget(_harness(storefrontRepository: storefrontRepo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Chez Fatou'));
    await tester.pumpAndSettle();

    expect(find.byType(RestaurantScreen), findsOneWidget);
  });
}
