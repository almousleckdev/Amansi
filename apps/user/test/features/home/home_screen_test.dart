import 'package:user_app/features/user_auth/presentation/providers/session_provider.dart';
import 'package:user_app/features/home/presentation/widgets/scan_invitation_button.dart';
import 'package:user_app/features/referrals/presentation/providers/invitation_scanner_builder_provider.dart';
import 'package:user_app/features/referrals/presentation/screens/scan_invitation_screen.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:user_app/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:user_app/app/shell_providers.dart';
import 'package:user_app/core/config/env_config.dart';
import 'package:user_app/core/providers/env_config_provider.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/core/widgets/error_retry_view.dart';
import 'package:user_app/features/addresses/data/lat_lng.dart';
import 'package:user_app/features/addresses/data/location_permission_status.dart';
import 'package:user_app/features/addresses/presentation/providers/chosen_address_provider.dart';
import 'package:user_app/features/addresses/presentation/screens/address_list_screen.dart';
import 'package:user_app/features/home/data/category_dto.dart';
import 'package:user_app/features/home/data/preview_product_dto.dart';
import 'package:user_app/features/home/data/storefront_location_dto.dart';
import 'package:user_app/features/home/presentation/screens/home_screen.dart';
import 'package:user_app/features/home/presentation/widgets/home_header.dart';
import 'package:user_app/features/home/presentation/widgets/home_panel_corner_band.dart';
import 'package:user_app/features/reviews/data/rating_summary_dto.dart';
import 'package:user_app/features/restaurant/presentation/screens/restaurant_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../addresses/support/fakes.dart';
import '../notifications/support/fake_notifications_repository.dart';
import '../promotions/support/fake_promotions_repository.dart';
import '../cart/support/fakes.dart';
import '../restaurant/support/fakes.dart';
import 'support/fakes.dart';
import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_chat/testing.dart';
import 'package:user_app/features/home/presentation/widgets/chat_button.dart';
import '../../support/chat_test_overrides.dart';

Widget _harness({
  List<CategoryDto> categories = const [],
  List<StorefrontLocationDto> restaurants = const [],
  FakeAddressRepository? addressRepository,
  FakeCategoryRepository? categoryRepository,
  FakeStorefrontRepository? storefrontRepository,
  FakeNotificationsRepository? notifications,
  FakeChatApi? chatApi,
  FakeLocationService? locationService,
  List<Override> extraOverrides = const [],
}) {
  final categoryRepo = categoryRepository ?? (FakeCategoryRepository()..categories = categories);
  final storefrontRepo = storefrontRepository ?? (FakeStorefrontRepository()..locations = restaurants);
  return ProviderScope(
    overrides: [
      isSignedInProvider.overrideWithValue(true),
      ...chatTestOverrides(api: chatApi),
      ...extraOverrides,
      envConfigProvider.overrideWithValue(
        const EnvConfig(apiBaseUrl: 'http://localhost:8080', environment: 'test', placesApiKey: 'test-key'),
      ),
      addressRepositoryProvider.overrideWithValue(addressRepository ?? FakeAddressRepository()),
      selectedAddressStoreProvider.overrideWithValue(FakeSelectedAddressStore()),
      locationServiceProvider.overrideWithValue(locationService ?? FakeLocationService()),
      categoryRepositoryProvider.overrideWithValue(categoryRepo),
      storefrontRepositoryProvider.overrideWithValue(storefrontRepo),
      cartRepositoryProvider.overrideWithValue(FakeCartRepository()),
      promotionsRepositoryProvider.overrideWithValue(FakePromotionsRepository()),
      notificationsRepositoryProvider.overrideWithValue(notifications ?? (FakeNotificationsRepository()..unread = 0)),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const HomeScreen(),
    ),
  );
}

