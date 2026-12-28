import '../../../../core/network/api_exception.dart';
import '../../data/social_provider.dart';
import '../../data/token_pair.dart';

class AuthState {
  final bool isLoading;
  final ApiException? error;
  final String? successEvent;
  final SocialProvider? socialProvider;
  final String? verificationToken;
  final TokenPair? pendingSession;

  const AuthState({
    this.isLoading = false,
    this.error,
    this.successEvent,
    this.socialProvider,
    this.verificationToken,
    this.pendingSession,
  });

  bool get isSubmittingForm => isLoading && socialProvider == null;

  AuthState copyWith({
    bool? isLoading,
    ApiException? error,
    String? successEvent,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      successEvent: clearSuccess ? null : (successEvent ?? this.successEvent),
      socialProvider: socialProvider,
      verificationToken: verificationToken,
      pendingSession: pendingSession,
    );
  }
}
