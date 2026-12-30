import 'package:amansi_external_links/amansi_external_links.dart';
import 'package:rider_app/core/platform/external_actions.dart';

class FakeExternalActions implements ExternalActions {
  final List<String> calls = [];
  final List<MapDestination> directions = [];
  final List<Uri> openedLinks = [];
  bool succeeds = true;
  int openedAppSettings = 0;

  @override
  Future<bool> call(String phoneNumber) async {
    calls.add(phoneNumber);
    return succeeds;
  }

  @override
  Future<bool> openAppSettings() async {
    openedAppSettings++;
    return succeeds;
  }

  @override
  Future<bool> openLink(Uri uri) async {
    openedLinks.add(uri);
    return succeeds;
  }

  @override
  Future<bool> openDirections(MapDestination destination) async {
    directions.add(destination);
    return succeeds;
  }
}
