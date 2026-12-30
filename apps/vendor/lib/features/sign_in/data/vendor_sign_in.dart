import 'package:amansi_network/amansi_network.dart';

class VendorSignIn {
  const VendorSignIn.linked(TokenPair this.tokens) : onboardingToken = null;

  const VendorSignIn.withoutRestaurant(String this.onboardingToken) : tokens = null;

  final TokenPair? tokens;
  final String? onboardingToken;
}
