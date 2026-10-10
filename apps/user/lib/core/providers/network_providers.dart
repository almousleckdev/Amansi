import '../../features/referrals/data/referral_repository.dart';
import '../../features/footprint/data/footprint_repository.dart';
import '../../features/tips/data/tip_repository.dart';
import '../../features/wishlist/data/wishlist_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../platform/app_identity_headers.dart';
import '../platform/device_app_identity_headers.dart';
import '../../features/feedback/data/feedback_repository.dart';
import '../../features/pricing/data/pricing_repository.dart';
import '../../features/promotions/data/promotions_repository.dart';
import '../../features/notifications/data/notifications_repository.dart';
import '../../features/addresses/data/address_repository.dart';
import '../../features/addresses/data/location_service.dart';
import '../../features/addresses/data/geolocator_location_service.dart';
import '../../features/addresses/data/place_autocomplete_service.dart';
import '../../features/booking/data/booking_repository.dart';
import '../../features/cart/data/cart_repository.dart';
import '../../features/checkout/data/checkout_repository.dart';
import '../../features/home/data/category_repository.dart';
import '../../features/home/data/storefront_repository.dart';
import '../../features/orders/application/order_reorder_service.dart';
import '../../features/orders/data/delivery_tracking_repository.dart';
import '../../features/orders/data/order_repository.dart';
import '../../features/orders/data/order_review_repository.dart';
import '../../features/payment/data/payment_repository.dart';
import '../../features/profile/data/customer_profile_repository.dart';
import '../../features/reviews/data/review_repository.dart';
import '../../features/user_auth/data/user_auth_repository.dart';
import '../../features/user_auth/data/social_sign_in_service.dart';
import '../session/session_restarter_provider.dart';
import '../network/api_client.dart';
import '../network/auth_interceptor.dart';
import '../network/auth_token_store.dart';
import 'env_config_provider.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  final env = ref.watch(envConfigProvider);
  final client = ApiClient(baseUrl: env.apiBaseUrl);
  client.dio.interceptors.add(
    AuthInterceptor(
      dio: client.dio,
      tokenStore: ref.watch(authTokenStoreProvider),
      onSessionExpired: () => ref.read(sessionRestarterProvider).restart(),
    ),
  );
  return client;
});

final authTokenStoreProvider = Provider<AuthTokenStore>((ref) {
  return AuthTokenStore();
});

final userAuthRepositoryProvider = Provider<UserAuthRepository>((ref) {
  return UserAuthRepository(ref.watch(apiClientProvider));
});

final socialSignInServiceProvider = Provider<SocialSignInService>((ref) {
  return SocialSignInService(serverClientId: ref.watch(envConfigProvider).googleServerClientId);
});

final addressRepositoryProvider = Provider<AddressRepository>((ref) {
  return AddressRepository(ref.watch(apiClientProvider));
});

final locationServiceProvider = Provider<LocationService>((ref) {
  return GeolocatorLocationService();
});

final appIdentityHeadersProvider = Provider<AppIdentityHeaders>((ref) {
  return DeviceAppIdentityHeaders();
});

final placeAutocompleteServiceProvider = Provider<PlaceAutocompleteService>((ref) {
  final env = ref.watch(envConfigProvider);
  return PlaceAutocompleteService(apiKey: env.placesApiKey, identity: ref.watch(appIdentityHeadersProvider));
});

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(ref.watch(apiClientProvider));
});

final referralRepositoryProvider = Provider<ReferralRepository>((ref) {
  return ReferralRepository(ref.watch(apiClientProvider));
});

final wishlistRepositoryProvider = Provider<WishlistRepository>((ref) {
  return WishlistRepository(ref.watch(apiClientProvider));
});

final tipRepositoryProvider = Provider<TipRepository>((ref) {
  return TipRepository(ref.watch(apiClientProvider));
});

final footprintRepositoryProvider = Provider<FootprintRepository>((ref) {
  return FootprintRepository(ref.watch(apiClientProvider));
});

final storefrontRepositoryProvider = Provider<StorefrontRepository>((ref) {
  return StorefrontRepository(ref.watch(apiClientProvider));
});

final customerProfileRepositoryProvider = Provider<CustomerProfileRepository>((ref) {
  return CustomerProfileRepository(ref.watch(apiClientProvider));
});

final cartRepositoryProvider = Provider<CartRepository>((ref) {
  return CartRepository(ref.watch(apiClientProvider));
});

final feedbackRepositoryProvider = Provider<FeedbackRepository>((ref) {
  return FeedbackRepository(ref.watch(apiClientProvider));
});

final notificationsRepositoryProvider = Provider<NotificationsRepository>((ref) {
  return NotificationsRepository(ref.watch(apiClientProvider));
});

final promotionsRepositoryProvider = Provider<PromotionsRepository>((ref) {
  return PromotionsRepository(ref.watch(apiClientProvider));
});

final pricingRepositoryProvider = Provider<PricingRepository>((ref) {
  return PricingRepository(ref.watch(apiClientProvider));
});

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  return ReviewRepository(ref.watch(apiClientProvider));
});

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepository(ref.watch(apiClientProvider));
});

final checkoutRepositoryProvider = Provider<CheckoutRepository>((ref) {
  return CheckoutRepository(ref.watch(apiClientProvider));
});

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository(ref.watch(apiClientProvider));
});

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepository(ref.watch(apiClientProvider));
});

final orderReviewRepositoryProvider = Provider<OrderReviewRepository>((ref) {
  return OrderReviewRepository(ref.watch(apiClientProvider));
});

final deliveryTrackingRepositoryProvider = Provider<DeliveryTrackingRepository>((ref) {
  return DeliveryTrackingRepository(ref.watch(apiClientProvider));
});

final orderReorderServiceProvider = Provider<OrderReorderService>((ref) {
  return OrderReorderService(ref.watch(cartRepositoryProvider));
});
