import 'map_destination.dart';

abstract interface class ExternalActions {
  Future<bool> call(String phoneNumber);

  Future<bool> openDirections(MapDestination destination);

  Future<bool> openAppSettings();

  Future<bool> openLink(Uri uri);
}
