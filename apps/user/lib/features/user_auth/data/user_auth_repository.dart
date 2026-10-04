import '../../../core/network/api_client.dart';
import 'oauth_result.dart';
import 'token_pair.dart';

class UserAuthRepository {
  UserAuthRepository(this._client);

  final ApiClient _client;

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

  Future<OAuthResult> authenticateWithGoogle(String idToken) async {
    final response = await _client.post('/api/v1/customer/auth/google', data: {'idToken': idToken});
    return OAuthResult.fromJson(response.data as Map<String, dynamic>);
  }

  Future<OAuthResult> authenticateWithApple(String idToken) async {
    final response = await _client.post('/api/v1/customer/auth/apple', data: {'idToken': idToken});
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

  Future<TokenPair> createInitialPassword(String phoneNumber, String password) async {
    final response = await _client.post(
      '/api/v1/customer/auth/password/create-initial',
      data: {'phoneNumber': phoneNumber, 'password': password},
    );
    return TokenPair.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> changePassword(String currentPassword, String newPassword, String accessToken) async {
    await _client.post(
      '/api/v1/customer/auth/password/change',
      data: {'currentPassword': currentPassword, 'newPassword': newPassword},
      bearerToken: accessToken,
    );
  }

  Future<void> setPassword(String password, String accessToken) async {
    await _client.post(
      '/api/v1/customer/auth/password/set',
      data: {'password': password},
      bearerToken: accessToken,
    );
  }
}
