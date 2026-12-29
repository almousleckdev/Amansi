import 'package:amansi_network/amansi_network.dart';
import 'package:vendor_app/features/sign_in/data/vendor_auth_repository.dart';

class FakeVendorAuthRepository implements VendorAuthRepository {
  static const tokens = TokenPair(accessToken: 'access', refreshToken: 'refresh');

  bool linked = true;
  ApiException? failure;
  final List<String> codeRequests = [];
  final List<(String, String)> attempts = [];
  final List<String> loggedOut = [];

  void _failIfAsked() {
    if (failure case final failure?) throw failure;
  }

  Future<TokenPair?> _answer(String phoneNumber, String secret) async {
    attempts.add((phoneNumber, secret));
    _failIfAsked();
    return linked ? tokens : null;
  }

  @override
  Future<void> requestCode(String phoneNumber) async {
    _failIfAsked();
    codeRequests.add(phoneNumber);
  }

  @override
  Future<TokenPair?> verifyCode(String phoneNumber, String code) => _answer(phoneNumber, code);

  @override
  Future<TokenPair?> signInWithPassword(String phoneNumber, String password) => _answer(phoneNumber, password);

  @override
  Future<void> logout(String accessToken) async {
    loggedOut.add(accessToken);
    _failIfAsked();
  }
}
