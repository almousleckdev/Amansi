import 'package:amansi_external_links/amansi_external_links.dart';
import 'package:flutter/foundation.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';

import 'sharing_actions.dart';

class DeviceSharingActions extends DeviceExternalActions implements SharingActions {
  const DeviceSharingActions(super.platform);

  @override
  Future<void> share(String text) async {
    await SharePlus.instance.share(ShareParams(text: text));
  }

  @override
  Future<void> shareImage({required Uint8List bytes, required String fileName, required String text}) async {
    await SharePlus.instance.share(
      ShareParams(
        text: text,
        files: [XFile.fromData(bytes, mimeType: 'image/png', name: fileName)],
        fileNameOverrides: [fileName],
      ),
    );
  }

  @override
  Future<bool> saveImage({required Uint8List bytes, required String fileName}) async {
    try {
      await Gal.putImageBytes(bytes, name: fileName);
      return true;
    } on Object {
      return false;
    }
  }
}
