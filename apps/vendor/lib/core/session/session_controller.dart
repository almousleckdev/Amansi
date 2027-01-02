import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/network_providers.dart';
import '../push/push_registration_provider.dart';

class SessionController extends SavedSessionController {
  @override
  AuthTokenStore get tokens => ref.read(authTokenStoreProvider);

  @override
  Future<void> stopAlerts() => ref.read(pushRegistrationProvider).stop();

  @override
  Future<void> logOut(String accessToken) => ref.read(vendorAuthRepositoryProvider).logout(accessToken);

  @override
  Future<void> eraseAccount(String password) => ref.read(vendorAccountRepositoryProvider).deleteAccount(password);

  Future<void> signIn(TokenPair pair) async {
    await tokens.saveTokenPair(accessToken: pair.accessToken, refreshToken: pair.refreshToken);
    markSignedIn();
  }
}

final sessionProvider = AsyncNotifierProvider<SessionController, SessionState>(SessionController.new);
