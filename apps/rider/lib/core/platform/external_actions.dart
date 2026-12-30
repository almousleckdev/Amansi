import 'package:amansi_external_links/amansi_external_links.dart';

abstract interface class ExternalActions {
  Future<bool> call(String phoneNumber);

  Future<bool> openDirections(MapDestination destination);

  Future<bool> openAppSettings();

  Future<bool> openLink(Uri uri);
}
