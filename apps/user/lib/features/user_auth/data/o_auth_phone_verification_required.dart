part of 'oauth_result.dart';

class OAuthPhoneVerificationRequired extends OAuthResult {
  const OAuthPhoneVerificationRequired(this.verificationToken);

  final String verificationToken;
}
