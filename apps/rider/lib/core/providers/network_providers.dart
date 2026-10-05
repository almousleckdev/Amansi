import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/dispatch/data/api_dispatch_repository.dart';
import '../../features/dispatch/data/dispatch_repository.dart';
import '../../features/rider_onboarding/data/driver_auth_repository.dart';
import '../network/api_client.dart';
import '../network/auth_interceptor.dart';
import '../session/session_controller.dart';
import 'auth_token_store_provider.dart';
import 'env_config_provider.dart';

export 'auth_token_store_provider.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  final env = ref.watch(envConfigProvider);
  final client = ApiClient(baseUrl: env.apiBaseUrl);
  client.dio.interceptors.add(
    AuthInterceptor(
      dio: client.dio,
      tokenStore: ref.watch(authTokenStoreProvider),
      onSessionExpired: () => ref.read(sessionProvider.notifier).expire(),
    ),
  );
  return client;
});

final driverAuthRepositoryProvider = Provider<DriverAuthRepository>((ref) {
  return DriverAuthRepository(ref.watch(apiClientProvider));
});

final dispatchRepositoryProvider = Provider<DispatchRepository>((ref) {
  return ApiDispatchRepository(ref.watch(apiClientProvider));
});
