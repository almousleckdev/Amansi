import '../../../core/network/api_client.dart';
import '../../profile/data/customer_profile_dto.dart';
import 'oauth_result.dart';
import 'social_provider.dart';
import 'token_pair.dart';

class UserAuthRepository {
  UserAuthRepository(this._client);

  final ApiClient _client;

  Future<void> logout(String accessToken) async {
    await _client.post('/api/v1/customer/auth/logout', bearerToken: accessToken);
  }

  Future<void> requestOtp(String phoneNumber) async {
    await _client.post('/api/v1/customer/auth/otp/request', data: {'phoneNumber': phoneNumber});
  }

  Future<TokenPair> verifyOtp(String phoneNumber, String code) async {
    final response = await _client.post(
      '/api/v1/customer/auth/otp/verify',
      data: {'phoneNumber': phoneNumber, 'code': code},
    );
    return TokenPair.fromJson(response.data as Map<String, dynamic>);
  }

  Future<OAuthResult> authenticateWithSocial(SocialProvider provider, String idToken) async {
    final response = await _client.post('/api/v1/customer/auth/${provider.name}', data: {'idToken': idToken});
    return OAuthResult.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> requestLinkPhoneOtp(String phoneNumber, String verificationToken) async {
    await _client.post(
      '/api/v1/customer/auth/verify-phone/otp/request',
      data: {'phoneNumber': phoneNumber},
      bearerToken: verificationToken,
    );
  }

  Future<TokenPair> completePhoneLink(String phoneNumber, String code, String verificationToken) async {
    final response = await _client.post(
      '/api/v1/customer/auth/verify-phone/otp/verify',
      data: {'phoneNumber': phoneNumber, 'code': code},
      bearerToken: verificationToken,
    );
    return TokenPair.fromJson(response.data as Map<String, dynamic>);
  }

  Future<TokenPair> loginWithPassword(String phoneNumber, String password) async {
    final response = await _client.post(
      '/api/v1/customer/auth/password/login',
      data: {'phoneNumber': phoneNumber, 'password': password},
    );
    return TokenPair.fromJson(response.data as Map<String, dynamic>);
  }

  Future<bool> hasPassword(String accessToken) async {
    final response = await _client.get('/api/v1/customer/account/profile', bearerToken: accessToken);
    return CustomerProfileDto.fromJson(response.data as Map<String, dynamic>).hasPassword;
  }

  Future<void> changePassword(String currentPassword, String newPassword, String accessToken) async {
    await _client.post(
      '/api/v1/customer/auth/password/change',
      data: {'currentPassword': currentPassword, 'newPassword': newPassword},
      bearerToken: accessToken,
    );
  }

  Future<void> setPassword(String password, String accessToken) async {
    await _client.post('/api/v1/customer/auth/password/set', data: {'password': password}, bearerToken: accessToken);
  }
}
