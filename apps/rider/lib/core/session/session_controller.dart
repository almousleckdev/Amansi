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
  Future<void> logOut(String accessToken) => ref.read(driverAuthRepositoryProvider).logout(accessToken);

  @override
  Future<void> eraseAccount(String password) => ref.read(profileRepositoryProvider).deleteAccount(password);

  void signIn() => markSignedIn();
}

final sessionProvider = AsyncNotifierProvider<SessionController, SessionState>(SessionController.new);
