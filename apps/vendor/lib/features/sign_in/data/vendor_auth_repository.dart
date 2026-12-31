import 'vendor_sign_in.dart';

abstract interface class VendorAuthRepository {
  Future<void> requestCode(String phoneNumber);

  Future<VendorSignIn> verifyCode(String phoneNumber, String code);

  Future<VendorSignIn> signInWithPassword(String phoneNumber, String password);

  Future<void> deleteAccount(String onboardingToken);

  Future<void> logout(String accessToken);
}
