import 'package:user_app/features/diagnostics/data/server_probe.dart';
import 'package:user_app/features/diagnostics/data/server_probe_result.dart';

class FakeServerProbe implements ServerProbe {
  FakeServerProbe({this.reachable = true});

  bool reachable;
  int checks = 0;

  @override
  Future<ServerProbeResult> check() async {
    checks++;
    return ServerProbeResult(reachable: reachable, latency: const Duration(milliseconds: 42));
  }
}
