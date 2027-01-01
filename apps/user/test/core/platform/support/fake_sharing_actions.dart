import 'dart:typed_data';

import 'package:amansi_external_links/testing.dart';
import 'package:user_app/core/platform/sharing_actions.dart';

class FakeSharingActions extends FakeExternalActions implements SharingActions {
  final List<String> shared = [];
  final List<({Uint8List bytes, String fileName, String text})> sharedImages = [];
  final List<({Uint8List bytes, String fileName})> savedImages = [];
  bool canSave = true;

  @override
  Future<void> share(String text) async => shared.add(text);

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
