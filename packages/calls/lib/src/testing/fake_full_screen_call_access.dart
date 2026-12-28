import '../phone/full_screen_call_access.dart';

class FakeFullScreenCallAccess implements FullScreenCallAccess {
  bool missing = false;
  int requests = 0;

  @override
  Future<bool> isMissing() async => missing;

  @override
  Future<void> request() async => requests++;
}
