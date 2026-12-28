import 'package:user_app/core/network/api_client.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/core/network/auth_token_store.dart';
import 'package:user_app/features/user_auth/data/user_auth_repository.dart';
import 'package:user_app/features/user_auth/data/oauth_result.dart';
import 'package:user_app/features/user_auth/data/social_provider.dart';
import 'package:user_app/features/user_auth/data/token_pair.dart';

class FakeAuthTokenStore extends AuthTokenStore {
  String? _accessToken;
  String? _refreshToken;

  @override
  Future<void> saveTokenPair({required String accessToken, required String refreshToken}) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
  }

  @override
  Future<String?> readAccessToken() async => _accessToken;

  @override
  Future<String?> readRefreshToken() async => _refreshToken;

  @override
  Future<void> clear() async {
    _accessToken = null;
    _refreshToken = null;
  }
}

class FakeUserAuthRepository extends UserAuthRepository {
  FakeUserAuthRepository() : super(ApiClient(baseUrl: 'http://unused.invalid'));

  ApiException? requestOtpError;
  ApiException? verifyOtpError;
  ApiException? passwordLoginError;
  String? lastRequestedOtpPhone;
  String? lastVerifiedCode;

  @override
  Future<void> requestOtp(String phoneNumber) async {
    lastRequestedOtpPhone = phoneNumber;
    if (requestOtpError != null) throw requestOtpError!;
  }

  @override
  Future<TokenPair> verifyOtp(String phoneNumber, String code) async {
    lastVerifiedCode = code;
    if (verifyOtpError != null) throw verifyOtpError!;
    return const TokenPair(accessToken: 'access-token', refreshToken: 'refresh-token');
  }

  @override
  Future<TokenPair> loginWithPassword(String phoneNumber, String password) async {
    if (passwordLoginError != null) throw passwordLoginError!;
    return const TokenPair(accessToken: 'access-token', refreshToken: 'refresh-token');
  }

  OAuthResult socialResult = const OAuthAuthenticated(
    TokenPair(accessToken: 'access-token', refreshToken: 'refresh-token'),
  );
  ApiException? socialError;
  ApiException? completeLinkError;
  ApiException? profileError;
  bool passwordIsSet = true;
  String? lastSocialIdToken;
  String? lastLinkedPhone;
  String? firstPassword;
  String? firstPasswordToken;

  @override
  Future<OAuthResult> authenticateWithSocial(SocialProvider provider, String idToken) async {
    lastSocialIdToken = idToken;
    if (socialError != null) throw socialError!;
    return socialResult;
  }

  @override
  Future<void> requestLinkPhoneOtp(String phoneNumber, String verificationToken) async {
    lastRequestedOtpPhone = phoneNumber;
  }

  @override
  Future<TokenPair> completePhoneLink(String phoneNumber, String code, String verificationToken) async {
    if (completeLinkError != null) throw completeLinkError!;
    lastLinkedPhone = phoneNumber;
    return const TokenPair(accessToken: 'linked-token', refreshToken: 'linked-refresh');
  }

  @override
  Future<bool> hasPassword(String accessToken) async {
    if (profileError != null) throw profileError!;
    return passwordIsSet;
  }

  @override
  Future<void> setPassword(String password, String accessToken) async {
    firstPassword = password;
    firstPasswordToken = accessToken;
  }

  String? changedFromPassword;
  String? changedToPassword;
  ApiException? changePasswordError;

  @override
  Future<void> changePassword(String currentPassword, String newPassword, String accessToken) async {
    if (changePasswordError != null) throw changePasswordError!;
    changedFromPassword = currentPassword;
    changedToPassword = newPassword;
  }
}
