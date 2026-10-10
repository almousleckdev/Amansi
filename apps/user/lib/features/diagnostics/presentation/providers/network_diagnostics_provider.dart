import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../../core/push/push_permission_provider.dart';
import '../../data/api_server_probe.dart';
import '../../data/network_diagnostics.dart';
import '../../data/server_probe.dart';

final serverProbeProvider = Provider<ServerProbe>((ref) => ApiServerProbe(ref.watch(apiClientProvider)));

final networkDiagnosticsProvider = FutureProvider.autoDispose<NetworkDiagnostics>((ref) async {
  final server = await ref.watch(serverProbeProvider).check();
  final push = await ref.watch(pushPermissionProvider.future);
  final location = await ref.watch(locationServiceProvider).checkPermission();
  return NetworkDiagnostics(server: server, push: push, location: location);
});
