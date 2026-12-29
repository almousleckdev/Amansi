import 'package:amansi_network/amansi_network.dart';

abstract interface class VendorAuthRepository {
  Future<void> requestCode(String phoneNumber);

  Future<TokenPair?> verifyCode(String phoneNumber, String code);

  Future<TokenPair?> signInWithPassword(String phoneNumber, String password);

  Future<void> logout(String accessToken);
}
