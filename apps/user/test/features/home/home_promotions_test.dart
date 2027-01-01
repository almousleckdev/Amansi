import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_location_picker/amansi_location_picker.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/app/shell_providers.dart';
import 'package:user_app/core/config/env_config.dart';
import 'package:user_app/core/providers/env_config_provider.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/addresses/presentation/providers/chosen_address_provider.dart';
import 'package:user_app/features/home/data/category_dto.dart';
import 'package:user_app/features/home/presentation/screens/home_screen.dart';
import 'package:user_app/features/promotions/data/campaign_dto.dart';
import 'package:user_app/features/promotions/data/location_offers_dto.dart';
import 'package:user_app/features/promotions/data/nearby_promotions_dto.dart';
import 'package:user_app/features/promotions/data/new_restaurant_dto.dart';
import 'package:user_app/features/promotions/data/new_restaurant_reason.dart';
import 'package:user_app/features/promotions/data/promoted_menu_dto.dart';
import 'package:user_app/features/promotions/data/promoted_restaurant_dto.dart';
import 'package:user_app/features/promotions/presentation/widgets/campaign_banner.dart';
import 'package:user_app/features/promotions/presentation/widgets/nearby_promotions_section.dart';
import 'package:user_app/features/promotions/presentation/widgets/new_restaurants_row.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../addresses/support/fakes.dart';
import '../cart/support/fakes.dart';
import '../notifications/support/fake_notifications_repository.dart';
import '../promotions/support/fake_promotions_repository.dart';
import '../restaurant/support/fakes.dart';
import 'support/fakes.dart';

final _now = DateTime.utc(2027, 1, 1, 12);

final _newRestaurant = NewRestaurantDto(
  location: buildLocation(id: 'new', distanceMeters: 1400, newSince: DateTime.utc(2026, 12, 27)),
  category: 'Malien',
  reason: NewRestaurantReason.likedCategory,
);

final _campaign = CampaignDto(
  id: 'c-1',
  headline: 'Bonne année 2027',
  until: DateTime.utc(2027, 1, 4),
  restaurantCount: 28,
  dishes: [buildPromotedDish()],
  wholeMenus: const [
    PromotedMenuDto(
      restaurant: PromotedRestaurantDto(locationId: 'loc-2', name: 'Le Fleuve'),
      kind: DiscountKind.percentage,
      value: 1000,
    ),
  ],
);

final _promotions = NearbyPromotionsDto(
  nearby: [
    buildPromotedDish(),
    buildPromotedDish(id: 'dish-2', name: 'Pizza reine', price: 6000, promotedPrice: 4200, restaurant: 'Pizza Express'),
  ],
  lowPrices: [
    buildPromotedDish(id: 'dish-3', name: 'Riz au gras', price: 2000, promotedPrice: 1500, restaurant: 'Le Fleuve'),
  ],
  lowPriceLimit: const MoneyDto(amountMinorUnits: 2500, currency: 'XOF'),
);

