import '../../../../core/network/api_exception.dart';

class RiderOnboardingState {
  final bool isLoading;
  final ApiException? error;
  final String? successEvent;
  final String? onboardingToken; // The statusToken for pending accounts
  final bool onboardingCompleted;
  final bool hasAccessToken;
  final String? statusReason;
  final String? accountStatus;
  final bool canResubmit;

  const RiderOnboardingState({
    this.isLoading = false,
    this.error,
    this.successEvent,
    this.onboardingToken,
    this.onboardingCompleted = false,
    this.hasAccessToken = false,
    this.statusReason,
    this.accountStatus,
    this.canResubmit = false,
  });

  RiderOnboardingState copyWith({
    bool? isLoading,
    ApiException? error,
    String? successEvent,
    String? onboardingToken,
    bool? onboardingCompleted,
    bool? hasAccessToken,
    String? statusReason,
    String? accountStatus,
    bool? canResubmit,
    bool clearStatusReason = false,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return RiderOnboardingState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      successEvent: clearSuccess ? null : (successEvent ?? this.successEvent),
      onboardingToken: onboardingToken ?? this.onboardingToken,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      hasAccessToken: hasAccessToken ?? this.hasAccessToken,
      statusReason: clearStatusReason ? null : (statusReason ?? this.statusReason),
      accountStatus: accountStatus ?? this.accountStatus,
      canResubmit: canResubmit ?? this.canResubmit,
    );
  }
}
