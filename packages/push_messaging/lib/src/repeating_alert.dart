import 'dart:async';

import 'alert_presenter.dart';
import 'push_tap.dart';

class RepeatingAlert {
  RepeatingAlert({required this.presenter, required this.now});

  final AlertPresenter presenter;
  final DateTime Function() now;
  Timer? _repeat;
  DateTime? _until;
  PushTap Function(Duration left)? _alertFor;
  bool Function()? _isAnswered;

  bool get isRunning => _until != null;

  void start({
    required DateTime until,
    required Duration every,
    required PushTap Function(Duration left) alertFor,
    bool Function()? isAnswered,
  }) {
    forget();
    _until = until;
    _alertFor = alertFor;
    _isAnswered = isAnswered;
    _repeat = Timer.periodic(every, (_) => raise());
    raise();
  }

  void raise() {
    final until = _until;
    if (until == null) return;
    if (_isAnswered?.call() ?? false) {
      forget();
      return;
    }
    final left = until.difference(now());
    if (left <= Duration.zero) {
      stop();
      return;
    }
    unawaited(presenter.show(_alertFor!(left)));
  }

  void stop() {
    if (!isRunning) return;
    forget();
    unawaited(presenter.stopRinging());
  }

  void forget() {
    _repeat?.cancel();
    _repeat = null;
    _until = null;
    _alertFor = null;
    _isAnswered = null;
  }
}
