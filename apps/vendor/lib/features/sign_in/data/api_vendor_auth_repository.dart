import 'package:amansi_network/amansi_network.dart';

import 'vendor_auth_repository.dart';
import 'vendor_sign_in.dart';

class ApiVendorAuthRepository implements VendorAuthRepository {
  const ApiVendorAuthRepository(this._client);

  static const _device = 'PHONE';
  static final _root = '${ApiActor.vendor.apiRoot}/auth';

  final ApiClient _client;

  @override
  Future<void> requestCode(String phoneNumber) =>
      _client.post('$_root/otp/request', data: {'phoneNumber': phoneNumber});

  @override
  Future<VendorSignIn> verifyCode(String phoneNumber, String code) =>
      _authenticate('otp/verify', {'phoneNumber': phoneNumber, 'code': code});

  @override
  Future<VendorSignIn> signInWithPassword(String phoneNumber, String password) =>
      _authenticate('password/login', {'phoneNumber': phoneNumber, 'password': password});

  @override
  Future<void> deleteAccount(String onboardingToken) =>
      _client.post('$_root/account/delete', data: const <String, dynamic>{}, bearerToken: onboardingToken);

  @override
  Future<void> logout(String accessToken) => _client.post('$_root/logout', bearerToken: accessToken);

  Future<VendorSignIn> _authenticate(String path, Map<String, String> credentials) async {
    final response = await _client.post('$_root/$path', data: {...credentials, 'device': _device});
    final body = response.data as Map<String, dynamic>;
    return body['linkedToBusiness'] == true
        ? VendorSignIn.linked(TokenPair.fromJson(body))
        : VendorSignIn.withoutRestaurant(body['onboardingToken'] as String);
  }
}
