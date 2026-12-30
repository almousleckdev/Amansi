import 'package:amansi_location_picker/amansi_location_picker.dart';

import 'browsing_source.dart';

class BrowsingLocation {
  const BrowsingLocation({required this.position, required this.source});

  final LatLng? position;
  final BrowsingSource source;
}