Future<ProviderContainer> _pump(
  WidgetTester tester,
  FakePromotionsRepository promotions, {
  Size size = const Size(390, 1900),
  double textScale = 1,
  Widget screen = const HomeScreen(),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final container = ProviderContainer(
    overrides: [
      envConfigProvider.overrideWithValue(
        const EnvConfig(apiBaseUrl: 'http://localhost:8080', environment: 'test', placesApiKey: 'k'),
      ),
      clockProvider.overrideWithValue(() => _now),
      addressRepositoryProvider.overrideWithValue(FakeAddressRepository()),
      selectedAddressStoreProvider.overrideWithValue(FakeSelectedAddressStore()),
      categoryRepositoryProvider.overrideWithValue(
        FakeCategoryRepository()..categories = const [CategoryDto(id: 'k-1', name: 'Malien', slug: 'malien')],
      ),
      storefrontRepositoryProvider.overrideWithValue(
        FakeStorefrontRepository()
          ..locations = [buildLocation(id: 'a', distanceMeters: 1200)]
          ..menu = buildMenu(),
      ),
      locationServiceProvider.overrideWithValue(FakeLocationService(permission: LocationPermissionStatus.granted)),
      cartRepositoryProvider.overrideWithValue(FakeCartRepository()),
      promotionsRepositoryProvider.overrideWithValue(promotions),
      notificationsRepositoryProvider.overrideWithValue(FakeNotificationsRepository()..unread = 0),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: screen,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Finder _spaced(String text) => find.byWidgetPredicate((widget) {
  final shown = widget is Text ? widget.data ?? widget.textSpan?.toPlainText() : null;
  return shown?.replaceAll(RegExp(r'\s+'), ' ') == text;
});

void main() {
  testWidgets('home shows the banner under the categories, then the deals and the new restaurants', (tester) async {
    await _pump(
      tester,
      FakePromotionsRepository()
        ..promotions = _promotions
        ..restaurants = [_newRestaurant]
        ..running = [_campaign],
    );

    expect(_spaced('28 restaurants fêtent avec vous'), findsOneWidget);
    expect(_spaced('5 200 FCFA 6 500'), findsOneWidget);
    expect(_spaced("Jusqu'à 2 500 FCFA"), findsOneWidget);
    expect(find.text('Malien, 1,4 km'), findsOneWidget);
    expect(find.text('Vous aimez : Malien'), findsOneWidget);
    final order = [
      find.text('Malien'),
      find.text('Bonne année 2027'),
      find.text('Promos près de vous'),
      find.text('Nouveaux restaurants'),
    ].map((finder) => tester.getTopLeft(finder).dy).toList();
    expect(order, [...order]..sort());
  });

  testWidgets('home shows none of them when there is nothing to show', (tester) async {
    await _pump(tester, FakePromotionsRepository());

    expect(find.byKey(const Key('promotions-nearby')), findsNothing);
    expect(find.byKey(const Key('low-prices')), findsNothing);
    expect(find.byKey(const Key('new-restaurants')), findsNothing);
  });

  testWidgets('a discount on the whole menu fills the block when few dishes are on offer', (tester) async {
    await _pump(
      tester,
      FakePromotionsRepository()
        ..promotions = NearbyPromotionsDto(nearby: [buildPromotedDish()], lowPrices: const [])
        ..offers = {
          'a': LocationOffersDto(locationId: 'a', promotions: [buildPromotion(value: 1500)], coupons: const []),
        },
    );

    final block = find.byKey(const Key('promotions-nearby'));
    expect(find.descendant(of: block, matching: find.text('Capitaine braisé')), findsOneWidget);
    expect(find.descendant(of: block, matching: find.text('-15 % sur toute la carte')), findsOneWidget);
  });

  for (final scale in [1.0, 1.8]) {
    testWidgets('a small phone shows everything without overflowing at text scale $scale', (tester) async {
      await _pump(
        tester,
        FakePromotionsRepository()
          ..promotions = _promotions
          ..restaurants = [_newRestaurant]
          ..running = [_campaign],
        size: const Size(320, 2600),
        textScale: scale,
        screen: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                CampaignBanner(campaign: _campaign, onTap: () {}),
                NearbyPromotionsSection(onSeeAll: () {}),
                const NewRestaurantsRow(),
              ],
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('see all opens the new restaurants with the reason and the arrival', (tester) async {
    await _pump(
      tester,
      FakePromotionsRepository()
        ..restaurants = [_newRestaurant]
        ..offers = {
          'new': LocationOffersDto(locationId: 'new', promotions: [buildPromotion(value: 2000)], coupons: const []),
        },
    );

    await tester.tap(find.text('Tout voir'));
    await tester.pumpAndSettle();

    expect(find.text('Sur Naddina depuis 5 jours'), findsOneWidget);
    expect(find.text('Vous aimez : Malien'), findsOneWidget);
    expect(find.text('-20 % sur toute la carte'), findsOneWidget);
    expect(find.byType(AmansiTag), findsOneWidget);
  });

  testWidgets('the banner opens the feast page, which leads to table booking', (tester) async {
    final container = await _pump(tester, FakePromotionsRepository()..running = [_campaign]);

    await tester.tap(find.text('Bonne année 2027'));
    await tester.pumpAndSettle();

    expect(find.text("Jusqu'au 3 janvier, 28 restaurants"), findsOneWidget);
    expect(find.text('-20 %'), findsOneWidget);
    expect(find.text('-10 % sur toute la carte'), findsOneWidget);
    await tester.tap(find.text('Fêter au restaurant'));
    await tester.pumpAndSettle();
    expect(container.read(shellTabProvider), ShellTab.explore);
    expect(container.read(exploreBookingRequestProvider), 1);
  });
}
