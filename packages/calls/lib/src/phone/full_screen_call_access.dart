abstract interface class FullScreenCallAccess {
  Future<bool> isMissing();

  Future<void> request();
}
