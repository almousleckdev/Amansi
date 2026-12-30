import 'package:amansi_network/amansi_network.dart';
import 'package:vendor_app/features/registration/data/business_category.dart';
import 'package:vendor_app/features/registration/data/registration_repository.dart';
import 'package:vendor_app/features/registration/data/restaurant_address.dart';
import 'package:vendor_app/features/registration/data/restaurant_application.dart';

class FakeRegistrationRepository implements RegistrationRepository {
  static const tokens = TokenPair(accessToken: 'registered', refreshToken: 'registered-refresh');
  static const meals = BusinessCategory(
    id: 'meals',
    name: 'Repas',
    businessTypes: ['RESTAURANT'],
    children: [BusinessCategory(id: 'pizza', name: 'Pizza')],
  );
  static const drinks = BusinessCategory(id: 'drinks', name: 'Boissons', businessTypes: ['COFFEE_SHOP']);

  ApiException? categoriesFailure;
  ApiException? registrationFailure;
  ApiException? addressFailure;
  final List<(RestaurantApplication, String, String)> applications = [];
  final List<(RestaurantAddress, String)> addresses = [];

  @override
  Future<List<BusinessCategory>> categories() async {
    if (categoriesFailure case final failure?) throw failure;
    return const [drinks, meals];
  }

  @override
  Future<TokenPair> register(
    RestaurantApplication application, {
    required String password,
    required String onboardingToken,
  }) async {
    if (registrationFailure case final failure?) throw failure;
    applications.add((application, password, onboardingToken));
    return tokens;
  }

  @override
  Future<void> saveAddress(RestaurantAddress address, {required String accessToken}) async {
    if (addressFailure case final failure?) throw failure;
    addresses.add((address, accessToken));
  }
}
