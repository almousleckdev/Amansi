import 'token_pair.dart';

sealed class OAuthResult {
  const OAuthResult();

  factory OAuthResult.fromJson(Map<String, dynamic> json) {
    if (json['phoneVerificationRequired'] == true) {
      return OAuthPhoneVerificationRequired(json['verificationToken'] as String);
    }
    return OAuthAuthenticated(TokenPair(
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String,
    ));
  }
}

class OAuthAuthenticated extends OAuthResult {
  const OAuthAuthenticated(this.tokenPair);

  final TokenPair tokenPair;
}

class OAuthPhoneVerificationRequired extends OAuthResult {
  const OAuthPhoneVerificationRequired(this.verificationToken);

  final String verificationToken;
}
