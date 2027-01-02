import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_token_store.dart';
import 'end_session.dart';
import 'session_state.dart';

abstract class SavedSessionController extends AsyncNotifier<SessionState> {
  AuthTokenStore get tokens;

  Future<void> stopAlerts();

  Future<void> logOut(String accessToken);

  Future<void> eraseAccount(String password);

  @override
  Future<SessionState> build() async =>
      await tokens.readAccessToken() == null ? SessionState.signedOut : SessionState.signedIn;

  void markSignedIn() => state = const AsyncData(SessionState.signedIn);

  Future<void> signOut() async {
    await endSession(tokens: tokens, stopAlerts: stopAlerts, logOut: logOut);
    expire();
  }

  Future<void> deleteAccount(String password) async {
    await eraseAccount(password);
    await endSession(tokens: tokens, stopAlerts: stopAlerts);
    expire();
  }

  void expire() => state = const AsyncData(SessionState.signedOut);
}
