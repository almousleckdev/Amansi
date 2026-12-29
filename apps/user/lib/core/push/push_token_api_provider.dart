import 'package:amansi_push/amansi_push.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/network_providers.dart';

final pushTokenApiProvider = Provider<PushTokenApi>(
  (ref) => ApiPushTokenApi(ref.watch(apiClientProvider), path: '/api/v1/customer/devices/push-token'),
);
