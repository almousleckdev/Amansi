import 'package:amansi_location_picker/amansi_location_picker.dart';
import 'package:amansi_push/amansi_push.dart';

import 'server_probe_result.dart';

class NetworkDiagnostics {
  const NetworkDiagnostics({required this.server, required this.push, required this.location});

  final ServerProbeResult server;
  final PushPermissionStatus push;
  final LocationPermissionStatus location;
}
