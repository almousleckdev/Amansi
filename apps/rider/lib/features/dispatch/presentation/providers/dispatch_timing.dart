class DispatchTiming {
  const DispatchTiming._();

  static const offerPollInterval = Duration(seconds: 4);
  static const idleHeartbeat = Duration(seconds: 30);
  static const deliveryHeartbeat = Duration(seconds: 8);
  static const summaryRefresh = Duration(minutes: 1);
}
