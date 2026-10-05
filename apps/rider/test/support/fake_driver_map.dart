import 'package:flutter/widgets.dart';
import 'package:rider_app/core/map/map_view_data.dart';

final List<MapViewData> renderedMaps = [];

Widget fakeDriverMap(MapViewData data) {
  renderedMaps.add(data);
  return const SizedBox.expand(key: Key('fake_driver_map'));
}
