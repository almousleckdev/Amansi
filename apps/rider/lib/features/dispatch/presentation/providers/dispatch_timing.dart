class DispatchTiming {
  const DispatchTiming._();

  static const offerPollInterval = Duration(seconds: 4);
  static const idleHeartbeat = Duration(seconds: 30);
  static const deliveryHeartbeat = Duration(seconds: 4);
  static const deliveryRefresh = Duration(seconds: 4);
  static const freshStreamFix = Duration(seconds: 6);
  static const relaxedFilterAfter = Duration(seconds: 45);
  static const streamRestartDelay = Duration(seconds: 5);
  static const summaryRefresh = Duration(minutes: 1);
}
