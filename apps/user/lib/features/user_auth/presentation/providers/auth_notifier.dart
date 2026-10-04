import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';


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
      
      await ref.read(authTokenStoreProvider).saveTokenPair(
        accessToken: tokenPair.accessToken,
        refreshToken: tokenPair.refreshToken,
      );
    });
  }

  Future<void> loginWithPassword(String phoneNumber, String password) async {
    await _runAsync('loginWithPassword', () async {
      final tokenPair = await ref.read(userAuthRepositoryProvider).loginWithPassword(phoneNumber, password);
      await ref.read(authTokenStoreProvider).saveTokenPair(
        accessToken: tokenPair.accessToken,
        refreshToken: tokenPair.refreshToken,
      );
    });
  }

  Future<void> createInitialPassword(String phoneNumber, String password) async {
    await _runAsync('createInitialPassword', () async {
      final tokenPair = await ref.read(userAuthRepositoryProvider).createInitialPassword(phoneNumber, password);
      await ref.read(authTokenStoreProvider).saveTokenPair(
        accessToken: tokenPair.accessToken,
        refreshToken: tokenPair.refreshToken,
      );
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
    await _runAsync('completePhoneLink', () async {
      final tokenPair = await ref.read(userAuthRepositoryProvider).completePhoneLink(phoneNumber, code, verificationToken);
      await ref.read(authTokenStoreProvider).saveTokenPair(
        accessToken: tokenPair.accessToken,
        refreshToken: tokenPair.refreshToken,
      );
    });
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
  
  void clearSuccess() {
    state = state.copyWith(clearSuccess: true);
  }
}

final authNotifierProvider = NotifierProvider.autoDispose<AuthNotifier, AuthState>(AuthNotifier.new);
