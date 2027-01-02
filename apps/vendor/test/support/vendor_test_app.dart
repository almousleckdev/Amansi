import 'dart:io';

import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_chat/testing.dart';
import 'package:amansi_env_config/amansi_env_config.dart';
import 'package:amansi_live_tracking/amansi_live_tracking.dart';
import 'package:amansi_network/testing.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:amansi_push/testing.dart';
import 'package:amansi_realtime/testing.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vendor_app/app/app.dart';
import 'package:vendor_app/core/chat/vendor_chat_overrides.dart';
import 'package:vendor_app/core/providers/device_place_providers.dart';
import 'package:vendor_app/core/providers/document_picker_provider.dart';
import 'package:vendor_app/core/providers/env_config_provider.dart';
import 'package:vendor_app/core/providers/link_opener_provider.dart';
import 'package:vendor_app/core/providers/network_providers.dart';
import 'package:vendor_app/core/push/push_registration_provider.dart';
import 'package:vendor_app/core/session/session_controller.dart';
import 'package:vendor_app/features/table_cards/presentation/providers/cards_document_builder_provider.dart';
import 'package:vendor_app/features/table_cards/presentation/providers/document_printer_provider.dart';

import 'fake_booking_repository.dart';
import 'fake_booking_setup_repository.dart';
import 'fake_business_profile_repository.dart';
import 'fake_customer_repository.dart';
import 'fake_delivery_repository.dart';
import 'fake_document_picker.dart';
import 'fake_document_printer.dart';
import 'fake_location_repository.dart';
import 'fake_loyalty_repository.dart';
import 'fake_menu_repository.dart';
import 'fake_money_repository.dart';
import 'fake_notifications_repository.dart';
import 'fake_offer_repository.dart';
import 'fake_order_repository.dart';
import 'fake_order_rider_repository.dart';
import 'fake_party_repository.dart';
import 'fake_place_search.dart';
import 'fake_registration_repository.dart';
import 'fake_review_repository.dart';
import 'fake_table_service_repository.dart';
import 'fake_team_repository.dart';
import 'fake_vendor_account_repository.dart';
import 'fake_vendor_auth_repository.dart';
import 'fixed_location_service.dart';
import 'test_orders.dart';

class VendorTestApp {
  VendorTestApp({bool signedIn = false})
    : tokens = signedIn ? FakeAuthTokenStore(accessToken: 'access', refreshToken: 'refresh') : FakeAuthTokenStore();

  final FakeAuthTokenStore tokens;
  final FakeVendorAuthRepository auth = FakeVendorAuthRepository();
  final FakeVendorAccountRepository account = FakeVendorAccountRepository();
  final FakeOrderRepository orders = FakeOrderRepository();
  final FakeDeliveryRepository deliveries = FakeDeliveryRepository();
  final FixedLocationService phoneLocation = FixedLocationService();
  Map<String, Object> preferences = {};
  final FakeMenuRepository menu = FakeMenuRepository();
  final FakeLocationRepository locations = FakeLocationRepository();
  final FakeBusinessProfileRepository profile = FakeBusinessProfileRepository();
  final FakeMoneyRepository money = FakeMoneyRepository();
  final FakeBookingRepository bookings = FakeBookingRepository();
  final FakePartyRepository parties = FakePartyRepository();
  final FakeBookingSetupRepository bookingSetup = FakeBookingSetupRepository();
  final FakeTableServiceRepository tables = FakeTableServiceRepository();
  final FakeDocumentPrinter printer = FakeDocumentPrinter();
  final FakeReviewRepository reviews = FakeReviewRepository();
  final FakeOfferRepository offers = FakeOfferRepository();
  final FakeNotificationsRepository notifications = FakeNotificationsRepository();
  final FakeLoyaltyRepository loyalty = FakeLoyaltyRepository();
  final FakeCustomerRepository customers = FakeCustomerRepository();
  final FakeTeamRepository team = FakeTeamRepository();
  final FakeOrderRiderRepository riders = FakeOrderRiderRepository();
  final FakeTopicConnection riderConnection = FakeTopicConnection();
  TrackingMapData? riderMap;
  final FakeRegistrationRepository registration = FakeRegistrationRepository();
  final FakeDocumentPicker documents = FakeDocumentPicker(Directory.systemTemp.createTempSync('registration'));
  final FakePushGateway push = FakePushGateway();
  final FakePushTokenApi pushTokens = FakePushTokenApi();
  final FakeAlertPresenter alerts = FakeAlertPresenter();
  final FakeChatApi chat = FakeChatApi();
  final FakeChatSocket chatSocket = FakeChatSocket();
  final List<Uri> openedLinks = [];
  DateTime now = noon;
  bool inForeground = true;

  Future<void> open(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(preferences);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...vendorChatOverrides(),
          chatApiProvider.overrideWithValue(chat),
          chatSocketProvider.overrideWithValue(chatSocket),
          envConfigProvider.overrideWithValue(const EnvConfig(apiBaseUrl: 'http://localhost:8080')),
          authTokenStoreProvider.overrideWithValue(tokens),
          vendorAuthRepositoryProvider.overrideWithValue(auth),
          vendorAccountRepositoryProvider.overrideWithValue(account),
          orderRepositoryProvider.overrideWithValue(orders),
          deliveryRepositoryProvider.overrideWithValue(deliveries),
          menuRepositoryProvider.overrideWithValue(menu),
          locationRepositoryProvider.overrideWithValue(locations),
          businessProfileRepositoryProvider.overrideWithValue(profile),
          moneyRepositoryProvider.overrideWithValue(money),
          bookingRepositoryProvider.overrideWithValue(bookings),
          partyRepositoryProvider.overrideWithValue(parties),
          bookingSetupRepositoryProvider.overrideWithValue(bookingSetup),
          tableServiceRepositoryProvider.overrideWithValue(tables),
          documentPrinterProvider.overrideWithValue(printer),
          cardsDocumentBuilderProvider.overrideWithValue(printer.build),
          reviewRepositoryProvider.overrideWithValue(reviews),
          offerRepositoryProvider.overrideWithValue(offers),
          notificationsRepositoryProvider.overrideWithValue(notifications),
          loyaltyRepositoryProvider.overrideWithValue(loyalty),
          customerRepositoryProvider.overrideWithValue(customers),
          teamRepositoryProvider.overrideWithValue(team),
          registrationRepositoryProvider.overrideWithValue(registration),
          documentPickerProvider.overrideWithValue(documents),
          deviceLocationProvider.overrideWithValue(phoneLocation),
          placeSearchProvider.overrideWithValue(FakePlaceSearch()),
          orderRiderRepositoryProvider.overrideWithValue(riders),
          riderTopicConnectionProvider.overrideWith((ref, deliveryId) => riderConnection),
          trackingMapBuilderProvider.overrideWithValue((data) {
            riderMap = data;
            return const SizedBox.expand();
          }),
          pushGatewayProvider.overrideWithValue(push),
          alertPresenterProvider.overrideWithValue(alerts),
          pushRegistrationProvider.overrideWithValue(PushRegistration(gateway: push, api: pushTokens)),
          clockProvider.overrideWithValue(() => now),
          appInForegroundProvider.overrideWithValue(() => inForeground),
          linkOpenerProvider.overrideWithValue((uri) async {
            openedLinks.add(uri);
            return true;
          }),
        ],
        child: const VendorApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  bool knowsUnreadMessages(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(VendorApp))).exists(chatUnreadProvider);

  void expireSession(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(VendorApp))).read(sessionProvider.notifier).expire();
}
