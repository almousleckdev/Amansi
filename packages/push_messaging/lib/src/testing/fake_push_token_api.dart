import '../push_token_api.dart';

class FakePushTokenApi implements PushTokenApi {
  final List<String> calls = [];
  Exception? failure;

  @override
  Future<void> register({required String token, required String platform, required String locale}) async {
    calls.add('register:$token:$platform:$locale');
    if (failure != null) throw failure!;
  }

  @override
  Future<void> unregister() async {
    calls.add('unregister');
    if (failure != null) throw failure!;
  }
}
