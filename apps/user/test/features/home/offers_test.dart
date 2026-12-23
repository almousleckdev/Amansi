import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/config/env_config.dart';
import 'package:user_app/core/providers/env_config_provider.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/addresses/presentation/providers/selected_address_provider.dart';
import 'package:user_app/features/checkout/presentation/providers/checkout_providers.dart';
import 'package:user_app/features/explore/presentation/screens/explore_screen.dart';
import 'package:user_app/features/home/application/restaurant_filter.dart';
import 'package:user_app/features/home/presentation/screens/home_screen.dart';
import 'package:user_app/features/home/presentation/widgets/offers_section.dart';
import 'package:user_app/features/promotions/application/featured_offer.dart';
import 'package:user_app/features/promotions/data/location_offers_dto.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';
import 'package:user_app/l10n/generated/app_localizations_en.dart';

import '../addresses/support/fakes.dart';
import '../cart/support/fakes.dart';
import '../notifications/support/fake_notifications_repository.dart';
import '../promotions/support/fake_promotions_repository.dart';
import '../restaurant/support/fakes.dart';
import 'support/fakes.dart';

final _locations = [
  buildLocation(id: 'a', distanceMeters: 1200),
  buildLocation(id: 'b', distanceMeters: 3400),
  buildLocation(id: 'c', distanceMeters: 800),
];

Map<String, LocationOffersDto> _offers() => {
  'a': LocationOffersDto(
    locationId: 'a',
    promotions: [buildPromotion(id: 'p1', value: 2000)],
    coupons: [buildCouponOffer(code: 'AWA10')],
  ),
  'b': LocationOffersDto(
    locationId: 'b',
    promotions: [buildPromotion(id: 'p2', target: 'DELIVERY_FEE', value: 10000)],
    coupons: const [],
  ),
  'c': const LocationOffersDto(locationId: 'c', promotions: [], coupons: []),
};

