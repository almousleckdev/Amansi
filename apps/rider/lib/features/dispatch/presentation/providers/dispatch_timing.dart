class DispatchTiming {
  const DispatchTiming._();

  static const offerPollInterval = Duration(seconds: 4);
  static const idleHeartbeat = Duration(seconds: 30);
  static const deliveryHeartbeat = Duration(seconds: 4);
  static const deliveryRefresh = Duration(seconds: 4);
  static const movementReportCooldown = Duration(seconds: 3);
  static const summaryRefresh = Duration(minutes: 1);
}
