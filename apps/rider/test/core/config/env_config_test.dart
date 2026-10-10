import 'package:rider_app/core/config/env_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('exposes the values it was constructed with', () {
    const config = EnvConfig(
      apiBaseUrl: 'http://localhost:8080',
      environment: 'test',
      placesApiKey: 'test-key',
    );

    expect(config.apiBaseUrl, 'http://localhost:8080');
    expect(config.environment, 'test');
    expect(config.placesApiKey, 'test-key');
  });
}
