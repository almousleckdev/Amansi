import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import 'rider_onboarding_state.dart';

class RiderOnboardingNotifier extends AutoDisposeNotifier<RiderOnboardingState> {
  @override
  RiderOnboardingState build() => const RiderOnboardingState();

  Future<void> _runAsync(String successEvent, Future<void> Function() action) async {
    state = state.copyWith(isLoading: true, clearError: true, clearSuccess: true);
    try {
      await action();
      state = state.copyWith(isLoading: false, successEvent: successEvent);
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: const ApiException(kind: ApiErrorKind.unknown));
    }
  }

  Future<void> requestOtp(String phoneNumber) async {
    await _runAsync('requestOtp', () async {
      await ref.read(driverAuthRepositoryProvider).requestOtp(phoneNumber);
    });
  }

  Future<void> verifyOtp(String phoneNumber, String code) async {
    await _runAsync('verifyOtp', () async {
      final response = await ref.read(driverAuthRepositoryProvider).verifyOtp(phoneNumber, code);
      if (response.accessToken != null) {
        await ref
            .read(authTokenStoreProvider)
            .saveTokenPair(accessToken: response.accessToken!, refreshToken: response.refreshToken!);
        state = state.copyWith(hasAccessToken: true);
      } else if (response.statusToken != null) {
        state = state.copyWith(
          onboardingToken: response.statusToken,
          onboardingCompleted: response.onboardingCompleted,
          statusReason: response.statusReason,
          accountStatus: response.status,
          canResubmit: response.canResubmit,
          clearStatusReason: response.statusReason == null,
        );
      }
    });
  }

  Future<void> loginWithPassword(String phoneNumber, String password) async {
    await _runAsync('loginWithPassword', () async {
      final response = await ref.read(driverAuthRepositoryProvider).loginWithPassword(phoneNumber, password);
      if (response.accessToken != null) {
        await ref
            .read(authTokenStoreProvider)
            .saveTokenPair(accessToken: response.accessToken!, refreshToken: response.refreshToken!);
        state = state.copyWith(hasAccessToken: true);
      } else if (response.statusToken != null) {
        state = state.copyWith(
          onboardingToken: response.statusToken,
          onboardingCompleted: response.onboardingCompleted,
          statusReason: response.statusReason,
          accountStatus: response.status,
          canResubmit: response.canResubmit,
          clearStatusReason: response.statusReason == null,
        );
      }
    });
  }

  Future<void> setPasswordAndSubmit(
    String password, {
    required bool terms,
    required bool privacy,
    required bool codeOfConduct,
    required bool goodStanding,
  }) async {
    await _runAsync('setPasswordAndSubmit', () async {
      if (state.onboardingToken == null) throw Exception("No onboarding token");
      final repo = ref.read(driverAuthRepositoryProvider);
      await repo.setPassword(password, state.onboardingToken!);
      await repo.updateConsents(terms, privacy, codeOfConduct, goodStanding, state.onboardingToken!);
      await repo.submitProfile(state.onboardingToken!);
    });
  }

  Future<void> refreshStatus() async {
    final token = state.onboardingToken;
    if (token == null) return;
    final profile = await ref.read(driverAuthRepositoryProvider).fetchProfile(token);
    state = state.copyWith(
      accountStatus: profile.status,
      canResubmit: profile.canResubmit,
      statusReason: profile.statusReason,
      clearStatusReason: profile.statusReason == null,
    );
  }

  void markResubmitted() {
    state = state.copyWith(accountStatus: 'PENDING_APPROVAL', canResubmit: false, clearStatusReason: true);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void clearSuccess() {
    state = state.copyWith(clearSuccess: true);
  }
}
