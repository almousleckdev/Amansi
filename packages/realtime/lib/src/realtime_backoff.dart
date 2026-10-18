class RealtimeBackoff {
  const RealtimeBackoff({this.first = const Duration(seconds: 1), this.maximum = const Duration(seconds: 30)});

  final Duration first;
  final Duration maximum;

  Duration delay(int attempt) {
    final factor = 1 << (attempt.clamp(0, 10));
    final candidate = first * factor;
    return candidate > maximum ? maximum : candidate;
  }
}
