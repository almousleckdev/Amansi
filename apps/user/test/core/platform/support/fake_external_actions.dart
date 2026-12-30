import 'dart:typed_data';

import 'package:amansi_external_links/amansi_external_links.dart';
import 'package:user_app/core/platform/external_actions.dart';

class FakeExternalActions implements ExternalActions {
  int openedAppSettings = 0;
  final List<Uri> openedLinks = [];

  @override
  Future<bool> openLink(Uri uri) async {
    openedLinks.add(uri);
    return true;
  }

  @override
  Future<bool> openAppSettings() async {
    openedAppSettings++;
    return true;
  }

  FakeExternalActions({this.canOpen = true});

  final bool canOpen;
  final List<String> calls = [];
  final List<MapDestination> directions = [];
  final List<String> shared = [];
  final List<({Uint8List bytes, String fileName, String text})> sharedImages = [];
  final List<({Uint8List bytes, String fileName})> savedImages = [];
  bool canSave = true;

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

  @override
  Future<void> shareImage({required Uint8List bytes, required String fileName, required String text}) async {
    sharedImages.add((bytes: bytes, fileName: fileName, text: text));
  }

  @override
  Future<bool> saveImage({required Uint8List bytes, required String fileName}) async {
    if (canSave) savedImages.add((bytes: bytes, fileName: fileName));
    return canSave;
  }
}