Future<ProviderContainer> _pump(WidgetTester tester, Widget screen, {Map<String, LocationOffersDto>? offers}) async {
  tester.view.physicalSize = const Size(800, 3200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      envConfigProvider.overrideWithValue(
        const EnvConfig(apiBaseUrl: 'http://localhost:8080', environment: 'test', placesApiKey: 'k'),
      ),
      addressRepositoryProvider.overrideWithValue(FakeAddressRepository()),
      selectedAddressStoreProvider.overrideWithValue(FakeSelectedAddressStore()),
      categoryRepositoryProvider.overrideWithValue(FakeCategoryRepository()),
      storefrontRepositoryProvider.overrideWithValue(FakeStorefrontRepository()..locations = _locations),
      locationServiceProvider.overrideWithValue(FakeLocationService()),
      cartRepositoryProvider.overrideWithValue(FakeCartRepository()),
      promotionsRepositoryProvider.overrideWithValue(FakePromotionsRepository()..offers = offers ?? _offers()),
      notificationsRepositoryProvider.overrideWithValue(FakeNotificationsRepository()..unread = 0),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: screen,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('the offers section fits a narrow phone without overflowing', (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        envConfigProvider.overrideWithValue(
          const EnvConfig(apiBaseUrl: 'http://localhost:8080', environment: 'test', placesApiKey: 'k'),
        ),
        addressRepositoryProvider.overrideWithValue(FakeAddressRepository()),
        selectedAddressStoreProvider.overrideWithValue(FakeSelectedAddressStore()),
        categoryRepositoryProvider.overrideWithValue(FakeCategoryRepository()),
        storefrontRepositoryProvider.overrideWithValue(FakeStorefrontRepository()..locations = _locations),
        locationServiceProvider.overrideWithValue(FakeLocationService()),
        cartRepositoryProvider.overrideWithValue(FakeCartRepository()),
        promotionsRepositoryProvider.overrideWithValue(FakePromotionsRepository()..offers = _offers()),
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
          home: Scaffold(
            body: SingleChildScrollView(child: OffersSection(onSeeAll: () {})),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('offers-section')), findsOneWidget);
  });

  testWidgets('home shows the best offers, the best one first and in the big card', (tester) async {
    await _pump(tester, const HomeScreen());

    expect(find.byKey(const Key('offers-section')), findsOneWidget);
    expect(find.text('FLASH DEALS'), findsOneWidget);
    final best = find.byKey(const Key('best-offer'));
    expect(find.descendant(of: best, matching: find.text('Free delivery')), findsOneWidget);
    expect(find.descendant(of: best, matching: find.text('Top deal')), findsOneWidget);
    expect(find.descendant(of: best, matching: find.text('Chez Fatou')), findsOneWidget);
    expect(find.descendant(of: best, matching: find.text('Order now')), findsOneWidget);
    final section = find.byKey(const Key('offers-section'));
    expect(find.descendant(of: section, matching: find.text('-20%')), findsOneWidget);
    expect(find.descendant(of: section, matching: find.text('Chez Fatou')), findsWidgets);
  });

  testWidgets('the restaurant cards show their offers as chips and a restaurant without one shows none', (
    tester,
  ) async {
    await _pump(tester, const HomeScreen());

    expect(find.text('-20%'), findsNWidgets(2));
    expect(find.text('Code AWA10'), findsWidgets);
    expect(find.text('Free delivery'), findsWidgets);
  });

  testWidgets('home shows no offers section when nobody has an offer', (tester) async {
    await _pump(tester, const HomeScreen(), offers: const {});

    expect(find.byKey(const Key('offers-section')), findsNothing);
  });

  testWidgets('the Promotions and Free delivery filters keep only the matching restaurants', (tester) async {
    final filter = const RestaurantFilter(withOffers: true);
    final offers = _offers();

    expect(filter.apply(_locations, offers: offers).map((l) => l.id), ['a', 'b']);
    expect(const RestaurantFilter(freeDelivery: true).apply(_locations, offers: offers).map((l) => l.id), ['b']);
    expect(const RestaurantFilter(withOffers: true, freeDelivery: true).isActive, isTrue);
  });

  testWidgets('tapping the Promotions chip on home narrows the list', (tester) async {
    await _pump(tester, const HomeScreen());
    expect(find.byType(AmansiRestaurantCard), findsNWidgets(3));

    await tester.tap(find.text('Promotions'));
    await tester.pumpAndSettle();

    expect(find.byType(AmansiRestaurantCard), findsNWidgets(2));
  });

  testWidgets('explore shows a code banner and using it sets the code for checkout', (tester) async {
    final container = await _pump(tester, const ExploreScreen());

    expect(find.byKey(const Key('coupon-banner')), findsOneWidget);
    expect(find.text('Use code AWA10'), findsOneWidget);
    await tester.tap(find.descendant(of: find.byKey(const Key('coupon-banner')), matching: find.text('Use')));
    await tester.pump();

    expect(container.read(checkoutCouponProvider), 'AWA10');
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('explore keeps the table booking banner when there is no code', (tester) async {
    await _pump(
      tester,
      const ExploreScreen(),
      offers: {
        'a': LocationOffersDto(locationId: 'a', promotions: [buildPromotion()], coupons: const []),
      },
    );

    expect(find.byKey(const Key('coupon-banner')), findsNothing);
  });

  test('featured offers rank free delivery, then percentages, and skip closed restaurants', () {
    final closed = buildLocation(id: 'z', availability: 'CLOSED');
    final offers = {
      ..._offers(),
      'z': LocationOffersDto(locationId: 'z', promotions: [buildPromotion(value: 9000)], coupons: const []),
    };
    final l10n = AppLocalizationsEn();

    final featured = featuredOffers(l10n, [..._locations, closed], offers, 'en');

    expect(featured.map((offer) => offer.location.id), ['b', 'a', 'a']);
    expect(featured.first.label, 'Free delivery');
    expect(bestListedCoupon(offers)?.code, 'AWA10');
  });
}
