import 'package:user_app/core/platform/external_actions.dart';

class FakeExternalActions implements ExternalActions {
  FakeExternalActions({this.canOpen = true});

  final bool canOpen;
  final List<String> calls = [];
  final List<MapDestination> directions = [];
  final List<String> shared = [];

  @override
  Future<bool> call(String phoneNumber) async {
    calls.add(phoneNumber);
    return canOpen;
  }

  @override
  Future<bool> openDirections(MapDestination destination) async {
    directions.add(destination);
    return canOpen;
  }

  @override
  Future<void> share(String text) async {
    shared.add(text);
  }
}
