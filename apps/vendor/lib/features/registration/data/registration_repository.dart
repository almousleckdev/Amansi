import 'package:amansi_network/amansi_network.dart';

import '../../restaurant/data/new_location.dart';
import 'business_category.dart';
import 'restaurant_application.dart';

abstract interface class RegistrationRepository {
  Future<List<BusinessCategory>> categories();

  Future<TokenPair> register(
    RestaurantApplication application, {
    required String password,
    required String onboardingToken,
  });

  Future<void> saveAddress(NewLocation location, {required String accessToken});
}
