part of 'oauth_result.dart';

class OAuthAuthenticated extends OAuthResult {
  const OAuthAuthenticated(this.tokenPair);

  final TokenPair tokenPair;
}
