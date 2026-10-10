class ServerProbeResult {
  const ServerProbeResult({required this.reachable, required this.latency});

  final bool reachable;
  final Duration latency;
}
