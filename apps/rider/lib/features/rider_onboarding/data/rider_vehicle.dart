enum RiderVehicle {
  motorcycle('MOTORCYCLE'),
  bicycle('BICYCLE'),
  car('CAR');

  const RiderVehicle(this.apiValue);

  final String apiValue;

  bool get motorised => this != RiderVehicle.bicycle;

  static RiderVehicle? fromApi(String? value) {
    for (final vehicle in values) {
      if (vehicle.apiValue == value) return vehicle;
    }
    return null;
  }
}
