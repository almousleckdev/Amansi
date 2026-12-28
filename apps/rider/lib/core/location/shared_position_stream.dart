import 'dart:async';

import 'background_tracking_notice.dart';
import 'geo_position.dart';
import 'position_listener.dart';
import 'position_stream_opener.dart';
import 'tracking_mode.dart';

class SharedPositionStream {
  SharedPositionStream(this._open);

  final PositionStreamOpener _open;
  final List<PositionListener> _listeners = [];
  PositionListener? _leader;
  StreamSubscription<GeoPosition>? _source;
  bool _following = false;

  Stream<GeoPosition> listen({required TrackingMode mode, BackgroundTrackingNotice? backgroundNotice}) {
    final listener = PositionListener(mode: mode, backgroundNotice: backgroundNotice);
    listener.positions
      ..onListen = () {
        _listeners.add(listener);
        _followSoon();
      }
      ..onCancel = () {
        _listeners.remove(listener);
        _followSoon();
      };
    return listener.positions.stream;
  }

  void _followSoon() {
    if (_following) return;
    _following = true;
    scheduleMicrotask(() {
      _following = false;
      _follow();
    });
  }

  void _follow() {
    final wanted = _wantedLeader();
    if (identical(wanted, _leader)) return;
    unawaited(_source?.cancel());
    _source = null;
    _leader = wanted;
    if (wanted == null) return;
    try {
      _source = _open(
        wanted.mode,
        wanted.backgroundNotice,
      ).listen(_onPosition, onError: _onError, onDone: () => unawaited(wanted.positions.close()));
    } on Object catch (error, stackTrace) {
      wanted.positions.addError(error, stackTrace);
    }
  }

  PositionListener? _wantedLeader() {
    for (final listener in _listeners.reversed) {
      if (listener.tracksInBackground) return listener;
    }
    return _listeners.firstOrNull;
  }

  void _onPosition(GeoPosition position) {
    for (final listener in _listeners) {
      listener.positions.add(position);
    }
  }

  void _onError(Object error, StackTrace stackTrace) {
    for (final listener in _listeners) {
      listener.positions.addError(error, stackTrace);
    }
  }
}
