import '../../../../core/network/api_exception.dart';

class AuthState {
  final bool isLoading;
  final ApiException? error;
  final String? successEvent;

  const AuthState({
    this.isLoading = false,
    this.error,
    this.successEvent,
  });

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
    );
  }
}
