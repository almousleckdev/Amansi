import 'package:geolocator/geolocator.dart';

enum LocationPermissionStatus {
  notRequested,
  granted,
  denied,
  deniedForever;

  factory LocationPermissionStatus.of(LocationPermission permission) => switch (permission) {
    LocationPermission.always || LocationPermission.whileInUse => granted,
    LocationPermission.denied => denied,
    LocationPermission.deniedForever => deniedForever,
    LocationPermission.unableToDetermine => notRequested,
  };
}
