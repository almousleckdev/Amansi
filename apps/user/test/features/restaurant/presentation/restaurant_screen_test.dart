import 'package:user_app/features/promotions/data/dish_promotion_dto.dart';
import 'package:user_app/features/promotions/data/location_offers_dto.dart';
import 'package:amansi_reviews/amansi_reviews.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_chat/testing.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/user_auth/presentation/providers/session_provider.dart';
import 'package:user_app/features/user_auth/presentation/screens/phone_entry_screen.dart';
import 'package:user_app/core/config/env_config.dart';
import 'package:user_app/core/providers/env_config_provider.dart';
import 'package:user_app/core/providers/external_actions_provider.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/core/widgets/error_retry_view.dart';
import 'package:user_app/features/addresses/presentation/providers/chosen_address_provider.dart';
import 'package:user_app/features/cart/presentation/screens/cart_screen.dart';
import 'package:user_app/features/restaurant/presentation/screens/restaurant_screen.dart';
import 'package:user_app/features/restaurant/data/menu_group_dto.dart';
import 'package:user_app/features/restaurant/data/option_group_dto.dart';
import 'package:user_app/features/restaurant/data/option_dto.dart';
import 'package:user_app/features/payment/presentation/providers/payment_providers.dart';
import 'package:user_app/features/reviews/presentation/screens/restaurant_reviews_screen.dart';
import 'package:user_app/features/restaurant/presentation/widgets/cart_summary_bar.dart';
import 'package:user_app/features/restaurant/presentation/widgets/choose_options_dialog.dart';
import 'package:user_app/features/restaurant/presentation/widgets/floating_circle_button.dart';
import 'package:user_app/features/restaurant/presentation/widgets/item_sheet_actions.dart';
import 'package:user_app/features/restaurant/presentation/widgets/item_sheet_body.dart';
import 'package:user_app/features/restaurant/presentation/widgets/item_sheet_hero_gallery.dart';
import 'package:user_app/features/restaurant/presentation/widgets/more_from_vendor_row.dart';
import 'package:user_app/features/restaurant/presentation/widgets/restaurant_top_bar.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../../../core/platform/support/fake_sharing_actions.dart';
import '../../addresses/support/fakes.dart';
import '../../reviews/support/fakes.dart';
import '../../cart/support/fakes.dart';
import '../../checkout/support/fakes.dart' show FakeCheckoutRepository, FakePaymentRepository, FakeCardPaymentLauncher;
import '../../promotions/support/fake_promotions_repository.dart';
import '../../home/support/fakes.dart';
import '../../wishlist/support/fake_wishlist_repository.dart';
import '../../../support/chat_test_overrides.dart';
import '../support/fakes.dart';

class _Setup {
  _Setup({
    FakeStorefrontRepository? storefront,
    FakeCartRepository? cart,
    FakeReviewRepository? reviews,
    FakeSharingActions? actions,
    FakeWishlistRepository? wishlist,
    FakeChatApi? chatApi,
  }) : wishlist = wishlist ?? FakeWishlistRepository(),
       chatApi = chatApi ?? FakeChatApi(),
       storefront = storefront ?? (FakeStorefrontRepository()..menu = buildMenu()),
       cart = cart ?? FakeCartRepository(),
       reviews = reviews ?? FakeReviewRepository(),
       actions = actions ?? FakeSharingActions();

  final FakeStorefrontRepository storefront;
  final FakeCartRepository cart;
  final FakeReviewRepository reviews;
  final FakeSharingActions actions;
  final FakeWishlistRepository wishlist;
  final FakeChatApi chatApi;
}

