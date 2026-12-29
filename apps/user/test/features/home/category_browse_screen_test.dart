import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/config/env_config.dart';
import 'package:user_app/core/providers/env_config_provider.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/addresses/presentation/providers/chosen_address_provider.dart';
import 'package:user_app/features/home/data/category_dto.dart';
import 'package:user_app/features/home/data/storefront_location_dto.dart';
import 'package:user_app/features/home/presentation/screens/category_browse_screen.dart';
import 'package:user_app/features/home/presentation/screens/home_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../addresses/support/fakes.dart';
import '../cart/support/fakes.dart';
import '../notifications/support/fake_notifications_repository.dart';
import '../promotions/support/fake_promotions_repository.dart';
import 'support/fakes.dart';

const _food = CategoryDto(id: 'food', name: 'Food & Dining', slug: 'food-and-dining');
const _pizza = CategoryDto(id: 'pizza', name: 'Pizza', slug: 'pizza');
const _burgers = CategoryDto(id: 'burgers', name: 'Burgers', slug: 'burgers');

StorefrontLocationDto _location(String id, String name) => StorefrontLocationDto(
  businessId: 'business-1',
  id: id,
  name: 'Main',
  address: 'ACI 2000',
  latitude: 12.6392,
  longitude: -8.0029,
  phoneNumber: '+22370000000',
  businessDisplayName: name,
  availability: 'OPEN',
  canOrder: true,
);

Widget _harness({
  required Widget home,
  required FakeCategoryRepository categories,
  required FakeStorefrontRepository storefront,
}) {
  return ProviderScope(
    overrides: [
      envConfigProvider.overrideWithValue(
        const EnvConfig(apiBaseUrl: 'http://localhost:8080', environment: 'test', placesApiKey: 'test-key'),
      ),
      addressRepositoryProvider.overrideWithValue(FakeAddressRepository()),
      selectedAddressStoreProvider.overrideWithValue(FakeSelectedAddressStore()),
      locationServiceProvider.overrideWithValue(FakeLocationService()),
      categoryRepositoryProvider.overrideWithValue(categories),
      storefrontRepositoryProvider.overrideWithValue(storefront),
      cartRepositoryProvider.overrideWithValue(FakeCartRepository()),
      promotionsRepositoryProvider.overrideWithValue(FakePromotionsRepository()),
      notificationsRepositoryProvider.overrideWithValue(FakeNotificationsRepository()..unread = 0),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
}

void main() {
  late FakeCategoryRepository categories;
  late FakeStorefrontRepository storefront;

  setUp(() {
    categories = FakeCategoryRepository()
      ..categories = [_food]
      ..childrenByParent = {
        'food': [_pizza, _burgers],
      };
    storefront = FakeStorefrontRepository()
      ..locationsByCategory = {
        'food': [_location('l1', 'Chez Pizza'), _location('l2', 'Chez Burger')],
        'pizza': [_location('l1', 'Chez Pizza')],
      };
  });

  testWidgets('lists the restaurants of the whole category and its subcategories as chips', (tester) async {
    await tester.pumpWidget(
      _harness(
        home: const CategoryBrowseScreen(category: _food),
        categories: categories,
        storefront: storefront,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Food & Dining'), findsOneWidget);
    expect(find.text('Pizza'), findsOneWidget);
    expect(find.text('Burgers'), findsOneWidget);
    expect(find.text('Chez Pizza'), findsOneWidget);
    expect(find.text('Chez Burger'), findsOneWidget);
    expect(storefront.categoryIdsRequested.last, 'food');
  });

  testWidgets('choosing a subcategory narrows the restaurants to that subcategory', (tester) async {
    await tester.pumpWidget(
      _harness(
        home: const CategoryBrowseScreen(category: _food),
        categories: categories,
        storefront: storefront,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(AmansiFilterChip, 'Pizza'));
    await tester.pumpAndSettle();

    expect(storefront.categoryIdsRequested.last, 'pizza');
    expect(find.text('Chez Pizza'), findsOneWidget);
    expect(find.text('Chez Burger'), findsNothing);
  });

  testWidgets('choosing All goes back to the whole category', (tester) async {
    await tester.pumpWidget(
      _harness(
        home: const CategoryBrowseScreen(category: _food),
        categories: categories,
        storefront: storefront,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AmansiFilterChip, 'Pizza'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(AmansiFilterChip, 'All'));
    await tester.pumpAndSettle();

    expect(storefront.categoryIdsRequested.last, 'food');
    expect(find.text('Chez Burger'), findsOneWidget);
  });

  testWidgets('says so when no restaurant is in the chosen category yet', (tester) async {
    await tester.pumpWidget(
      _harness(
        home: const CategoryBrowseScreen(category: _food),
        categories: categories,
        storefront: storefront,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(AmansiFilterChip, 'Burgers'));
    await tester.pumpAndSettle();

    expect(find.text('No restaurants in this category yet'), findsOneWidget);
  });

  testWidgets('tapping a category on the home screen opens its restaurants', (tester) async {
    storefront.locations = [_location('loc-9', 'Le Baobab')];
    await tester.pumpWidget(_harness(home: const HomeScreen(), categories: categories, storefront: storefront));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Food & Dining'));
    await tester.pumpAndSettle();

    expect(find.byType(CategoryBrowseScreen), findsOneWidget);
    expect(find.text('Chez Pizza'), findsOneWidget);
  });
}
