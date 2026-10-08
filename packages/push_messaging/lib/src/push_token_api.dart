abstract class PushTokenApi {
  Future<void> register({required String token, required String platform, required String locale});

  Future<void> unregister();
}
