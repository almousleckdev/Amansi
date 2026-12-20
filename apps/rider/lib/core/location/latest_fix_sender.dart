import 'dart:async';

import 'geo_position.dart';

class LatestFixSender {
  LatestFixSender({
    required this._send,
    required this._shouldRetry,
    this._onRejected,
    this.retryDelays = defaultRetryDelays,
  });

  static const defaultRetryDelays = [Duration(seconds: 1), Duration(seconds: 2), Duration(seconds: 4)];

  final Future<void> Function(GeoPosition fix) _send;
  final bool Function(Object error) _shouldRetry;
  final void Function(Object error)? _onRejected;
  final List<Duration> retryDelays;

  GeoPosition? _pending;
  DateTime? _lastSentAt;
  Timer? _retry;
  bool _sending = false;
  bool _disposed = false;
  int _failures = 0;

  void submit(GeoPosition fix) {
    if (_disposed || !_isNewerThanPendingAndSent(fix)) return;
    _pending = fix;
    _retry?.cancel();
    _retry = null;
    unawaited(_drain());
  }

  void dispose() {
    _disposed = true;
    _retry?.cancel();
    _retry = null;
    _pending = null;
  }

  bool _isNewerThanPendingAndSent(GeoPosition fix) {
    final pending = _pending;
    final lastSentAt = _lastSentAt;
    if (pending != null && !fix.recordedAt.isAfter(pending.recordedAt)) return false;
    return lastSentAt == null || fix.recordedAt.isAfter(lastSentAt);
  }

  Future<void> _drain() async {
    if (_sending) return;
    _sending = true;
    try {
      while (!_disposed) {
        final fix = _pending;
        if (fix == null) return;
        try {
          await _send(fix);
          _lastSentAt = fix.recordedAt;
          _failures = 0;
          if (identical(_pending, fix)) _pending = null;
        } on Object catch (error) {
          if (_shouldRetry(error)) {
            _scheduleRetry();
            return;
          }
          if (identical(_pending, fix)) _pending = null;
          _onRejected?.call(error);
        }
      }
    } finally {
      _sending = false;
    }
  }

  void _scheduleRetry() {
    final index = _failures < retryDelays.length ? _failures : retryDelays.length - 1;
    _failures++;
    _retry?.cancel();
    _retry = Timer(retryDelays[index], () {
      _retry = null;
      unawaited(_drain());
    });
  }
}
