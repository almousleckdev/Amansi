import 'package:rider_app/core/platform/external_actions.dart';
import 'package:rider_app/core/platform/map_destination.dart';

class FakeExternalActions implements ExternalActions {
  final List<String> calls = [];
  final List<MapDestination> directions = [];
  bool succeeds = true;

  @override
  Future<bool> call(String phoneNumber) async {
    calls.add(phoneNumber);
    return succeeds;
  }

  @override
  Future<bool> openDirections(MapDestination destination) async {
    directions.add(destination);
    return succeeds;
  }
}
