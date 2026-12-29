abstract interface class CallTone {
  Future<void> play({required bool speaker});

  Future<void> stop();
}
