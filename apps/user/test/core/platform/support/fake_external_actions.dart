import 'package:user_app/core/platform/external_actions.dart';
import 'package:user_app/core/platform/map_destination.dart';

class FakeExternalActions implements ExternalActions {
  FakeExternalActions({this.canOpen = true});

  final bool canOpen;
  final List<String> calls = [];
  final List<String> messaged = [];
  final List<MapDestination> directions = [];
  final List<String> shared = [];

  @override
  Future<bool> call(String phoneNumber) async {
    calls.add(phoneNumber);
    return canOpen;
  }

  @override
  Future<bool> sendSms(String phoneNumber) async {
    messaged.add(phoneNumber);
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
