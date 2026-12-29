import 'push_tap.dart';

abstract interface class AlertPresenter {
  Stream<PushTap> get taps;

  Future<void> show(PushTap alert);

  Future<void> stopRinging();

  Future<void> clearAlerts();
}
