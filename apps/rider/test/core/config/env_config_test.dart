import 'package:amansi_env_config/amansi_env_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('exposes the values it was constructed with', () {
    const config = EnvConfig(apiBaseUrl: 'http://localhost:8080', placesApiKey: 'test-key');

    expect(config.apiBaseUrl, 'http://localhost:8080');
    expect(config.placesApiKey, 'test-key');
  });
}
