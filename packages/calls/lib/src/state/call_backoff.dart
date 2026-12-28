import 'dart:async';

class CallBackoff {
  static const _first = Duration(seconds: 5);
  static const _longest = Duration(minutes: 2);

  Timer? _timer;
  Duration _next = _first;

  void retry(void Function() action) {
    _timer?.cancel();
    _timer = Timer(_next, action);
    final doubled = _next * 2;
    _next = doubled > _longest ? _longest : doubled;
  }

  void reset() {
    _timer?.cancel();
    _next = _first;
  }
}
