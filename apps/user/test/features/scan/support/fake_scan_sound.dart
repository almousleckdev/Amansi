import 'package:user_app/features/scan/data/scan_sound.dart';

class FakeScanSound implements ScanSound {
  int played = 0;

  @override
  Future<void> play() async => played++;

  @override
  Future<void> dispose() async {}
}
