import 'server_probe_result.dart';

abstract interface class ServerProbe {
  Future<ServerProbeResult> check();
}
