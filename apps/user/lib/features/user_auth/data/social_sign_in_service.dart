import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'social_sign_in_cancelled_exception.dart';

class SocialSignInService {
  SocialSignInService({String serverClientId = '', GoogleSignIn? googleSignIn})
    : _googleSignIn =
          googleSignIn ??
          GoogleSignIn(
            scopes: const ['email', 'profile'],
            serverClientId: serverClientId.isEmpty ? null : serverClientId,
          );

  final GoogleSignIn _googleSignIn;

  Future<String> signInWithGoogle() async {
    final account = await _googleSignIn.signIn();
    if (account == null) {
      throw const SocialSignInCancelledException();
    }
    final authentication = await account.authentication;
    final idToken = authentication.idToken;
    if (idToken == null) {
      throw StateError('Google sign-in did not return an ID token');
    }
    return idToken;
  }

  Future<String> signInWithApple() async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: const [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
      );
      final idToken = credential.identityToken;
      if (idToken == null) {
        throw StateError('Apple sign-in did not return an identity token');
      }
      return idToken;
    } on SignInWithAppleAuthorizationException catch (error) {
      if (error.code == AuthorizationErrorCode.canceled) {
        throw const SocialSignInCancelledException();
      }
      rethrow;
    }
  }
}
