import 'package:amansi_push/amansi_push.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'push_gateway_provider.dart';

final pushPermissionProvider = FutureProvider.autoDispose<PushPermissionStatus>(
  (ref) => ref.watch(pushGatewayProvider).permissionStatus(),
);
