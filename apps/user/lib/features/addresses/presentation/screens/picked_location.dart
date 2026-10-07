
class PickedLocation {
  const PickedLocation({
    required this.latitude,
    required this.longitude,
    this.street,
    this.neighborhood,
    this.city,
  });

  final double latitude;
  final double longitude;
  final String? street;
  final String? neighborhood;
  final String? city;
}
