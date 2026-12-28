import 'browsing_source.dart';
import 'lat_lng.dart';

class BrowsingLocation {
  const BrowsingLocation({required this.position, required this.source});

  final LatLng? position;
  final BrowsingSource source;
}
