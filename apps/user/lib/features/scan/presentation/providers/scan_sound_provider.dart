import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/device_scan_sound.dart';
import '../../data/scan_sound.dart';

final scanSoundProvider = Provider<ScanSound>((ref) {
  final sound = DeviceScanSound();
  ref.onDispose(sound.dispose);
  return sound;
});
