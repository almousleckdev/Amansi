import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/network_providers.dart';
import '../push/push_registration_provider.dart';
import 'session_state.dart';

class SessionController extends AsyncNotifier<SessionState> {
  @override
  Future<SessionState> build() async {
    final token = await ref.read(authTokenStoreProvider).readAccessToken();
    return token == null ? SessionState.signedOut : SessionState.signedIn;
  }

  void signIn() => state = const AsyncData(SessionState.signedIn);

  Future<void> signOut() async {
    await ref.read(pushRegistrationProvider).stop();
    final store = ref.read(authTokenStoreProvider);
    final accessToken = await store.readAccessToken();
    if (accessToken != null) {
      try {
        await ref.read(driverAuthRepositoryProvider).logout(accessToken);
      } on ApiException {
        await store.clear();
      }
    }
    await store.clear();
    state = const AsyncData(SessionState.signedOut);
  }

  Future<void> deleteAccount(String password) async {
    await ref.read(profileRepositoryProvider).deleteAccount(password);
    await ref.read(authTokenStoreProvider).clear();
    await ref.read(pushRegistrationProvider).stop();
    state = const AsyncData(SessionState.signedOut);
  }

  void expire() => state = const AsyncData(SessionState.signedOut);
}

final sessionProvider = AsyncNotifierProvider<SessionController, SessionState>(SessionController.new);
