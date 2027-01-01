import 'package:flutter/foundation.dart';

import 'map_destination.dart';

Uri directionsUri(TargetPlatform platform, MapDestination destination) => switch (platform) {
  TargetPlatform.iOS ||
  TargetPlatform.macOS => Uri.https('maps.apple.com', '/', {'daddr': destination.coordinates, 'dirflg': 'd'}),
  _ => Uri.https('www.google.com', '/maps/dir/', {'api': '1', 'destination': destination.coordinates}),
};

Uri placeUri(MapDestination destination) =>
    Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': destination.coordinates});
