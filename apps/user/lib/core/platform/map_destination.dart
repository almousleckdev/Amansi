
class MapDestination {
  const MapDestination({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  String get coordinates => '$latitude,$longitude';
}
