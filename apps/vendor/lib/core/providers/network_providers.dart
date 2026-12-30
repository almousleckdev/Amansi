import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/account/data/api_vendor_account_repository.dart';
import '../../features/account/data/vendor_account_repository.dart';
import '../../features/orders/data/api_order_repository.dart';
import '../../features/orders/data/order_repository.dart';
import '../../features/sign_in/data/api_vendor_auth_repository.dart';
import '../../features/sign_in/data/vendor_auth_repository.dart';
import '../session/session_controller.dart';
import 'auth_token_store_provider.dart';
import 'env_config_provider.dart';

export 'auth_token_store_provider.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient(baseUrl: ref.watch(envConfigProvider).apiBaseUrl);
  client.dio.interceptors.add(
    AuthInterceptor(
      actor: ApiActor.vendor,
      dio: client.dio,
      tokenStore: ref.watch(authTokenStoreProvider),
      onSessionExpired: () => ref.read(sessionProvider.notifier).expire(),
    ),
  );
  return client;
});

final vendorAuthRepositoryProvider = Provider<VendorAuthRepository>(
  (ref) => ApiVendorAuthRepository(ref.watch(apiClientProvider)),
);

final orderRepositoryProvider = Provider<OrderRepository>((ref) => ApiOrderRepository(ref.watch(apiClientProvider)));

final vendorAccountRepositoryProvider = Provider<VendorAccountRepository>(
  (ref) => ApiVendorAccountRepository(ref.watch(apiClientProvider)),
);
