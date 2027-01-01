import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_chat/testing.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_order_progress/amansi_order_progress.dart';
import 'package:amansi_order_progress/testing.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:amansi_push/testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_app/app/app_shell.dart';
import 'package:user_app/app/shell_providers.dart';
import 'package:user_app/core/config/env_config.dart';
import 'package:user_app/core/order_progress/order_progress_api_provider.dart';
import 'package:user_app/core/order_progress/order_progress_display_provider.dart';
import 'package:user_app/core/providers/env_config_provider.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/core/push/push_preference.dart';
import 'package:user_app/features/addresses/presentation/providers/chosen_address_provider.dart';
import 'package:user_app/features/booking/presentation/screens/booking_screen.dart';
import 'package:user_app/features/cart/presentation/screens/cart_screen.dart';
import 'package:user_app/features/explore/presentation/screens/explore_screen.dart';
import 'package:user_app/features/home/presentation/screens/home_screen.dart';
import 'package:user_app/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:user_app/features/orders/presentation/screens/order_tracking_screen.dart';
import 'package:user_app/features/orders/presentation/screens/orders_screen.dart';
import 'package:user_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:user_app/features/referrals/presentation/screens/invite_friends_screen.dart';
import 'package:user_app/features/restaurant/presentation/screens/restaurant_screen.dart';
import 'package:user_app/features/user_auth/presentation/providers/session_provider.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../features/addresses/support/fakes.dart';
import '../features/booking/support/fakes.dart';
import '../features/cart/support/fakes.dart';
import '../features/checkout/support/fakes.dart';
import '../features/home/support/fakes.dart';
import '../features/notifications/support/fake_notifications_repository.dart';
import '../features/orders/support/order_fakes.dart';
import '../features/profile/support/fakes.dart';
import '../features/promotions/support/fake_promotions_repository.dart';
import '../features/referrals/support/fake_referral_repository.dart';
import '../features/restaurant/support/fakes.dart';
import '../features/table_visit/support/fake_table_visit_repository.dart';
import '../support/chat_test_overrides.dart';
import '../support/fake_order_progress_api.dart';
import '../support/push_test_overrides.dart';