void main() {
  testWidgets('shows the current position in the header when the customer is away from the saved address', (
    tester,
  ) async {
    final addressRepository = FakeAddressRepository()
      ..addresses = [buildAddress(landmark: 'ACI 2000', isDefault: true)];
    final phone = FakeLocationService(
      permission: LocationPermissionStatus.granted,
      position: const LatLng(latitude: 12.58, longitude: -7.93),
    );
    await tester.pumpWidget(_harness(addressRepository: addressRepository, locationService: phone));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
    expect(find.text(l10n.currentPositionLabel), findsOneWidget);
    expect(find.text('ACI 2000'), findsNothing);
  });

  testWidgets('never shows the home address while the phone looks for its position', (tester) async {
    final addressRepository = FakeAddressRepository()
      ..addresses = [buildAddress(landmark: 'ACI 2000', isDefault: true)];
    final phone = FakeLocationService(
      permission: LocationPermissionStatus.granted,
      position: const LatLng(latitude: 12.58, longitude: -7.93),
    )..positionLatency = const Duration(seconds: 3);
    await tester.pumpWidget(_harness(addressRepository: addressRepository, locationService: phone));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('ACI 2000'), findsNothing);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
    expect(find.text(l10n.currentPositionLabel), findsOneWidget);
  });

  testWidgets('pull to refresh reads the phone position again', (tester) async {
    final storefront = FakeStorefrontRepository();
    final phone = FakeLocationService(permission: LocationPermissionStatus.granted);
    await tester.pumpWidget(_harness(storefrontRepository: storefront, locationService: phone));
    await tester.pumpAndSettle();

    phone.position = const LatLng(latitude: 12.58, longitude: -7.93);
    await tester.widget<AmansiRefreshableList>(find.byType(AmansiRefreshableList)).onRefresh();
    await tester.pumpAndSettle();

    expect(storefront.lastLatitude, 12.58);
  });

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
    expect(find.text(l10n.homeNoAddressLabel), findsOneWidget);
  });

  testWidgets('renders each category with its icon', (tester) async {
    await tester.pumpWidget(
      _harness(
        categories: const [CategoryDto(id: 'c1', name: 'Desserts', slug: 'desserts')],
        restaurants: [buildLocation()],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Desserts'), findsOneWidget);
    expect(find.byIcon(LucideIcons.iceCreamCone), findsOneWidget);
  });

  testWidgets('shows an empty-categories message when none exist', (tester) async {
    await tester.pumpWidget(_harness(restaurants: [buildLocation()]));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
    expect(find.text(l10n.allCategoriesEmptyMessage), findsOneWidget);
  });

  testWidgets('renders nearby restaurants from the storefront provider', (tester) async {
    await tester.pumpWidget(
      _harness(
        restaurants: const [
          StorefrontLocationDto(
            businessId: 'business-1',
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
            businessId: 'business-1',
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
    expect(find.text(l10n.openShopTitle), findsOneWidget);

    await tester.ensureVisible(find.text(l10n.changeDeliveryAddressAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.changeDeliveryAddressAction));
    await tester.pumpAndSettle();

    expect(find.byType(AddressListScreen), findsOneWidget);
  });

  testWidgets('without a restaurant nearby, only the empty message is shown', (tester) async {
    await tester.pumpWidget(
      _harness(
        categories: [const CategoryDto(id: 'cat-1', name: 'Pizza', slug: 'pizza')],
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
    expect(find.text(l10n.noNearbyRestaurantsMessage), findsOneWidget);
    expect(find.text('Pizza'), findsNothing);
    expect(find.byType(AmansiFilterChip), findsNothing);
    expect(find.text(l10n.nearbyRestaurantsTitle), findsNothing);
  });

  testWidgets('a restaurant card shows its dishes with their prices', (tester) async {
    await tester.pumpWidget(
      _harness(
        restaurants: [
          buildLocation(
            previewProducts: [
              PreviewProductDto(id: 'p-1', name: 'Yassa', price: xof(2500), imageUrl: 'https://img.test/1.png'),
              PreviewProductDto(id: 'p-2', name: 'Tiep', price: xof(3000), imageUrl: 'https://img.test/2.png'),
            ],
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Yassa'), findsOneWidget);
    expect(find.text('2,500 FCFA'), findsOneWidget);
    expect(find.text('Tiep'), findsOneWidget);
  });

  testWidgets('shows a retry button when categories fail to load', (tester) async {
    final categoryRepo = FakeCategoryRepository()..listError = Exception('boom');
    await tester.pumpWidget(_harness(categoryRepository: categoryRepo, restaurants: [buildLocation()]));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
    expect(find.byType(ErrorRetryView), findsOneWidget);

    categoryRepo.listError = null;
    categoryRepo.categories = [const CategoryDto(id: 'c1', name: 'Desserts', slug: 'desserts')];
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
        businessId: 'business-1',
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

  testWidgets('tapping the search bar sends the customer to Explore to search, without a keyboard here', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(tester.element(find.byType(HomeScreen)));

    await tester.tap(find.byType(TextField), warnIfMissed: false);
    await tester.pump();

    expect(container.read(shellTabProvider), ShellTab.explore);
    expect(container.read(exploreSearchRequestProvider), 1);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('the Search button does the same', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(tester.element(find.byType(HomeScreen)));

    await tester.tap(find.byKey(AmansiSearchBar.actionKey));
    await tester.pump();

    expect(container.read(shellTabProvider), ShellTab.explore);
  });

  testWidgets('the header is the green gradient with the location in white and a Search button', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));

    expect(find.text(l10n.searchAction), findsOneWidget);
    expect(find.text(l10n.searchRestaurantHint), findsOneWidget);
    final header = tester.widget<DecoratedBox>(
      find.descendant(of: find.byType(HomeHeader), matching: find.byType(DecoratedBox)).first,
    );
    final gradient = (header.decoration as BoxDecoration).gradient! as LinearGradient;
    expect(gradient.colors, [AmansiColors.primary, AmansiColors.primarySoft]);
  });

  testWidgets('categories are shown ten at a time in two rows, with dots when there are more', (tester) async {
    await tester.pumpWidget(
      _harness(
        categories: [for (var i = 1; i <= 12; i++) CategoryDto(id: 'c$i', name: 'Cat $i', slug: 'cat-$i')],
        restaurants: [buildLocation()],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cat 10'), findsOneWidget);
    expect(find.text('Cat 11'), findsNothing);
    expect(find.byKey(AmansiPagedGrid.dotsKey), findsOneWidget);
  });

  testWidgets('shows the filter chips and applies them to the restaurants', (tester) async {
    final closed = buildLocation(id: 'loc-2', availability: 'CLOSED');
    final storefrontRepo = FakeStorefrontRepository()..locations = [buildLocation(), closed];
    await tester.pumpWidget(_harness(storefrontRepository: storefrontRepo));
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
    expect(find.text('Chez Fatou'), findsNWidgets(2));

    await tester.tap(find.text(l10n.filterOpenNow));
    await tester.pumpAndSettle();

    expect(find.text('Chez Fatou'), findsOneWidget);
  });

  testWidgets('says nothing matches and clears the filters when asked', (tester) async {
    final storefrontRepo = FakeStorefrontRepository()..locations = [buildLocation(acceptsBookings: false)];
    await tester.pumpWidget(_harness(storefrontRepository: storefrontRepo));
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));

    await tester.drag(find.text(l10n.filterOpenNow), const Offset(-300, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.filterTableBooking));
    await tester.pumpAndSettle();
    expect(find.text(l10n.noRestaurantsMatchMessage), findsOneWidget);

    await tester.tap(find.text(l10n.clearFiltersAction));
    await tester.pumpAndSettle();

    expect(find.text('Chez Fatou'), findsOneWidget);
    expect(find.text(l10n.noRestaurantsMatchMessage), findsNothing);
  });

  testWidgets('a restaurant card shows its rating, distance, status and the table booking tag', (tester) async {
    final storefrontRepo = FakeStorefrontRepository()
      ..locations = [
        buildLocation(
          rating: const RatingSummaryDto(average: 4.7, count: 124),
          distanceMeters: 1200,
          acceptsBookings: true,
        ),
      ];
    await tester.pumpWidget(_harness(storefrontRepository: storefrontRepo));
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));

    expect(find.text('4.7'), findsOneWidget);
    expect(find.text(' (124)'), findsOneWidget);
    expect(find.text('1.2 km'), findsOneWidget);
    expect(find.text(l10n.openStatusLabel), findsOneWidget);
    expect(find.text(l10n.tableBookingTag), findsNWidgets(2));
    expect(
      find.descendant(of: find.byType(AmansiRestaurantCard), matching: find.text(l10n.tableBookingTag)),
      findsOneWidget,
    );
    expect(find.text('ACI 2000, Bamako'), findsOneWidget);
  });

  testWidgets('a closed restaurant shows when it opens', (tester) async {
    final storefrontRepo = FakeStorefrontRepository()..locations = [buildLocation(availability: 'CLOSED')];
    await tester.pumpWidget(_harness(storefrontRepository: storefrontRepo));
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));

    expect(find.text(l10n.closedStatusLabel), findsOneWidget);
    expect(tester.widget<AmansiStatusPill>(find.byType(AmansiStatusPill)).tone, AmansiStatusTone.negative);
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
      ..menu = buildMenu(location: buildLocation(canOrder: false, cannotOrderReason: 'LOCATION_CLOSED'));
    await tester.pumpWidget(_harness(storefrontRepository: storefrontRepo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Chez Fatou'));
    await tester.pumpAndSettle();

    expect(find.byType(RestaurantScreen), findsOneWidget);
  });

  testWidgets('the header shows only the short address on one line, never the name of the customer', (tester) async {
    final addressRepository = FakeAddressRepository()
      ..addresses = [
        buildAddress(
          landmark: 'Immeuble Kanté, près de la grande mosquée de Hamdallaye',
          street: 'Rue 120',
          city: 'Bamako',
          recipientName: 'Awa Traoré',
          isDefault: true,
        ),
      ];
    await tester.pumpWidget(_harness(addressRepository: addressRepository));
    await tester.pumpAndSettle();

    final label = tester.widget<Text>(find.text('Rue 120'));
    expect(find.textContaining('Immeuble Kanté'), findsNothing);
    expect(label.maxLines, 1);
    expect(label.overflow, TextOverflow.ellipsis);
    expect(find.text('Awa Traoré'), findsNothing);
  });

  testWidgets('a long address is cut with an ellipsis instead of wrapping or pushing the chat button away', (
    tester,
  ) async {
    final addressRepository = FakeAddressRepository()
      ..addresses = [buildAddress(landmark: 'A very long address ' * 12, isDefault: true)];
    await tester.pumpWidget(_harness(addressRepository: addressRepository));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final chat = tester.getTopRight(find.byType(AmansiCircleButton).last);
    expect(chat.dx, lessThanOrEqualTo(tester.view.physicalSize.width / tester.view.devicePixelRatio));
  });

  testWidgets('the chat button opens the messages with Naddina Support first', (tester) async {
    final chatApi = FakeChatApi()
      ..list = [chatConversation(id: 'support', isSupport: true), chatConversation(id: 'c-1')];
    await tester.pumpWidget(_harness(chatApi: chatApi));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(ChatButton));
    await tester.pumpAndSettle();

    expect(find.byType(ChatListScreen), findsOneWidget);
    expect(find.text('Naddina Support'), findsOneWidget);
  });

  testWidgets('the chat button shows how many messages are unread', (tester) async {
    await tester.pumpWidget(_harness(chatApi: FakeChatApi()..unread = 7));
    await tester.pumpAndSettle();

    expect(find.descendant(of: find.byKey(ChatButton.badgeKey), matching: find.text('7')), findsOneWidget);
  });

  testWidgets('the chat button shows no badge when nothing is unread', (tester) async {
    await tester.pumpWidget(_harness(chatApi: FakeChatApi()..unread = 0));
    await tester.pumpAndSettle();

    expect(find.byKey(ChatButton.badgeKey), findsNothing);
  });

  testWidgets('the bell opens the notifications and shows how many are unread', (tester) async {
    final notifications = FakeNotificationsRepository()..unread = 120;
    await tester.pumpWidget(_harness(notifications: notifications));
    await tester.pumpAndSettle();

    expect(find.text('99+'), findsOneWidget);
    await tester.tap(find.byType(AmansiCircleButton).first);
    await tester.pumpAndSettle();

    expect(find.byType(NotificationsScreen), findsOneWidget);
  });

  testWidgets('a plus button next to the bell opens the invitation scanner', (tester) async {
    await tester.pumpWidget(
      _harness(
        extraOverrides: [
          invitationScannerBuilderProvider.overrideWithValue(
            (context, onCode, onUnavailable) => const SizedBox.expand(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    final bell = tester.getCenter(find.byType(AmansiCircleButton).first);
    final plus = tester.getCenter(find.byKey(ScanInvitationButton.buttonKey));
    expect(plus.dx, greaterThan(bell.dx));
    expect((plus.dy - bell.dy).abs(), lessThan(1));
    expect(tester.getSize(find.byKey(ScanInvitationButton.buttonKey)), const Size(36, 36));

    await tester.tap(find.byKey(ScanInvitationButton.buttonKey));
    await tester.pumpAndSettle();

    expect(find.byType(ScanInvitationScreen), findsOneWidget);
  });

  testWidgets('no badge is drawn when everything was read', (tester) async {
    final notifications = FakeNotificationsRepository()..unread = 0;
    await tester.pumpWidget(_harness(notifications: notifications));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('unread-badge')), findsNothing);
  });

  testWidgets('the chat button is a 36 point circle and the search bar is a compact 36 points tall', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(AmansiCircleButton).last), const Size(36, 36));
    expect(tester.getSize(find.byType(AmansiSearchBar)).height, 36);
  });

  testWidgets('leaves a little room between the bell and chat buttons and the search bar', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    final buttonsBottom = tester.getBottomLeft(find.byType(AmansiCircleButton).last).dy;
    final searchTop = tester.getTopLeft(find.byType(AmansiSearchBar)).dy;

    expect(searchTop - buttonsBottom, greaterThanOrEqualTo(10));
  });

  testWidgets('the Search button text is small', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));

    expect(tester.widget<Text>(find.text(l10n.searchAction)).style?.fontSize, lessThanOrEqualTo(14));
  });

  group('the green strip behind the categories panel', () {
    Finder bandBox() => find.descendant(of: find.byType(HomePanelCornerBand), matching: find.byType(SizedBox));

    testWidgets('is not part of the scrolling content, so nothing green moves while refreshing', (tester) async {
      await tester.pumpWidget(_harness());
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(AmansiRefreshableList),
          matching: find.byWidgetPredicate(
            (widget) => widget is ColoredBox && widget.color == AmansiColors.primarySoft,
          ),
        ),
        findsNothing,
      );
      expect(tester.getSize(bandBox()).height, 24);
    });
  });
}
