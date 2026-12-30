import 'package:amansi_external_links/amansi_external_links.dart';
import 'package:flutter/foundation.dart';

Uri directionsUri(TargetPlatform platform, MapDestination destination) => switch (platform) {
  TargetPlatform.iOS ||
  TargetPlatform.macOS => Uri.https('maps.apple.com', '/', {'daddr': destination.coordinates, 'dirflg': 'd'}),
  _ => Uri.https('www.google.com', '/maps/dir/', {'api': '1', 'destination': destination.coordinates}),
};
