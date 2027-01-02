import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/account/data/api_vendor_account_repository.dart';
import '../../features/account/data/vendor_account_repository.dart';
import '../../features/bookings/data/api_booking_repository.dart';
import '../../features/bookings/data/api_booking_setup_repository.dart';
import '../../features/bookings/data/api_party_repository.dart';
import '../../features/bookings/data/booking_repository.dart';
import '../../features/bookings/data/booking_setup_repository.dart';
import '../../features/bookings/data/party_repository.dart';
import '../../features/customers/data/api_customer_repository.dart';
import '../../features/customers/data/customer_repository.dart';
import '../../features/deliveries/data/api_delivery_repository.dart';
import '../../features/deliveries/data/delivery_repository.dart';
import '../../features/loyalty/data/api_loyalty_repository.dart';
import '../../features/loyalty/data/loyalty_repository.dart';
import '../../features/menu/data/api_menu_repository.dart';
import '../../features/menu/data/menu_repository.dart';
import '../../features/money/data/api_money_repository.dart';
import '../../features/money/data/money_repository.dart';
import '../../features/notifications/data/api_notifications_repository.dart';
import '../../features/notifications/data/notifications_repository.dart';
import '../../features/orders/data/api_order_repository.dart';
import '../../features/orders/data/order_repository.dart';
import '../../features/promotions/data/api_offer_repository.dart';
import '../../features/promotions/data/offer_repository.dart';
import '../../features/registration/data/api_registration_repository.dart';
import '../../features/registration/data/registration_repository.dart';
import '../../features/restaurant/data/api_business_profile_repository.dart';
import '../../features/restaurant/data/api_location_repository.dart';
import '../../features/restaurant/data/business_profile_repository.dart';
import '../../features/restaurant/data/location_repository.dart';
import '../../features/reviews/data/api_review_repository.dart';
import '../../features/reviews/data/review_repository.dart';
import '../../features/rider_tracking/data/api_order_rider_repository.dart';
import '../../features/rider_tracking/data/order_rider_repository.dart';
import '../../features/sign_in/data/api_vendor_auth_repository.dart';
import '../../features/sign_in/data/vendor_auth_repository.dart';
import '../../features/table_service/data/api_table_service_repository.dart';
import '../../features/table_service/data/table_service_repository.dart';
import '../../features/team/data/api_team_repository.dart';
import '../../features/team/data/team_repository.dart';
import '../session/session_controller.dart';
import 'auth_token_store_provider.dart';
import 'env_config_provider.dart';

export 'auth_token_store_provider.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient(baseUrl: ref.watch(envConfigProvider).apiBaseUrl);
  client.dio.interceptors.add(
    AuthInterceptor(
      actor: ApiActor.vendor,
      dio: client.dio,
      tokenStore: ref.watch(authTokenStoreProvider),
      onSessionExpired: () => ref.read(sessionProvider.notifier).expire(),
    ),
  );
  return client;
});

final requestIdGeneratorProvider = Provider<RequestIdGenerator>((ref) => RequestIdGenerator());

final vendorAuthRepositoryProvider = Provider<VendorAuthRepository>(
  (ref) => ApiVendorAuthRepository(ref.watch(apiClientProvider)),
);

final registrationRepositoryProvider = Provider<RegistrationRepository>(
  (ref) => ApiRegistrationRepository(ref.watch(apiClientProvider)),
);

final orderRepositoryProvider = Provider<OrderRepository>((ref) => ApiOrderRepository(ref.watch(apiClientProvider)));

final deliveryRepositoryProvider = Provider<DeliveryRepository>(
  (ref) => ApiDeliveryRepository(ref.watch(apiClientProvider)),
);

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => ApiNotificationsRepository(ref.watch(apiClientProvider)),
);

final locationRepositoryProvider = Provider<LocationRepository>(
  (ref) => ApiLocationRepository(ref.watch(apiClientProvider)),
);

final businessProfileRepositoryProvider = Provider<BusinessProfileRepository>(
  (ref) => ApiBusinessProfileRepository(ref.watch(apiClientProvider)),
);

final moneyRepositoryProvider = Provider<MoneyRepository>((ref) => ApiMoneyRepository(ref.watch(apiClientProvider)));

final teamRepositoryProvider = Provider<TeamRepository>((ref) => ApiTeamRepository(ref.watch(apiClientProvider)));

final menuRepositoryProvider = Provider<MenuRepository>((ref) => ApiMenuRepository(ref.watch(apiClientProvider)));

final bookingRepositoryProvider = Provider<BookingRepository>(
  (ref) => ApiBookingRepository(ref.watch(apiClientProvider)),
);

final partyRepositoryProvider = Provider<PartyRepository>((ref) => ApiPartyRepository(ref.watch(apiClientProvider)));

final bookingSetupRepositoryProvider = Provider<BookingSetupRepository>(
  (ref) => ApiBookingSetupRepository(ref.watch(apiClientProvider)),
);

final tableServiceRepositoryProvider = Provider<TableServiceRepository>(
  (ref) => ApiTableServiceRepository(ref.watch(apiClientProvider)),
);

final loyaltyRepositoryProvider = Provider<LoyaltyRepository>(
  (ref) => ApiLoyaltyRepository(ref.watch(apiClientProvider)),
);

final customerRepositoryProvider = Provider<CustomerRepository>(
  (ref) => ApiCustomerRepository(ref.watch(apiClientProvider)),
);

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) => ApiReviewRepository(ref.watch(apiClientProvider)));

final offerRepositoryProvider = Provider<OfferRepository>((ref) => ApiOfferRepository(ref.watch(apiClientProvider)));

final orderRiderRepositoryProvider = Provider<OrderRiderRepository>(
  (ref) => ApiOrderRiderRepository(ref.watch(apiClientProvider)),
);

final vendorAccountRepositoryProvider = Provider<VendorAccountRepository>(
  (ref) => ApiVendorAccountRepository(ref.watch(apiClientProvider)),
);