Widget _harness({
  FakeOrderProgressDisplay? progress,
  FakeBookingRepository? bookings,
  FakeCartRepository? cart,
  FakeStorefrontRepository? storefront,
  FakeOrderRepository? orders,
  FakePushGateway? pushGateway,
  FakePushTokenApi? pushApi,
  FakeNotificationsRepository? notifications,
  FakeChatApi? chatApi,
  FakeAlertPresenter? alerts,
}) {
  return ProviderScope(
    overrides: [
      isSignedInProvider.overrideWithValue(true),
      orderProgressApiProvider.overrideWithValue(FakeOrderProgressApi()),
      orderProgressDisplayProvider.overrideWithValue(progress ?? FakeOrderProgressDisplay()),
      bookingRepositoryProvider.overrideWithValue(bookings ?? FakeBookingRepository()),
      ...pushTestOverrides(gateway: pushGateway, api: pushApi, presenter: alerts),
      ...chatTestOverrides(api: chatApi),
      envConfigProvider.overrideWithValue(
        const EnvConfig(apiBaseUrl: 'http://localhost:8080', environment: 'test', placesApiKey: 'test-key'),
      ),
      addressRepositoryProvider.overrideWithValue(FakeAddressRepository()),
      selectedAddressStoreProvider.overrideWithValue(FakeSelectedAddressStore()),
      categoryRepositoryProvider.overrideWithValue(FakeCategoryRepository()),
      tableVisitRepositoryProvider.overrideWithValue(FakeTableVisitRepository()),
      storefrontRepositoryProvider.overrideWithValue(storefront ?? FakeStorefrontRepository()),
      locationServiceProvider.overrideWithValue(FakeLocationService()),
      customerProfileRepositoryProvider.overrideWithValue(FakeCustomerProfileRepository()),
      cartRepositoryProvider.overrideWithValue(cart ?? FakeCartRepository()),
      orderRepositoryProvider.overrideWithValue(orders ?? FakeOrderRepository()),
      deliveryTrackingRepositoryProvider.overrideWithValue(FakeDeliveryTrackingRepository()),
      promotionsRepositoryProvider.overrideWithValue(FakePromotionsRepository()),
      notificationsRepositoryProvider.overrideWithValue(notifications ?? (FakeNotificationsRepository()..unread = 0)),
      referralRepositoryProvider.overrideWithValue(FakeReferralRepository()),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const AppShell(),
    ),
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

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

  testWidgets('returning to the Orders tab fetches the order list again instead of showing a stale cache', (
    tester,
  ) async {
    final orders = FakeOrderRepository();
    await tester.pumpWidget(_harness(orders: orders));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(AppShell)));

    await tester.tap(find.text(l10n.ordersTabLabel));
    await tester.pumpAndSettle();
    final historyCallsAfterFirstVisit = orders.requestedSizes.where((size) => size == 50).length;

    await tester.tap(find.text(l10n.homeTabLabel));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.ordersTabLabel));
    await tester.pumpAndSettle();

    final historyCallsAfterSecondVisit = orders.requestedSizes.where((size) => size == 50).length;
    expect(historyCallsAfterSecondVisit, greaterThan(historyCallsAfterFirstVisit));
  });

  group('floating cart', () {
    FakeCartRepository filledCart() => FakeCartRepository()
      ..cart = buildCart(
        lines: [
          buildLine(id: 'l1', quantity: 2),
          buildLine(id: 'l2'),
        ],
      );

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

  testWidgets('a booking card that arrives while the app is open goes to the lock screen, not to an alert', (
    tester,
  ) async {
    final gateway = FakePushGateway();
    final alerts = FakeAlertPresenter();
    final progress = FakeOrderProgressDisplay();
    await tester.pumpWidget(_harness(pushGateway: gateway, alerts: alerts, progress: progress));
    await tester.pumpAndSettle();

    gateway.arrivalController.add(
      PushTap.fromData(const {
        'type': 'BOOKING_PROGRESS',
        'bookingId': 'b-1',
        'stage': 'TIME_TO_LEAVE',
        'percent': '0',
        'headline': "C'est l'heure de partir",
        'sound': 'true',
        'updatedAt': '1000',
      }),
    );
    await tester.pumpAndSettle();

    expect(progress.shown.single.target, (subject: ProgressSubject.booking, id: 'b-1'));
    expect(progress.shown.single.sounds, isTrue);
    expect(alerts.shown, isEmpty);
  });

  testWidgets('a tap on a booking reminder opens the booking', (tester) async {
    final gateway = FakePushGateway();
    final bookings = FakeBookingRepository()..bookings = [buildBooking()];
    await tester.pumpWidget(_harness(pushGateway: gateway, bookings: bookings));
    await tester.pumpAndSettle();

    gateway.tapController.add(const PushTap(type: 'BOOKING_TOMORROW', bookingId: 'b-1'));
    await tester.pumpAndSettle();

    expect(find.byType(BookingScreen), findsOneWidget);
  });

  testWidgets('a tap on a promotion nearby opens the restaurant', (tester) async {
    final gateway = FakePushGateway();
    await tester.pumpWidget(_harness(pushGateway: gateway));
    await tester.pumpAndSettle();

    gateway.tapController.add(PushTap.fromData(const {'type': 'PROMOTION_NEARBY', 'locationId': 'loc-9'}));
    for (var frame = 0; frame < 5; frame++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    expect(tester.widget<RestaurantScreen>(find.byType(RestaurantScreen)).locationId, 'loc-9');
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

  group('push notifications', () {
    testWidgets('registers the phone for pushes once the customer is in', (tester) async {
      final api = FakePushTokenApi();
      await tester.pumpWidget(_harness(pushApi: api));
      await tester.pumpAndSettle();

      expect(api.calls, ['register:token-1:ANDROID:en']);
    });

    testWidgets('does not register when the customer turned push off in the settings', (tester) async {
      SharedPreferences.setMockInitialValues({'amansi.push.enabled': false});
      final api = FakePushTokenApi();
      await tester.pumpWidget(_harness(pushApi: api));
      await tester.pumpAndSettle();

      expect(api.calls, isEmpty);
    });

    testWidgets('turning push off in the settings removes this phone from the pushes', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final api = FakePushTokenApi();
      await tester.pumpWidget(_harness(pushApi: api));
      await tester.pumpAndSettle();
      expect(api.calls, ['register:token-1:ANDROID:en']);

      final container = ProviderScope.containerOf(tester.element(find.byType(AppShell)));
      await container.read(pushPreferenceProvider.notifier).setEnabled(false);
      await tester.pumpAndSettle();

      expect(api.calls.last, 'unregister');
    });

    testWidgets('does not register when the customer refuses notifications', (tester) async {
      final gateway = FakePushGateway()..permission = false;
      final api = FakePushTokenApi();
      await tester.pumpWidget(_harness(pushGateway: gateway, pushApi: api));
      await tester.pumpAndSettle();

      expect(api.calls, isEmpty);
    });

    testWidgets('shows a system alert for a push that arrives while the app is open', (tester) async {
      final gateway = FakePushGateway();
      final alerts = FakeAlertPresenter();
      await tester.pumpWidget(_harness(pushGateway: gateway, alerts: alerts));
      await tester.pumpAndSettle();

      gateway.arrivalController.add(
        const PushTap(type: 'ORDER_ACCEPTED', title: 'Order accepted', body: 'The restaurant is on it'),
      );
      await tester.pumpAndSettle();

      expect(alerts.shown.single.title, 'Order accepted');
    });

    testWidgets('shows no alert while the customer has that chat open', (tester) async {
      final gateway = FakePushGateway();
      final alerts = FakeAlertPresenter();
      await tester.pumpWidget(_harness(pushGateway: gateway, alerts: alerts));
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(tester.element(find.byType(AppShell)));
      final open = container.listen(conversationProvider('c-1'), (_, _) {});
      addTearDown(open.close);

      gateway.arrivalController.add(const PushTap(type: 'CHAT_MESSAGE', conversationId: 'c-1', title: 'New message'));
      await tester.pump();
      gateway.arrivalController.add(const PushTap(type: 'CHAT_MESSAGE', conversationId: 'c-2', title: 'New message'));
      await tester.pump();

      expect(alerts.shown.map((alert) => alert.conversationId), ['c-2']);
      open.close();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(minutes: 2));
    });

    testWidgets('a push that arrives while the app is open refreshes the unread count', (tester) async {
      final gateway = FakePushGateway();
      final notifications = FakeNotificationsRepository();
      await tester.pumpWidget(_harness(pushGateway: gateway, notifications: notifications));
      await tester.pumpAndSettle();
      final before = notifications.unreadCountCalls;

      gateway.arrivalController.add(const PushTap(type: 'ORDER_ACCEPTED'));
      await tester.pumpAndSettle();

      expect(notifications.unreadCountCalls, greaterThan(before));
    });

    testWidgets('tapping a push about a new chat message opens that conversation', (tester) async {
      final gateway = FakePushGateway();
      final chat = FakeChatApi()..detail = chatConversation(id: 'chat-1', name: 'Le Jardin');
      await tester.pumpWidget(_harness(pushGateway: gateway, chatApi: chat));
      await tester.pumpAndSettle();

      gateway.tapController.add(const PushTap(type: 'CHAT_MESSAGE', conversationId: 'chat-1'));
      await tester.pumpAndSettle();

      expect(find.byType(ChatConversationScreen), findsOneWidget);
      expect(find.byType(NotificationsScreen), findsNothing);
    });

    testWidgets('tapping a missed call opens the conversation, to call back', (tester) async {
      final gateway = FakePushGateway();
      final chat = FakeChatApi()..detail = chatConversation(id: 'chat-1', name: 'Le Jardin');
      await tester.pumpWidget(_harness(pushGateway: gateway, chatApi: chat));
      await tester.pumpAndSettle();

      gateway.tapController.add(const PushTap(type: 'MISSED_CALL', conversationId: 'chat-1'));
      await tester.pumpAndSettle();

      expect(find.byType(ChatConversationScreen), findsOneWidget);
      expect(find.byType(NotificationsScreen), findsNothing);
    });

    testWidgets('tapping a push about an invitation opens Invite Friends', (tester) async {
      final gateway = FakePushGateway();
      final notifications = FakeNotificationsRepository()..unread = 3;
      await tester.pumpWidget(_harness(pushGateway: gateway, notifications: notifications));
      await tester.pumpAndSettle();

      for (final type in ['REFERRAL_UNLOCKED', 'REFERRAL_JOINED', 'REFERRAL_REWARDED']) {
        gateway.tapController.add(PushTap(type: type, notificationId: 'n-1'));
        await tester.pumpAndSettle();

        expect(find.byType(InviteFriendsScreen), findsOneWidget, reason: type);
        expect(find.byType(NotificationsScreen), findsNothing, reason: type);
        Navigator.of(tester.element(find.byType(InviteFriendsScreen))).pop();
        await tester.pumpAndSettle();
      }
      expect(notifications.markedRead, ['n-1', 'n-1', 'n-1']);
    });

    testWidgets('tapping a push about an order opens that order', (tester) async {
      final gateway = FakePushGateway();
      await tester.pumpWidget(_harness(pushGateway: gateway));
      await tester.pumpAndSettle();

      gateway.tapController.add(const PushTap(type: 'ORDER_ACCEPTED', orderId: 'order-1'));
      for (var frame = 0; frame < 5; frame++) {
        await tester.pump(const Duration(milliseconds: 200));
      }

      expect(tester.widget<OrderTrackingScreen>(find.byType(OrderTrackingScreen)).orderId, 'order-1');
      expect(find.byType(NotificationsScreen), findsNothing);
    });

    testWidgets('tapping a push opens the notifications', (tester) async {
      final gateway = FakePushGateway();
      await tester.pumpWidget(_harness(pushGateway: gateway));
      await tester.pumpAndSettle();

      gateway.tapController.add(const PushTap(type: 'ORDER_READY', notificationId: 'n-1'));
      await tester.pumpAndSettle();

      expect(find.byType(NotificationsScreen), findsOneWidget);
    });
  });
}
