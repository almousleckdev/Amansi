import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_error_kind.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../data/oauth_result.dart';
import '../../data/social_provider.dart';
import '../../data/social_sign_in_cancelled_exception.dart';
import '../../data/token_pair.dart';
import 'auth_state.dart';

class AuthNotifier extends AutoDisposeNotifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  Future<void> _runAsync(String successEvent, Future<void> Function() action) async {
    state = state.copyWith(isLoading: true, clearError: true, clearSuccess: true);
    try {
      await action();
      state = state.copyWith(isLoading: false, successEvent: successEvent);
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: ApiException(kind: ApiErrorKind.unknown));
    }
  }

  Future<void> requestOtp(String phoneNumber) async {
    await _runAsync('requestOtp', () async {
      await ref.read(userAuthRepositoryProvider).requestOtp(phoneNumber);
    });
  }

  Future<void> verifyOtpAndLogin(String phoneNumber, String code, {String? initialPassword}) async {
    await _runAsync('verifyOtpAndLogin', () async {
      final repository = ref.read(userAuthRepositoryProvider);
      final tokenPair = await repository.verifyOtp(phoneNumber, code);

      if (initialPassword != null) {
        await repository.setPassword(initialPassword, tokenPair.accessToken);
      }

      await _startSession(tokenPair);
    });
  }

  Future<void> loginWithPassword(String phoneNumber, String password) async {
    await _runAsync('loginWithPassword', () async {
      final tokenPair = await ref.read(userAuthRepositoryProvider).loginWithPassword(phoneNumber, password);
      await _startSession(tokenPair);
    });
  }

  Future<void> setPassword(String password) async {
    await _runAsync('setPassword', () async {
      final accessToken = await ref.read(authTokenStoreProvider).readAccessToken();
      if (accessToken == null) throw Exception('No active session');
      await ref.read(userAuthRepositoryProvider).setPassword(password, accessToken);
    });
  }

  Future<void> changePassword(String currentPassword, String newPassword) async {
    await _runAsync('changePassword', () async {
      final accessToken = await ref.read(authTokenStoreProvider).readAccessToken();
      if (accessToken == null) throw Exception('No active session');
      await ref.read(userAuthRepositoryProvider).changePassword(currentPassword, newPassword, accessToken);
    });
  }

  Future<void> requestLinkPhoneOtp(String phoneNumber, String verificationToken) async {
    await _runAsync('requestLinkPhoneOtp', () async {
      await ref.read(userAuthRepositoryProvider).requestLinkPhoneOtp(phoneNumber, verificationToken);
    });
  }

  Future<void> completePhoneLink(String phoneNumber, String code, String verificationToken) async {
    state = const AuthState(isLoading: true);
    try {
      final session = await ref
          .read(userAuthRepositoryProvider)
          .completePhoneLink(phoneNumber, code, verificationToken);
      state = await _openSession(session);
    } on ApiException catch (error) {
      state = AuthState(error: error);
    } catch (_) {
      state = const AuthState(error: ApiException(kind: ApiErrorKind.unknown));
    }
  }

  Future<void> signInWithSocial(SocialProvider provider) async {
    if (state.isLoading) return;
    state = AuthState(isLoading: true, socialProvider: provider);
    try {
      final idToken = await ref.read(socialSignInServiceProvider).idTokenFrom(provider);
      final result = await ref.read(userAuthRepositoryProvider).authenticateWithSocial(provider, idToken);
      state = switch (result) {
        OAuthPhoneVerificationRequired(:final verificationToken) => AuthState(
          successEvent: 'phoneRequired',
          verificationToken: verificationToken,
        ),
        OAuthAuthenticated(:final tokenPair) => await _openSession(tokenPair),
      };
    } on SocialSignInCancelledException {
      state = const AuthState();
    } on ApiException catch (error) {
      state = AuthState(error: _isProviderFailure(error) ? _socialFailure(provider) : error);
    } catch (error) {
      if (kDebugMode) debugPrint('Social sign-in failed: $error');
      state = AuthState(error: _socialFailure(provider));
    }
  }

  Future<void> setFirstPassword(String password, TokenPair session) async {
    await _runAsync('setFirstPassword', () async {
      await ref.read(userAuthRepositoryProvider).setPassword(password, session.accessToken);
      await _startSession(session);
    });
  }

  Future<AuthState> _openSession(TokenPair session) async {
    if (await _isMissingPassword(session)) {
      return AuthState(successEvent: 'passwordRequired', pendingSession: session);
    }
    await _startSession(session);
    return const AuthState(successEvent: 'signedIn');
  }

  Future<bool> _isMissingPassword(TokenPair session) async {
    try {
      return !await ref.read(userAuthRepositoryProvider).hasPassword(session.accessToken);
    } on ApiException {
      return false;
    }
  }

  Future<void> _startSession(TokenPair session) => ref
      .read(authTokenStoreProvider)
      .saveTokenPair(accessToken: session.accessToken, refreshToken: session.refreshToken);

  static bool _isProviderFailure(ApiException error) =>
      error.kind == ApiErrorKind.unknown || error.kind == ApiErrorKind.invalidCredentials;

  static ApiException _socialFailure(SocialProvider provider) => ApiException(
    kind: ApiErrorKind.domainRuleViolated,
    code: switch (provider) {
      SocialProvider.google => 'GOOGLE_SIGN_IN_FAILED',
      SocialProvider.apple => 'APPLE_SIGN_IN_FAILED',
    },
  );

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void clearSuccess() {
    state = state.copyWith(clearSuccess: true);
  }
}

final authNotifierProvider = NotifierProvider.autoDispose<AuthNotifier, AuthState>(AuthNotifier.new);
