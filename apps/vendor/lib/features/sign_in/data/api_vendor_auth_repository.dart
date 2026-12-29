import 'package:amansi_network/amansi_network.dart';

import 'vendor_auth_repository.dart';

class ApiVendorAuthRepository implements VendorAuthRepository {
  const ApiVendorAuthRepository(this._client);

  static const _device = 'PHONE';
  static final _root = '${ApiActor.vendor.apiRoot}/auth';

  final ApiClient _client;

  @override
  Future<void> requestCode(String phoneNumber) =>
      _client.post('$_root/otp/request', data: {'phoneNumber': phoneNumber});

  @override
  Future<TokenPair?> verifyCode(String phoneNumber, String code) =>
      _authenticate('otp/verify', {'phoneNumber': phoneNumber, 'code': code});

  @override
  Future<TokenPair?> signInWithPassword(String phoneNumber, String password) =>
      _authenticate('password/login', {'phoneNumber': phoneNumber, 'password': password});

  @override
  Future<void> logout(String accessToken) => _client.post('$_root/logout', bearerToken: accessToken);

  Future<TokenPair?> _authenticate(String path, Map<String, String> credentials) async {
    final response = await _client.post('$_root/$path', data: {...credentials, 'device': _device});
    final body = response.data as Map<String, dynamic>;
    return body['linkedToBusiness'] == true ? TokenPair.fromJson(body) : null;
  }
}
