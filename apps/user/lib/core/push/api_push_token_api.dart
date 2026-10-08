import 'package:amansi_push/amansi_push.dart';

import '../network/api_client.dart';

class ApiPushTokenApi implements PushTokenApi {
  ApiPushTokenApi(this._client);

  static const _path = '/api/v1/customer/devices/push-token';

  final ApiClient _client;

  @override
  Future<void> register({required String token, required String platform, required String locale}) async {
    await _client.put(_path, data: {'token': token, 'platform': platform, 'locale': locale});
  }

  @override
  Future<void> unregister() async {
    await _client.delete(_path);
  }
}
