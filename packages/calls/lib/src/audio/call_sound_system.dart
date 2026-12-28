abstract interface class CallSoundSystem {
  Future<void> prepare();

  Future<void> setSpeaker(bool speaker);

  Future<void> dispose();
}
