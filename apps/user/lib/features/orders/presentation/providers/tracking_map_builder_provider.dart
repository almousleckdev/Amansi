import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../map/google_tracking_map.dart';
import '../map/tracking_map_builder.dart';

final trackingMapBuilderProvider = Provider<TrackingMapBuilder>((ref) {
  return (data) => GoogleTrackingMap(data: data);
});
