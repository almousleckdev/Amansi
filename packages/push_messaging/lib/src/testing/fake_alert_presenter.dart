import 'dart:async';

import '../alert_presenter.dart';
import '../push_tap.dart';

class FakeAlertPresenter implements AlertPresenter {
  final List<PushTap> shown = [];
  int stops = 0;
  int clears = 0;
  final StreamController<PushTap> tapController = StreamController<PushTap>.broadcast();

  @override
  Stream<PushTap> get taps => tapController.stream;

  @override
  Future<void> show(PushTap alert) async {
    shown.add(alert);
  }

  @override
  Future<void> stopRinging() async {
    stops++;
  }

  @override
  Future<void> clearAlerts() async {
    clears++;
  }
}
