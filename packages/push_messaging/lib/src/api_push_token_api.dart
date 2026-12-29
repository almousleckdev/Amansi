import 'package:amansi_network/amansi_network.dart';

import 'push_token_api.dart';

class ApiPushTokenApi implements PushTokenApi {
  const ApiPushTokenApi(this._client, {required this.path, this.bearerToken});

  final ApiClient _client;
  final String path;
  final String? bearerToken;

  @override
  Future<void> register({required String token, required String platform, required String locale}) async {
    await _client.put(path, data: {'token': token, 'platform': platform, 'locale': locale}, bearerToken: bearerToken);
  }

  @override
  Future<void> unregister() async {
    await _client.delete(path, bearerToken: bearerToken);
  }
}
