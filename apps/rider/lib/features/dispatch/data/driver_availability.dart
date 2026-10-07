enum DriverAvailability {
  offline('OFFLINE'),
  onlineAvailable('ONLINE_AVAILABLE'),
  onDelivery('ON_DELIVERY');

  const DriverAvailability(this.apiValue);

  final String apiValue;

  static DriverAvailability parse(String value) => values.firstWhere((availability) => availability.apiValue == value);

  bool get isOnline => this != offline;
}
