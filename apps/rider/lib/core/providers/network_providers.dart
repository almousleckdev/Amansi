import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/dispatch/data/api_dispatch_repository.dart';
import '../../features/earnings/data/api_earnings_repository.dart';
import '../../features/earnings/data/earnings_repository.dart';
import '../../features/notifications/data/api_notifications_repository.dart';
import '../../features/notifications/data/notifications_repository.dart';
import '../../features/profile/data/api_profile_repository.dart';
import '../../features/profile/data/profile_repository.dart';
import '../../features/support/data/api_support_repository.dart';
import '../../features/support/data/support_repository.dart';
import '../../features/dispatch/data/dispatch_repository.dart';
import '../../features/rider_onboarding/data/driver_auth_repository.dart';
import '../session/session_controller.dart';
import 'auth_token_store_provider.dart';
import 'env_config_provider.dart';

export 'auth_token_store_provider.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  final env = ref.watch(envConfigProvider);
  final client = ApiClient(baseUrl: env.apiBaseUrl);
  client.dio.interceptors.add(
    AuthInterceptor(
      actor: ApiActor.driver,
      dio: client.dio,
      tokenStore: ref.watch(authTokenStoreProvider),
      onSessionExpired: () => ref.read(sessionProvider.notifier).expire(),
    ),
  );
  return client;
});

final requestIdGeneratorProvider = Provider<RequestIdGenerator>((ref) => RequestIdGenerator());

final driverAuthRepositoryProvider = Provider<DriverAuthRepository>((ref) {
  return DriverAuthRepository(ref.watch(apiClientProvider));
});

final dispatchRepositoryProvider = Provider<DispatchRepository>((ref) {
  return ApiDispatchRepository(ref.watch(apiClientProvider));
});

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ApiProfileRepository(ref.watch(apiClientProvider)),
);

final earningsRepositoryProvider = Provider<EarningsRepository>(
  (ref) => ApiEarningsRepository(ref.watch(apiClientProvider)),
);

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => ApiNotificationsRepository(ref.watch(apiClientProvider)),
);

final supportRepositoryProvider = Provider<SupportRepository>(
  (ref) => ApiSupportRepository(ref.watch(apiClientProvider)),
);
