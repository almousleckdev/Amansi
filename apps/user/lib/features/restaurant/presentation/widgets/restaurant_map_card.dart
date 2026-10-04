import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as maps;

typedef RestaurantMapBuilder = Widget Function(double latitude, double longitude);

Widget googleRestaurantMap(double latitude, double longitude) {
  final position = maps.LatLng(latitude, longitude);
  return maps.GoogleMap(
    initialCameraPosition: maps.CameraPosition(target: position, zoom: 16),
    markers: {maps.Marker(markerId: const maps.MarkerId('restaurant'), position: position)},
    liteModeEnabled: true,
    zoomControlsEnabled: false,
    zoomGesturesEnabled: false,
    scrollGesturesEnabled: false,
    rotateGesturesEnabled: false,
    tiltGesturesEnabled: false,
    myLocationButtonEnabled: false,
    mapToolbarEnabled: false,
    compassEnabled: false,
  );
}

class RestaurantMapCard extends StatelessWidget {
  const RestaurantMapCard({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.directionsLabel,
    required this.onDirections,
    this.mapBuilder = googleRestaurantMap,
  });

  static const height = 220.0;

  final double latitude;
  final double longitude;
  final String directionsLabel;
  final VoidCallback onDirections;
  final RestaurantMapBuilder mapBuilder;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onDirections,
                child: IgnorePointer(child: mapBuilder(latitude, longitude)),
              ),
            ),
            Positioned(
              right: AmansiSpacing.s,
              bottom: AmansiSpacing.s,
              child: AmansiCircleButton(
                icon: AmansiIcons.directions,
                tooltip: directionsLabel,
                backgroundColor: AmansiColors.primary,
                onPressed: onDirections,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