Future<void> _pump(
  WidgetTester tester,
  _Setup setup, {
  TargetPlatform platform = TargetPlatform.android,
  List<Override> extraOverrides = const [],
  String? dishId,
}) async {
  tester.view.physicalSize = const Size(800, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        isSignedInProvider.overrideWithValue(true),
        envConfigProvider.overrideWithValue(
          const EnvConfig(apiBaseUrl: 'http://localhost:8080', environment: 'test', placesApiKey: 'k'),
        ),
        addressRepositoryProvider.overrideWithValue(FakeAddressRepository()),
        selectedAddressStoreProvider.overrideWithValue(FakeSelectedAddressStore()),
        locationServiceProvider.overrideWithValue(FakeLocationService()),
        storefrontRepositoryProvider.overrideWithValue(setup.storefront),
        cartRepositoryProvider.overrideWithValue(setup.cart),
        reviewRepositoryProvider.overrideWithValue(setup.reviews),
        externalActionsProvider.overrideWithValue(setup.actions),
        promotionsRepositoryProvider.overrideWithValue(FakePromotionsRepository()),
        wishlistRepositoryProvider.overrideWithValue(setup.wishlist),
        ...chatTestOverrides(api: setup.chatApi),
        ...extraOverrides,
      ],
      child: MaterialApp(
        theme: ThemeData(platform: platform),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: RestaurantScreen(locationId: 'loc-1', dishId: dishId),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

AppLocalizations _l10n(WidgetTester tester) => AppLocalizations.of(tester.element(find.byType(Scaffold).first));

Future<void> _openBurger(WidgetTester tester) async {
  await tester.tap(find.text('Cheeseburger'));
  await tester.pumpAndSettle();
}

Future<void> _chooseLargeAndAdd(WidgetTester tester) async {
  await tester.tap(find.textContaining('Large'));
  await tester.pumpAndSettle();
  await tester.tap(find.byType(ElevatedButton).last);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('shows the restaurant, its groups and its products with formatted prices', (tester) async {
    await _pump(tester, _Setup());

    expect(find.text('ACI 2000, Bamako'), findsOneWidget);
    expect(find.text('Burgers'), findsNWidgets(2));
    expect(find.text('Cheeseburger'), findsOneWidget);
    expect(find.text('2,500 FCFA'), findsOneWidget);
    expect(find.text('300 FCFA'), findsOneWidget);
  });

  testWidgets('the promoted dishes come first, at their new price', (tester) async {
    final promoted = buildProduct(id: 'p-9', name: 'Capitaine', price: 6500, promotion: buildDishPrice());
    final storefront = FakeStorefrontRepository()
      ..menu = buildMenu(
        menuGroups: [
          MenuGroupDto(id: 'g-1', name: 'Grills', products: [promoted]),
          MenuGroupDto(id: 'g-2', name: 'Lunch', products: [promoted]),
        ],
      );
    await _pump(tester, _Setup(storefront: storefront));

    expect(find.text('On offer'), findsWidgets);
    expect(find.text('5,200 FCFA  6,500'), findsNWidgets(3));
  });

  List<Override> offering(DishPromotionDto promotion) => [
    promotionsRepositoryProvider.overrideWithValue(
      FakePromotionsRepository()
        ..offers = {
          'loc-1': LocationOffersDto(
            locationId: 'loc-1',
            promotions: const [],
            coupons: const [],
            dishPromotions: [promotion],
          ),
        },
    ),
  ];

  testWidgets('a set menu puts each of its dishes in the cart, options included', (tester) async {
    final setup = _Setup();
    await _pump(tester, setup, extraOverrides: offering(buildSetMenu()));
    expect(find.text('Cheeseburger + Water'), findsOneWidget);
    expect(find.text('2,500 FCFA  2,800'), findsOneWidget);

    await tester.tap(find.text('Add the set menu'));
    await tester.pumpAndSettle();
    expect(find.byType(ChooseOptionsDialog), findsOneWidget);
    expect(setup.cart.addCalls, isEmpty);
    await _chooseLargeAndAdd(tester);
    await tester.pumpAndSettle();

    expect(
      [for (final call in setup.cart.addCalls) (call.productId, call.optionIds.join())],
      [('p-1', 'large'), ('p-2', '')],
    );
    expect(find.text('The set menu is in your cart.'), findsOneWidget);
  });

  testWidgets('leaving the options of a set menu adds nothing', (tester) async {
    final setup = _Setup();
    await _pump(tester, setup, extraOverrides: offering(buildSetMenu()));
    await tester.tap(find.text('Add the set menu'));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(ChooseOptionsDialog))).pop();
    await tester.pumpAndSettle();

    expect(setup.cart.addCalls, isEmpty);
    expect(find.text('The set menu is in your cart.'), findsNothing);
  });

  testWidgets('a set menu with a missing dish, or no cheaper than its dishes, is not shown', (tester) async {
    for (final promotion in [
      buildSetMenu(itemIds: const ['p-1', 'gone']),
      buildSetMenu(price: 2800),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, _Setup(), extraOverrides: offering(promotion));
      expect(find.text('Midi complet'), findsNothing);
    }
  });

  testWidgets('a set menu that does not run now cannot be added', (tester) async {
    await _pump(tester, _Setup(), extraOverrides: offering(buildSetMenu(runsNow: false)));

    expect(find.text('Midi complet'), findsOneWidget);
    expect(find.text('Add the set menu'), findsNothing);
  });

  testWidgets('one bought one free is a badge and crosses out no price', (tester) async {
    final dish = buildProduct(
      price: 3000,
      promotion: buildDishPrice(price: 3000, value: 1, kind: DiscountKind.oneFree),
    );
    await _pump(
      tester,
      _Setup(
        storefront: FakeStorefrontRepository()
          ..menu = buildMenu(
            menuGroups: [
              MenuGroupDto(id: 'g', name: 'Grills', products: [dish]),
            ],
          ),
      ),
    );

    expect(find.text('Buy 1, get 1 free'), findsWidgets);
    expect(find.text('3,000 FCFA'), findsWidgets);
    expect(find.textContaining('3,000 FCFA  '), findsNothing);
  });

  testWidgets('opening a restaurant for one dish shows that dish once', (tester) async {
    await _pump(tester, _Setup(), dishId: 'p-2');

    expect(find.byType(ItemSheetBody), findsOneWidget);
    expect(tester.widget<ItemSheetBody>(find.byType(ItemSheetBody)).product.name, 'Water');
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    expect(find.byType(ItemSheetBody), findsNothing);
  });

  testWidgets('a dish that left the menu opens the restaurant alone', (tester) async {
    await _pump(tester, _Setup(), dishId: 'gone');

    expect(find.byType(ItemSheetBody), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the cart bar shows what the promotions save', (tester) async {
    final cart = FakeCartRepository()..cart = buildCart(lines: [buildLine(unitPrice: 6500)], savings: 1300);
    await _pump(tester, _Setup(cart: cart));

    final bar = find.byType(CartSummaryBar);
    expect(find.descendant(of: bar, matching: find.text('5,200 FCFA')), findsOneWidget);
    expect(find.descendant(of: bar, matching: find.text('You save 1,300 FCFA')), findsOneWidget);
  });

  testWidgets('dishes in no section are shown under their own category, never under Other', (tester) async {
    const meals = MenuCategory(id: 'meals', name: 'Plats');
    const drinks = MenuCategory(id: 'drinks', name: 'Boissons');
    final storefront = FakeStorefrontRepository()
      ..menu = buildMenu(
        menuGroups: const [],
        uncategorized: [
          buildProduct(name: 'Yassa', category: meals),
          buildProduct(id: 'p-2', name: 'Bissap', category: drinks),
        ],
      );
    await _pump(tester, _Setup(storefront: storefront));

    final rail = tester.widget<AmansiCategoryRail>(find.byType(AmansiCategoryRail));
    expect(rail.entries.map((entry) => entry.label), ['Plats', 'Boissons']);
    expect(find.text(_l10n(tester).uncategorizedGroupTitle), findsNothing);
  });

  testWidgets('shows an empty message when the menu has no products', (tester) async {
    final storefront = FakeStorefrontRepository()..menu = buildMenu(menuGroups: const []);
    await _pump(tester, _Setup(storefront: storefront));

    expect(find.text(_l10n(tester).menuEmptyMessage), findsOneWidget);
  });

  testWidgets('shows a retryable error when the menu fails to load', (tester) async {
    final storefront = FakeStorefrontRepository()
      ..menu = buildMenu()
      ..menuError = const ApiException(kind: ApiErrorKind.network);
    await _pump(tester, _Setup(storefront: storefront));

    expect(find.byType(ErrorRetryView), findsOneWidget);

    storefront.menuError = null;
    await tester.tap(find.text(_l10n(tester).tryAgainAction));
    await tester.pumpAndSettle();

    expect(find.text('Cheeseburger'), findsOneWidget);
  });

  testWidgets('a closed restaurant shows a localized reason and does not open items', (tester) async {
    final storefront = FakeStorefrontRepository()
      ..menu = buildMenu(
        location: buildLocation(canOrder: false, cannotOrderReason: 'LOCATION_CLOSED', availability: 'CLOSED'),
      );
    await _pump(tester, _Setup(storefront: storefront));

    expect(find.text(_l10n(tester).reasonLocationClosedMessage), findsOneWidget);
    expect(find.text('LOCATION_CLOSED'), findsNothing);

    await _openBurger(tester);

    expect(find.byType(AmansiOptionChip), findsNothing);
  });

  testWidgets('the add button stays disabled until the required option is chosen', (tester) async {
    await _pump(tester, _Setup());
    await _openBurger(tester);

    final l10n = _l10n(tester);
    expect(tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed, isNull);

    await tester.tap(find.textContaining('Large'));
    await tester.pumpAndSettle();

    expect(tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed, isNotNull);
    expect(find.text(l10n.addToCartAction('3,000 FCFA')), findsOneWidget);
  });

  testWidgets('adding sends the selection, closes the sheet and shows the cart bar', (tester) async {
    final setup = _Setup();
    await _pump(tester, setup);
    await _openBurger(tester);

    await tester.tap(find.textContaining('Large'));
    await tester.tap(find.byKey(AmansiQuantityStepper.incrementKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ElevatedButton).last);
    await tester.pumpAndSettle();

    final call = setup.cart.addCalls.single;
    expect(call.locationId, 'loc-1');
    expect(call.productId, 'p-1');
    expect(call.optionIds, ['large']);
    expect(call.quantity, 2);
    expect(find.byType(AmansiOptionChip), findsNothing);
    expect(find.byType(CartSummaryBar), findsOneWidget);
  });

  testWidgets('adding from another restaurant asks before replacing the cart', (tester) async {
    final setup = _Setup();
    setup.cart.addError = const ApiException(kind: ApiErrorKind.domainRuleViolated, code: 'CONFLICT');
    await _pump(tester, setup);
    await _openBurger(tester);
    await _chooseLargeAndAdd(tester);

    final l10n = _l10n(tester);
    expect(find.text(l10n.switchRestaurantTitle), findsOneWidget);

    await tester.tap(find.text(l10n.switchRestaurantConfirm));
    await tester.pumpAndSettle();

    expect(setup.cart.clearCalls, 1);
    expect(setup.cart.addCalls, hasLength(2));
    expect(find.byType(AmansiOptionChip), findsNothing);
  });

  testWidgets('declining the restaurant switch keeps the cart and the sheet', (tester) async {
    final setup = _Setup();
    setup.cart.addError = const ApiException(kind: ApiErrorKind.domainRuleViolated, code: 'CONFLICT');
    await _pump(tester, setup);
    await _openBurger(tester);
    await _chooseLargeAndAdd(tester);

    await tester.tap(find.text(_l10n(tester).cancelAction));
    await tester.pumpAndSettle();

    expect(setup.cart.clearCalls, 0);
    expect(setup.cart.addCalls, hasLength(1));
    expect(find.byType(ItemSheetBody), findsOneWidget);
  });

  testWidgets('a rejected add shows a localized message and keeps the sheet open', (tester) async {
    final setup = _Setup();
    setup.cart.addError = const ApiException(
      kind: ApiErrorKind.domainRuleViolated,
      code: 'DOMAIN_RULE_VIOLATED',
      detail: 'the restaurant cannot take orders now: LOCATION_CLOSED',
    );
    await _pump(tester, setup);
    await _openBurger(tester);
    await _chooseLargeAndAdd(tester);

    expect(find.text(_l10n(tester).addToCartUnavailableMessage), findsOneWidget);
    expect(find.textContaining('LOCATION_CLOSED'), findsNothing);
    expect(find.byType(ItemSheetBody), findsOneWidget);
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('the choose button opens a dialog that adds the choice to the cart, on $platform', (tester) async {
      final setup = _Setup();
      await _pump(tester, setup, platform: platform);
      final l10n = _l10n(tester);

      await tester.tap(find.text(l10n.chooseOptionsAction));
      await tester.pumpAndSettle();
      expect(find.byType(ChooseOptionsDialog), findsOneWidget);
      expect(find.byType(ItemSheetBody), findsNothing);
      expect(find.text(l10n.itemChooseFirst('Size')), findsOneWidget);

      await tester.tap(find.textContaining('Large'));
      await tester.pumpAndSettle();
      expect(find.text(l10n.chosenOptionsLabel('Large')), findsOneWidget);
      await tester.tap(find.text(l10n.addToCartAction('3,000 FCFA')));
      await tester.pumpAndSettle();

      expect(setup.cart.addCalls.single.optionIds, ['large']);
      expect(find.byType(ChooseOptionsDialog), findsNothing);
      expect(find.byType(CartSummaryBar), findsOneWidget);
    });
  }

  testWidgets('a refused choice is explained inside the dialog, which can be closed', (tester) async {
    final setup = _Setup();
    setup.cart.addError = const ApiException(kind: ApiErrorKind.domainRuleViolated, code: 'DOMAIN_RULE_VIOLATED');
    await _pump(tester, setup);
    await tester.tap(find.text(_l10n(tester).chooseOptionsAction));
    await tester.pumpAndSettle();
    await _chooseLargeAndAdd(tester);

    expect(find.byType(ChooseOptionsDialog), findsOneWidget);
    expect(find.text(_l10n(tester).addToCartUnavailableMessage), findsOneWidget);
    await tester.tap(find.byTooltip(_l10n(tester).closeAction));
    await tester.pumpAndSettle();
    expect(find.byType(ChooseOptionsDialog), findsNothing);
  });

  testWidgets('a dish without options is added, raised and removed from the menu', (tester) async {
    final setup = _Setup();
    await _pump(tester, setup);

    await tester.tap(find.byKey(AmansiAddButton.buttonKey));
    await tester.pumpAndSettle();

    expect(setup.cart.addCalls.single.productId, 'p-2');
    expect(setup.cart.addCalls.single.quantity, 1);
    expect(find.byType(ItemSheetBody), findsNothing);
    expect(find.byType(CartSummaryBar), findsOneWidget);

    await tester.tap(find.byKey(AmansiQuantityStepper.incrementKey));
    await tester.pumpAndSettle();
    expect(setup.cart.quantityChanges, {'line-1': 2});

    await tester.tap(find.byKey(AmansiQuantityStepper.decrementKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AmansiQuantityStepper.decrementKey));
    await tester.pumpAndSettle();

    expect(setup.cart.removedLines, ['line-1']);
    expect(find.byType(AmansiQuantityStepper), findsNothing);
    expect(find.byKey(AmansiAddButton.buttonKey), findsOneWidget);
  });

  testWidgets('two quick taps on the add button send one request', (tester) async {
    final setup = _Setup();
    setup.cart.addLatency = const Duration(seconds: 1);
    await _pump(tester, setup);

    await tester.tap(find.byKey(AmansiAddButton.buttonKey));
    await tester.pump();
    await tester.tap(find.byKey(AmansiAddButton.buttonKey));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(setup.cart.addCalls, hasLength(1));
  });

  testWidgets('a refused quantity change is explained and keeps the quantity', (tester) async {
    final setup = _Setup();
    await _pump(tester, setup);
    await tester.tap(find.byKey(AmansiAddButton.buttonKey));
    await tester.pumpAndSettle();
    setup.cart.changeError = const ApiException(kind: ApiErrorKind.network);

    await tester.tap(find.byKey(AmansiQuantityStepper.incrementKey));
    await tester.pumpAndSettle();

    expect(find.text(ApiErrorStrings.of(tester.element(find.byType(RestaurantScreen))).network), findsOneWidget);
    expect(tester.widget<AmansiQuantityStepper>(find.byType(AmansiQuantityStepper)).quantity, 1);
  });

  testWidgets('adding from the menu asks before replacing the cart of another restaurant', (tester) async {
    final setup = _Setup();
    setup.cart.addError = const ApiException(kind: ApiErrorKind.domainRuleViolated, code: 'CONFLICT');
    await _pump(tester, setup);

    await tester.tap(find.byKey(AmansiAddButton.buttonKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n(tester).cancelAction));
    await tester.pumpAndSettle();

    expect(setup.cart.clearCalls, 0);
    expect(find.byType(AmansiQuantityStepper), findsNothing);
  });

  testWidgets('the dish page shares the dish and opens the restaurant chat', (tester) async {
    final setup = _Setup();
    await _pump(tester, setup);
    await _openBurger(tester);

    final actions = find.byType(ItemSheetActions);
    await tester.tap(find.descendant(of: actions, matching: find.byType(FloatingCircleButton)).last);
    await tester.pumpAndSettle();

    expect(setup.actions.shared.single, startsWith('Cheeseburger · 2,500 FCFA\nChez Fatou'));

    await tester.tap(find.descendant(of: actions, matching: find.byType(FloatingCircleButton)).first);
    await tester.pumpAndSettle();

    expect(find.byType(ItemSheetBody), findsNothing);
  });

  testWidgets('the dish page shows restaurant reviews and opens all of them', (tester) async {
    await _pump(tester, _Setup());
    await _openBurger(tester);

    final l10n = _l10n(tester);
    expect(find.text(l10n.restaurantReviewsTitle), findsOneWidget);
    expect(find.text('Awa T.'), findsOneWidget);

    await tester.tap(find.text(l10n.seeAllReviewsAction));
    await tester.pumpAndSettle();

    expect(find.byType(RestaurantReviewsScreen), findsOneWidget);
  });

  testWidgets('the dish page has no review section before the first review', (tester) async {
    final reviews = FakeReviewRepository()
      ..reviews = buildReviews(items: const [], summary: const RatingSummaryDto(average: 0, count: 0));
    await _pump(tester, _Setup(reviews: reviews));
    await _openBurger(tester);

    expect(find.text(_l10n(tester).restaurantReviewsTitle), findsNothing);
  });

  testWidgets('the reviews tab loads the real reviews of the restaurant', (tester) async {
    final setup = _Setup();
    await _pump(tester, setup);

    await tester.tap(find.text(_l10n(tester).restaurantTabReviews));
    await tester.pumpAndSettle();

    expect(find.text('Awa T.'), findsOneWidget);
    expect(find.text('Très bon repas.'), findsOneWidget);
    expect(find.text('Cheeseburger'), findsNothing);
  });

  testWidgets('the reviews tab is honest when nobody has reviewed yet', (tester) async {
    final reviews = FakeReviewRepository()
      ..reviews = buildReviews(items: const [], summary: const RatingSummaryDto(average: 0, count: 0));
    await _pump(tester, _Setup(reviews: reviews));

    await tester.tap(find.text(_l10n(tester).restaurantTabReviews));
    await tester.pumpAndSettle();

    expect(find.text(_l10n(tester).reviewsEmptyMessage), findsOneWidget);
  });

  testWidgets('the reviews tab shows the review count once there are reviews', (tester) async {
    final storefront = FakeStorefrontRepository()
      ..menu = buildMenu(location: buildLocation(rating: const RatingSummaryDto(average: 4.5, count: 2)));
    await _pump(tester, _Setup(storefront: storefront));

    expect(find.text('Reviews (2)'), findsOneWidget);
  });

  testWidgets('the info card shows the average rating and the distance', (tester) async {
    final storefront = FakeStorefrontRepository()
      ..menu = buildMenu(
        location: buildLocation(rating: const RatingSummaryDto(average: 4.5, count: 2), distanceMeters: 1250),
      );
    await _pump(tester, _Setup(storefront: storefront));

    expect(find.text('4.5'), findsOneWidget);
    expect(find.text('1.3 km'), findsOneWidget);
  });

  testWidgets('the info card has no rating until a restaurant has reviews', (tester) async {
    await _pump(tester, _Setup());

    expect(find.byType(AmansiStarRating), findsNothing);
  });

  testWidgets('shows the restaurant cover image at the top when it has one', (tester) async {
    final storefront = FakeStorefrontRepository()
      ..menu = buildMenu(location: buildLocation(coverImageUrl: 'https://cdn/cover.jpg'));
    await _pump(tester, _Setup(storefront: storefront));

    final cover = tester.widgetList<Image>(find.byType(Image)).single;
    expect((cover.image as NetworkImage).url, 'https://cdn/cover.jpg');
    expect(cover.fit, BoxFit.cover);
  });

  testWidgets('shows the brand color instead of an image when there is no cover image', (tester) async {
    await _pump(tester, _Setup());

    expect(find.byType(Image), findsNothing);
  });

  testWidgets('the info tab shows the address and the status', (tester) async {
    await _pump(tester, _Setup());

    await tester.tap(find.text(_l10n(tester).restaurantTabInfo));
    await tester.pumpAndSettle();

    final l10n = _l10n(tester);
    expect(find.text(l10n.infoAddressLabel), findsOneWidget);
    expect(find.text('ACI 2000, Bamako'), findsWidgets);
    expect(find.text(l10n.infoStatusLabel), findsOneWidget);
    expect(find.text(l10n.openStatusLabel), findsWidgets);
  });

  testWidgets('the menu groups are a rail beside the products and tapping one selects it', (tester) async {
    await _pump(tester, _Setup());
    final rail = find.byType(AmansiCategoryRail);

    Color? railColorOf(String group) {
      final item = find.ancestor(
        of: find.descendant(of: rail, matching: find.text(group)),
        matching: find.byType(AnimatedContainer),
      );
      return ((tester.widget<AnimatedContainer>(item).decoration) as BoxDecoration).color;
    }

    bool selected(String group) => railColorOf(group) == AmansiColors.surface;

    expect(selected('Burgers'), isTrue);
    expect(selected('Drinks'), isFalse);

    await tester.tap(find.descendant(of: rail, matching: find.text('Drinks')));
    await tester.pumpAndSettle();

    expect(selected('Drinks'), isTrue);
    expect(selected('Burgers'), isFalse);
  });

  testWidgets('the back button, the restaurant name and the tabs stay on screen while the menu scrolls', (
    tester,
  ) async {
    final storefront = FakeStorefrontRepository()
      ..menu = buildMenu(
        menuGroups: [
          for (var group = 1; group <= 4; group++)
            MenuGroupDto(
              id: 'g-$group',
              name: 'Group $group',
              products: [
                for (var dish = 1; dish <= 8; dish++) buildProduct(id: 'p-$group-$dish', name: 'Dish $group-$dish'),
              ],
            ),
        ],
      );
    await _pump(tester, _Setup(storefront: storefront));

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await tester.pumpAndSettle();

    final bar = tester.getRect(find.byType(RestaurantTopBar));
    final tabs = tester.getRect(find.byType(AmansiTabBar));
    final rail = tester.getRect(find.byType(AmansiCategoryRail));
    expect(bar.top, 0);
    expect(find.descendant(of: find.byType(RestaurantTopBar), matching: find.text('Chez Fatou')), findsOneWidget);
    expect(tabs.top, greaterThanOrEqualTo(bar.bottom));
    expect(rail.top, greaterThanOrEqualTo(tabs.bottom));

    await tester.tap(find.byTooltip(_l10n(tester).wishlistAddAction));
    await tester.pumpAndSettle();
    expect(find.byTooltip(_l10n(tester).wishlistRemoveAction), findsOneWidget);
  });

  testWidgets('the rail counts the dishes added from the menu', (tester) async {
    await _pump(tester, _Setup());
    final badge = find.descendant(of: find.byType(AmansiCategoryRail), matching: find.byType(AmansiCountBadge));
    expect(badge, findsNothing);

    await tester.tap(find.byKey(AmansiAddButton.buttonKey));
    await tester.pumpAndSettle();

    expect(tester.widget<AmansiCountBadge>(badge).count, 1);
  });

  testWidgets('shows the open pill for an open restaurant', (tester) async {
    await _pump(tester, _Setup());

    expect(find.byType(AmansiStatusPill), findsOneWidget);
    expect(find.text(_l10n(tester).openStatusLabel), findsOneWidget);
  });

  testWidgets('opens item details on a new page, without a popup, on iOS', (tester) async {
    await _pump(tester, _Setup(), platform: TargetPlatform.iOS);

    expect(find.byType(CupertinoSlidingSegmentedControl<int>), findsOneWidget);
    expect(find.byType(ActionChip), findsNothing);
    expect(find.byType(IconButton), findsNothing);
    expect(find.byType(AppBar), findsNothing);

    await _openBurger(tester);

    expect(find.byType(CupertinoPopupSurface), findsNothing);
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(ItemSheetBody), findsOneWidget);
  });

  testWidgets('opens item details on a new page, without a bottom sheet, on Android', (tester) async {
    await _pump(tester, _Setup());

    expect(find.byKey(AmansiTabBar.underlineKey), findsOneWidget);
    expect(find.byType(AmansiCategoryRail), findsOneWidget);
    expect(find.byType(CupertinoSlidingSegmentedControl<int>), findsNothing);
    expect(find.byType(CupertinoButton), findsNothing);

    await _openBurger(tester);

    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(CupertinoPopupSurface), findsNothing);
    expect(find.byType(ItemSheetBody), findsOneWidget);
  });

  testWidgets('the cover shows a favorite, a chat and a share button next to the back button', (tester) async {
    await _pump(tester, _Setup());
    final l10n = _l10n(tester);

    expect(find.byTooltip(l10n.wishlistAddAction), findsOneWidget);
    expect(find.byTooltip(l10n.chatAction), findsOneWidget);
    expect(find.byTooltip(l10n.shareAction), findsOneWidget);
    final share = tester.getTopRight(find.byTooltip(l10n.shareAction)).dx;
    final back = tester.getTopLeft(find.byKey(AmansiBackButton.circleKey)).dx;
    expect(share, greaterThan(back));
  });

  testWidgets('sharing sends the restaurant name, address, phone and a map link', (tester) async {
    final setup = _Setup();
    await _pump(tester, setup);

    await tester.tap(find.byTooltip(_l10n(tester).shareAction));
    await tester.pump();

    expect(setup.actions.shared, hasLength(1));
    final text = setup.actions.shared.single;
    expect(text, contains('Chez Fatou'));
    expect(text, contains('ACI 2000, Bamako'));
    expect(text, contains('+22370000000'));
    expect(text, contains('https://www.google.com/maps/search/?api=1&query=12.6392%2C-8.0029'));
  });

  testWidgets('the heart saves the restaurant to the wishlist and confirms', (tester) async {
    final setup = _Setup();
    await _pump(tester, setup);
    final l10n = _l10n(tester);

    await tester.tap(find.byTooltip(l10n.wishlistAddAction));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(setup.wishlist.saved, {'business-1'});
    expect(find.text(l10n.wishlistAdded), findsOneWidget);
    expect(find.byTooltip(l10n.wishlistRemoveAction), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsOneWidget);
  });

  testWidgets('a restaurant that is already saved shows a filled heart and tapping removes it', (tester) async {
    final setup = _Setup(wishlist: FakeWishlistRepository()..saved.add('business-1'));
    await _pump(tester, setup);
    final l10n = _l10n(tester);
    expect(find.byIcon(Icons.favorite), findsOneWidget);

    await tester.tap(find.byTooltip(l10n.wishlistRemoveAction));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(setup.wishlist.saved, isEmpty);
    expect(find.text(l10n.wishlistRemoved), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
  });

  testWidgets('a full wishlist is explained and the heart stays empty', (tester) async {
    final setup = _Setup(
      wishlist: FakeWishlistRepository()
        ..addFailure = const ApiException(kind: ApiErrorKind.domainRuleViolated, code: 'WISHLIST_FULL'),
    );
    await _pump(tester, setup);
    final l10n = _l10n(tester);

    await tester.tap(find.byTooltip(l10n.wishlistAddAction));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text(l10n.errorWishlistFull), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
  });

  testWidgets('the chat button opens the conversation with the restaurant', (tester) async {
    final chat = FakeChatApi()..detail = chatConversation(id: 'chat-1', name: 'Chez Awa', orderReference: null);
    final setup = _Setup(chatApi: chat);
    await _pump(tester, setup);

    await tester.tap(find.byTooltip(_l10n(tester).chatAction));
    await tester.pumpAndSettle();

    expect(chat.calls, contains('restaurant:business-1'));
    expect(find.byType(ChatConversationScreen), findsOneWidget);
  });

  testWidgets('chatting before ever ordering asks the customer to place an order', (tester) async {
    final chat = FakeChatApi()
      ..openFailure = const ChatApiException(status: 409, code: ChatApiException.noOrderCode, message: 'no order');
    await _pump(tester, _Setup(chatApi: chat));
    final l10n = _l10n(tester);

    await tester.tap(find.byTooltip(l10n.chatAction));
    await tester.pumpAndSettle();

    expect(find.byType(ChatConversationScreen), findsNothing);
    expect(find.text(l10n.chatNoOrderMessage), findsOneWidget);
  });

  testWidgets('says so when the chat cannot be opened for another reason', (tester) async {
    final chat = FakeChatApi()..openFailure = const ChatApiException(status: 500, message: 'down');
    await _pump(tester, _Setup(chatApi: chat));
    final l10n = _l10n(tester);

    await tester.tap(find.byTooltip(l10n.chatAction));
    await tester.pumpAndSettle();

    expect(find.text(l10n.chatUnavailableMessage), findsOneWidget);
  });

  testWidgets('the cover buttons use Material icons on Android', (tester) async {
    await _pump(tester, _Setup());

    expect(find.byIcon(Icons.share_outlined), findsOneWidget);
    expect(find.byIcon(Icons.chat_bubble_outline), findsOneWidget);
  });

  testWidgets('the cover buttons use Cupertino icons on iOS', (tester) async {
    await _pump(tester, _Setup(), platform: TargetPlatform.iOS);

    expect(find.byIcon(Icons.share_outlined), findsOneWidget);
    expect(find.byIcon(Icons.chat_bubble_outline), findsOneWidget);
  });

  testWidgets('the item sheet shows every picture of the product and lets them be swiped', (tester) async {
    final storefront = FakeStorefrontRepository()
      ..menu = buildMenu(
        menuGroups: [
          MenuGroupDto(
            id: 'g-1',
            name: 'Burgers',
            products: [
              buildProduct(images: [for (var i = 1; i <= 6; i++) 'https://img.test/$i.png']),
            ],
          ),
        ],
      );
    await _pump(tester, _Setup(storefront: storefront));

    await _openBurger(tester);

    final pageView = tester.widget<PageView>(find.byKey(ItemSheetHeroGallery.pageViewKey));
    expect(pageView.controller!.page, 0);
    await tester.fling(find.byKey(ItemSheetHeroGallery.pageViewKey), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();
    expect(pageView.controller!.page, 1);
  });

  testWidgets('the item sheet photo spans the full width of the page', (tester) async {
    final storefront = FakeStorefrontRepository()
      ..menu = buildMenu(
        menuGroups: [
          MenuGroupDto(
            id: 'g-1',
            name: 'Burgers',
            products: [
              buildProduct(images: ['https://img.test/1.png']),
            ],
          ),
        ],
      );
    await _pump(tester, _Setup(storefront: storefront));

    await _openBurger(tester);

    final sheet = tester.getRect(find.byType(ItemSheetBody));
    final photo = tester.getRect(find.descendant(of: find.byType(ItemSheetHeroGallery), matching: find.byType(Image)));
    expect(photo.left, sheet.left);
    expect(photo.right, sheet.right);
  });

  testWidgets('the item sheet shows the name and the price together and can be closed from the photo', (tester) async {
    final storefront = FakeStorefrontRepository()
      ..menu = buildMenu(
        menuGroups: [
          MenuGroupDto(
            id: 'g-1',
            name: 'Burgers',
            products: [
              buildProduct(images: ['https://img.test/1.png']),
            ],
          ),
        ],
      );
    await _pump(tester, _Setup(storefront: storefront));

    await _openBurger(tester);

    final page = find.byType(ItemSheetBody);
    expect(find.descendant(of: page, matching: find.text('Cheeseburger')), findsOneWidget);
    expect(find.descendant(of: page, matching: find.textContaining('2')), findsWidgets);
    await tester.tap(find.descendant(of: find.byType(ItemSheetHeroGallery), matching: find.byIcon(Icons.close)));
    await tester.pumpAndSettle();
    expect(find.byType(ItemSheetBody), findsNothing);
  });

  testWidgets('the item sheet has no gallery for a product without pictures', (tester) async {
    await _pump(tester, _Setup());

    await _openBurger(tester);

    expect(find.byType(ItemSheetHeroGallery), findsNothing);
  });

  testWidgets('a group shows its options and their price delta', (tester) async {
    await _pump(tester, _Setup());

    await _openBurger(tester);

    final l10n = _l10n(tester);
    expect(find.text('Regular'), findsOneWidget);
    expect(find.textContaining('Large'), findsOneWidget);
    expect(find.textContaining(l10n.priceDeltaLabel('500 FCFA')), findsOneWidget);
    expect(find.text('Size'), findsOneWidget);
  });

  testWidgets('a long group shows every option', (tester) async {
    final manyOptions = OptionGroupDto(
      id: 'variant',
      name: 'Variant',
      required: true,
      minSelections: 1,
      maxSelections: 1,
      options: [for (var i = 0; i < 5; i++) OptionDto(id: 'v-$i', name: 'Variant $i', priceDelta: xof(0))],
    );
    final storefront = FakeStorefrontRepository()
      ..menu = buildMenu(
        menuGroups: [
          MenuGroupDto(
            id: 'g-1',
            name: 'Burgers',
            products: [
              buildProduct(optionGroups: [manyOptions]),
            ],
          ),
        ],
      );
    await _pump(tester, _Setup(storefront: storefront));

    await _openBurger(tester);

    final l10n = _l10n(tester);
    expect(find.text('Variant'), findsOneWidget);
    expect(find.byType(AmansiStatusPill), findsWidgets);
    expect(find.text(l10n.requiredOptionLabel), findsOneWidget);
  });

  testWidgets('more-from-vendor excludes the product currently open', (tester) async {
    await _pump(tester, _Setup());

    await _openBurger(tester);

    expect(find.byType(MoreFromVendorRow), findsOneWidget);
    expect(find.descendant(of: find.byType(MoreFromVendorRow), matching: find.text('Water')), findsOneWidget);
    expect(find.descendant(of: find.byType(MoreFromVendorRow), matching: find.text('Cheeseburger')), findsNothing);
  });

  testWidgets('tapping a more-from-vendor card opens that product on its own item details page', (tester) async {
    await _pump(tester, _Setup());

    await _openBurger(tester);

    await tester.tap(find.descendant(of: find.byType(MoreFromVendorRow), matching: find.text('Water')));
    await tester.pumpAndSettle();

    expect(find.byType(ItemSheetBody), findsOneWidget);
    expect(tester.widget<ItemSheetBody>(find.byType(ItemSheetBody)).product.name, 'Water');
    expect(find.descendant(of: find.byType(MoreFromVendorRow), matching: find.text('Cheeseburger')), findsOneWidget);
  });

  testWidgets('an optional group says it is optional', (tester) async {
    final storefront = FakeStorefrontRepository()
      ..menu = buildMenu(
        menuGroups: [
          MenuGroupDto(
            id: 'g-1',
            name: 'Burgers',
            products: [
              buildProduct(
                optionGroups: [
                  OptionGroupDto(
                    id: 'extras',
                    name: 'Extras',
                    required: false,
                    minSelections: 0,
                    maxSelections: 3,
                    options: [OptionDto(id: 'egg', name: 'Egg', priceDelta: xof(250))],
                  ),
                ],
              ),
            ],
          ),
        ],
      );
    await _pump(tester, _Setup(storefront: storefront));

    await _openBurger(tester);

    final l10n = _l10n(tester);
    expect(find.text(l10n.optionalOptionLabel), findsOneWidget);
    expect(find.text(l10n.chooseUpToLabel(3)), findsOneWidget);
    expect(find.text(l10n.requiredOptionLabel), findsNothing);
  });

  testWidgets('asks for the restaurant again every minute so its opening state never goes stale', (tester) async {
    final setup = _Setup(
      storefront: FakeStorefrontRepository()
        ..menu = buildMenu(
          location: buildLocation(availability: 'CLOSED', canOrder: false, cannotOrderReason: 'LOCATION_CLOSED'),
        ),
    );
    await _pump(tester, setup);
    final l10n = _l10n(tester);
    expect(setup.storefront.menuCalls, 1);
    expect(find.text(l10n.openStatusLabel), findsNothing);

    setup.storefront.menu = buildMenu();
    await tester.pump(const Duration(minutes: 1, seconds: 1));
    await tester.pumpAndSettle();

    expect(setup.storefront.menuCalls, 2);
    expect(find.text(l10n.openStatusLabel), findsWidgets);
  });

  testWidgets('does not flash a loader when the restaurant refreshes in the background', (tester) async {
    final setup = _Setup();
    await _pump(tester, setup);

    await tester.pump(const Duration(minutes: 1, seconds: 1));

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Cheeseburger'), findsWidgets);
  });

  testWidgets('the cart bar opens the cart when it is tapped', (tester) async {
    final setup = _Setup();
    setup.cart.cart = buildCart(
      lines: [buildLine(id: 'l1', quantity: 2)],
      locationId: 'loc-1',
    );
    await _pump(
      tester,
      setup,
      extraOverrides: [
        checkoutRepositoryProvider.overrideWithValue(FakeCheckoutRepository()),
        paymentRepositoryProvider.overrideWithValue(FakePaymentRepository()),
        cardPaymentLauncherProvider.overrideWithValue(FakeCardPaymentLauncher()),
      ],
    );

    await tester.tap(find.byType(CartSummaryBar));
    await tester.pumpAndSettle();

    expect(find.byType(CartScreen), findsOneWidget);
  });

  testWidgets('the cart bar is also shown for a cart from another restaurant and names it', (tester) async {
    final setup = _Setup();
    setup.cart.cart = buildCart(
      lines: [buildLine(id: 'l1')],
      locationId: 'loc-2',
      businessDisplayName: 'Chez Bakary',
    );
    await _pump(tester, setup);

    expect(find.byType(CartSummaryBar), findsOneWidget);
    expect(find.text(_l10n(tester).viewCartOfRestaurant('Chez Bakary')), findsOneWidget);
  });

  group('as a guest', () {
    testWidgets('saving the restaurant asks to sign in and does not touch the wishlist', (tester) async {
      final setup = _Setup();
      await _pump(tester, setup, extraOverrides: [isSignedInProvider.overrideWithValue(false)]);

      await tester.tap(find.byTooltip(_l10n(tester).wishlistAddAction));
      await tester.pumpAndSettle();

      expect(find.byType(PhoneEntryScreen), findsOneWidget);
      expect(setup.wishlist.calls, isEmpty);
    });

    testWidgets('opening the chat asks to sign in', (tester) async {
      final setup = _Setup();
      await _pump(tester, setup, extraOverrides: [isSignedInProvider.overrideWithValue(false)]);

      await tester.tap(find.byTooltip(_l10n(tester).chatAction));
      await tester.pumpAndSettle();

      expect(find.byType(PhoneEntryScreen), findsOneWidget);
    });

    testWidgets('the menu is readable and the cart is never fetched', (tester) async {
      final setup = _Setup();
      await _pump(tester, setup, extraOverrides: [isSignedInProvider.overrideWithValue(false)]);

      expect(find.byType(RestaurantScreen), findsOneWidget);
      expect(find.byType(CartSummaryBar), findsNothing);
      expect(setup.cart.addCalls, isEmpty);
    });
  });
}
