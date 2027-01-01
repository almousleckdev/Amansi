import 'package:amansi_external_links/amansi_external_links.dart';
import 'package:flutter/foundation.dart';

abstract interface class SharingActions implements ExternalActions {
  Future<void> share(String text);

  Future<void> shareImage({required Uint8List bytes, required String fileName, required String text});

  Future<bool> saveImage({required Uint8List bytes, required String fileName});
}
