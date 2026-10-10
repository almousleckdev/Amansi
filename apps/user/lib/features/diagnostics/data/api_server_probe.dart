import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'server_probe.dart';
import 'server_probe_result.dart';

class ApiServerProbe implements ServerProbe {
  ApiServerProbe(this._client);

  static const _healthPath = '/actuator/health';

  final ApiClient _client;

  @override
  Future<ServerProbeResult> check() async {
    final stopwatch = Stopwatch()..start();
    try {
      await _client.get(_healthPath);
      return ServerProbeResult(reachable: true, latency: stopwatch.elapsed);
    } on ApiException catch (_) {
      return ServerProbeResult(reachable: false, latency: stopwatch.elapsed);
    }
  }
}
