import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'push_gateway_provider.dart';
import 'push_permission_status.dart';

final pushPermissionProvider = FutureProvider.autoDispose<PushPermissionStatus>(
  (ref) => ref.watch(pushGatewayProvider).permissionStatus(),
);
