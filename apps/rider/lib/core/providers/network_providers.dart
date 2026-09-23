import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../network/api_client.dart';
import '../network/auth_token_store.dart';
import 'env_config_provider.dart';
import '../../features/rider_onboarding/data/driver_auth_repository.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  final env = ref.watch(envConfigProvider);
  return ApiClient(baseUrl: env.apiBaseUrl);
});

final authTokenStoreProvider = Provider<AuthTokenStore>((ref) {
  return AuthTokenStore();
});

final driverAuthRepositoryProvider = Provider<DriverAuthRepository>((ref) {
  return DriverAuthRepository(ref.watch(apiClientProvider));
});
