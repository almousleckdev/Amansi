import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_token_store_provider.dart';
import 'session_state.dart';

class SessionController extends AsyncNotifier<SessionState> {
  @override
  Future<SessionState> build() async {
    final token = await ref.read(authTokenStoreProvider).readAccessToken();
    return token == null ? SessionState.signedOut : SessionState.signedIn;
  }

  void signIn() => state = const AsyncData(SessionState.signedIn);

  Future<void> signOut() async {
    await ref.read(authTokenStoreProvider).clear();
    state = const AsyncData(SessionState.signedOut);
  }

  void expire() => state = const AsyncData(SessionState.signedOut);
}

final sessionProvider = AsyncNotifierProvider<SessionController, SessionState>(SessionController.new);
