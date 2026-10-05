import 'map_pin_kind.dart';

class MapPin {
  const MapPin({required this.kind, required this.latitude, required this.longitude});

  final MapPinKind kind;
  final double latitude;
  final double longitude;
}
