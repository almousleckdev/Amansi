import 'map_destination.dart';

abstract interface class ExternalActions {
  Future<bool> call(String phoneNumber);

  Future<bool> openDirections(MapDestination destination);
}
