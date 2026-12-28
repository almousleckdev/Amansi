import 'social_provider.dart';

class SocialSignInFailedException implements Exception {
  const SocialSignInFailedException(this.provider, this.cause);

  final SocialProvider provider;
  final Object cause;

  @override
  String toString() => 'SocialSignInFailedException(${provider.name}): $cause';
}
