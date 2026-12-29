import 'package:amansi_network/amansi_network.dart';

part 'o_auth_authenticated.dart';
part 'o_auth_phone_verification_required.dart';

sealed class OAuthResult {
  const OAuthResult();

  factory OAuthResult.fromJson(Map<String, dynamic> json) {
    if (json['phoneVerificationRequired'] == true) {
      return OAuthPhoneVerificationRequired(json['verificationToken'] as String);
    }
    return OAuthAuthenticated(
      TokenPair(accessToken: json['accessToken'] as String, refreshToken: json['refreshToken'] as String),
    );
  }
}
