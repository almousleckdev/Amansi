import 'package:amansi_push/amansi_push.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/network_providers.dart';

final pushRegistrationProvider = Provider<PushRegistration>(
  (ref) => PushRegistration(
    gateway: ref.watch(pushGatewayProvider),
    api: ApiPushTokenApi(ref.watch(apiClientProvider), path: '/api/v1/vendor/devices/push-token'),
  ),
);
