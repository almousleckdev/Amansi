import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../../../core/network/api_error_kind.dart';
import '../../../core/network/api_exception.dart';
import 'social_provider.dart';
import 'social_sign_in_cancelled_exception.dart';
import 'social_sign_in_failed_exception.dart';

class SocialSignInService {
  SocialSignInService({String serverClientId = '', GoogleSignIn? googleSignIn})
    : _googleSignIn =
          googleSignIn ??
          GoogleSignIn(
            scopes: const ['email', 'profile'],
            serverClientId: serverClientId.isEmpty ? null : serverClientId,
          );

  final GoogleSignIn _googleSignIn;

  Future<String> idTokenFrom(SocialProvider provider) => switch (provider) {
    SocialProvider.google => _googleIdToken(),
    SocialProvider.apple => _appleIdToken(),
  };

  Future<String> _googleIdToken() async {
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) throw const SocialSignInCancelledException();
      final idToken = (await account.authentication).idToken;
      if (idToken == null) throw const SocialSignInFailedException(SocialProvider.google, 'no ID token returned');
      return idToken;
    } on PlatformException catch (error) {
      if (error.code == GoogleSignIn.kNetworkError) throw const ApiException(kind: ApiErrorKind.network);
      throw SocialSignInFailedException(SocialProvider.google, error);
    }
  }

  Future<String> _appleIdToken() async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: const [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
      );
      final idToken = credential.identityToken;
      if (idToken == null) throw const SocialSignInFailedException(SocialProvider.apple, 'no identity token returned');
      return idToken;
    } on SignInWithAppleAuthorizationException catch (error) {
      if (error.code == AuthorizationErrorCode.canceled) throw const SocialSignInCancelledException();
      throw SocialSignInFailedException(SocialProvider.apple, error);
    } on SignInWithAppleException catch (error) {
      throw SocialSignInFailedException(SocialProvider.apple, error);
    }
  }
}
