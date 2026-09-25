import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';

class RiderOnboardingState {
  final bool isLoading;
  final ApiException? error;
  final String? successEvent;
  final String? onboardingToken; // The statusToken for pending accounts
  final bool onboardingCompleted;
  final bool hasAccessToken;
  final String? statusReason;
  final String? accountStatus;

  const RiderOnboardingState({
    this.isLoading = false,
    this.error,
    this.successEvent,
    this.onboardingToken,
    this.onboardingCompleted = false,
    this.hasAccessToken = false,
    this.statusReason,
    this.accountStatus,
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
    );
  }
}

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
        await ref.read(authTokenStoreProvider).saveTokenPair(
          accessToken: response.accessToken!,
          refreshToken: response.refreshToken!,
        );
        state = state.copyWith(hasAccessToken: true);
      } else if (response.statusToken != null) {
        state = state.copyWith(onboardingToken: response.statusToken, onboardingCompleted: response.onboardingCompleted, statusReason: response.statusReason, accountStatus: response.status, clearStatusReason: response.statusReason == null);
      }
    });
  }
  
  Future<void> loginWithPassword(String phoneNumber, String password) async {
    await _runAsync('loginWithPassword', () async {
      final response = await ref.read(driverAuthRepositoryProvider).loginWithPassword(phoneNumber, password);
      if (response.accessToken != null) {
        await ref.read(authTokenStoreProvider).saveTokenPair(
          accessToken: response.accessToken!,
          refreshToken: response.refreshToken!,
        );
        state = state.copyWith(hasAccessToken: true);
      } else if (response.statusToken != null) {
        state = state.copyWith(onboardingToken: response.statusToken, onboardingCompleted: response.onboardingCompleted, statusReason: response.statusReason, accountStatus: response.status, clearStatusReason: response.statusReason == null);
      }
    });
  }

  Future<void> submitPersonalInfo(String firstName, String lastName, String province, String city, String emergencyName, String emergencyRelationship, String emergencyPhone) async {
    await _runAsync('submitPersonalInfo', () async {
      if (state.onboardingToken == null) throw Exception("No onboarding token");
      await ref.read(driverAuthRepositoryProvider).updatePersonalInfo(
        firstName, lastName, province, city, state.onboardingToken!
      );
      await ref.read(driverAuthRepositoryProvider).updateEmergencyContact(
        emergencyName, emergencyRelationship, emergencyPhone, "", state.onboardingToken!
      );
    });
  }

  Future<void> uploadDocument(String type, String filePath) async {
    await _runAsync('uploadDocument_$type', () async {
      if (state.onboardingToken == null) throw Exception("No onboarding token");
      await ref.read(driverAuthRepositoryProvider).uploadDocument(type, filePath, state.onboardingToken!);
    });
  }

  Future<void> submitVehicleInfo(String nationalIdNumber, String vehicleType, String? plate, String? color) async {
    await _runAsync('submitVehicleInfo', () async {
      if (state.onboardingToken == null) throw Exception("No onboarding token");
      await ref.read(driverAuthRepositoryProvider).updateVehicleInfo(
        nationalIdNumber, vehicleType, plate, color, state.onboardingToken!
      );
    });
  }

  Future<void> setPasswordAndSubmit(String password, {required bool terms, required bool privacy, required bool codeOfConduct, required bool goodStanding}) async {
    await _runAsync('setPasswordAndSubmit', () async {
      if (state.onboardingToken == null) throw Exception("No onboarding token");
      final repo = ref.read(driverAuthRepositoryProvider);
      await repo.setPassword(password, state.onboardingToken!);
      await repo.updateConsents(terms, privacy, codeOfConduct, goodStanding, state.onboardingToken!);
      await repo.submitProfile(state.onboardingToken!);
    });
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
  
  void clearSuccess() {
    state = state.copyWith(clearSuccess: true);
  }
}

final riderOnboardingProvider = NotifierProvider.autoDispose<RiderOnboardingNotifier, RiderOnboardingState>(RiderOnboardingNotifier.new);
