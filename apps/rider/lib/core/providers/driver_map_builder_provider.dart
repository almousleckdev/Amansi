import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../map/driver_map_builder.dart';
import '../map/google_driver_map.dart';

final driverMapBuilderProvider = Provider<DriverMapBuilder>(
  (ref) =>
      (data) => GoogleDriverMap(data: data),
);
