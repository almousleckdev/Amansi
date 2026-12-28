import 'package:flutter/services.dart';
import 'package:record/record.dart';

import 'microphone_access.dart';

class DeviceMicrophoneAccess implements MicrophoneAccess {
  @override
  Future<bool> request() async {
    final recorder = AudioRecorder();
    try {
      return await recorder.hasPermission();
    } on PlatformException {
      return false;
    } finally {
      await recorder.dispose();
    }
  }
}
