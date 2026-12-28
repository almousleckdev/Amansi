import 'dart:async';

import '../audio/microphone_access.dart';

class FakeMicrophoneAccess implements MicrophoneAccess {
  bool allowed = true;
  bool silent = false;
  int requests = 0;

  @override
  Future<bool> request() {
    requests++;
    return silent ? Completer<bool>().future : Future.value(allowed);
  }
}
