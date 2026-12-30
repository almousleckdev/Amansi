import 'package:amansi_network/amansi_network.dart';

import 'business_category.dart';
import 'restaurant_address.dart';
import 'restaurant_application.dart';

abstract interface class RegistrationRepository {
  Future<List<BusinessCategory>> categories();

  Future<TokenPair> register(
    RestaurantApplication application, {
    required String password,
    required String onboardingToken,
  });

  Future<void> saveAddress(RestaurantAddress address, {required String accessToken});
}
