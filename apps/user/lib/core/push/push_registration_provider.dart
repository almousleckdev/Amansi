import 'package:amansi_push/amansi_push.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'push_gateway_provider.dart';
import 'push_token_api_provider.dart';

final pushRegistrationProvider = Provider<PushRegistration>(
  (ref) => PushRegistration(gateway: ref.watch(pushGatewayProvider), api: ref.watch(pushTokenApiProvider)),
);
