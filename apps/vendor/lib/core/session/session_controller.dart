import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/network_providers.dart';
import '../push/push_registration_provider.dart';

class SessionController extends AsyncNotifier<SessionState> {
  @override
  Future<SessionState> build() async {
    final token = await ref.read(authTokenStoreProvider).readAccessToken();
    return token == null ? SessionState.signedOut : SessionState.signedIn;
  }

  Future<void> signIn(TokenPair tokens) async {
    await ref
        .read(authTokenStoreProvider)
        .saveTokenPair(accessToken: tokens.accessToken, refreshToken: tokens.refreshToken);
    state = const AsyncData(SessionState.signedIn);
  }

  Future<void> signOut() async {
    await endSession(
      tokens: ref.read(authTokenStoreProvider),
      stopAlerts: ref.read(pushRegistrationProvider).stop,
      logOut: ref.read(vendorAuthRepositoryProvider).logout,
    );
    expire();
  }

  Future<void> deleteAccount(String password) async {
    await ref.read(vendorAccountRepositoryProvider).deleteAccount(password);
    await endSession(tokens: ref.read(authTokenStoreProvider), stopAlerts: ref.read(pushRegistrationProvider).stop);
    expire();
  }

  void expire() => state = const AsyncData(SessionState.signedOut);
}

final sessionProvider = AsyncNotifierProvider<SessionController, SessionState>(SessionController.new);
