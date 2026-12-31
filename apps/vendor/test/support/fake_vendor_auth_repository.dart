import 'package:amansi_network/amansi_network.dart';
import 'package:vendor_app/features/sign_in/data/vendor_auth_repository.dart';
import 'package:vendor_app/features/sign_in/data/vendor_sign_in.dart';

class FakeVendorAuthRepository implements VendorAuthRepository {
  static const tokens = TokenPair(accessToken: 'access', refreshToken: 'refresh');

  static const onboardingToken = 'onboarding';

  bool linked = true;
  ApiException? failure;
  final List<String> codeRequests = [];
  final List<(String, String)> attempts = [];
  final List<String> loggedOut = [];
  final List<String> deletions = [];

  void _failIfAsked() {
    if (failure case final failure?) throw failure;
  }

  Future<VendorSignIn> _answer(String phoneNumber, String secret) async {
    attempts.add((phoneNumber, secret));
    _failIfAsked();
    return linked ? const VendorSignIn.linked(tokens) : const VendorSignIn.withoutRestaurant(onboardingToken);
  }

  @override
  Future<void> requestCode(String phoneNumber) async {
    _failIfAsked();
    codeRequests.add(phoneNumber);
  }

  @override
  Future<VendorSignIn> verifyCode(String phoneNumber, String code) => _answer(phoneNumber, code);

  @override
  Future<VendorSignIn> signInWithPassword(String phoneNumber, String password) => _answer(phoneNumber, password);

  @override
  Future<void> deleteAccount(String onboardingToken) async {
    _failIfAsked();
    deletions.add(onboardingToken);
  }

  @override
  Future<void> logout(String accessToken) async {
    loggedOut.add(accessToken);
    _failIfAsked();
  }
}
