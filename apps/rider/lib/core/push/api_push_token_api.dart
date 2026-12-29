import 'package:amansi_push/amansi_push.dart';

import '../network/api_client.dart';

class ApiPushTokenApi implements PushTokenApi {
  ApiPushTokenApi(this._client) : _path = '/api/v1/driver/devices/push-token', _bearerToken = null;

  ApiPushTokenApi.forApplicant(this._client, String applicantToken)
    : _path = '/api/v1/driver/profile/push-token',
      _bearerToken = applicantToken;

  final ApiClient _client;
  final String _path;
  final String? _bearerToken;

  @override
  Future<void> register({required String token, required String platform, required String locale}) async {
    await _client.put(_path, data: {'token': token, 'platform': platform, 'locale': locale}, bearerToken: _bearerToken);
  }

  @override
  Future<void> unregister() async {
    await _client.delete(_path, bearerToken: _bearerToken);
  }
}
