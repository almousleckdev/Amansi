import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../location/geo_position.dart';
import 'location_service_provider.dart';

final driverPositionProvider = StreamProvider.autoDispose<GeoPosition>(
  (ref) => ref.watch(locationServiceProvider).positionStream(),
);
