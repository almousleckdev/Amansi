import 'package:user_app/core/config/env_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('exposes the values it was constructed with', () {
    const config = EnvConfig(
      apiBaseUrl: 'http://localhost:8080',
      environment: 'test',
      placesApiKey: 'test-places-api-key',
    );

    expect(config.apiBaseUrl, 'http://localhost:8080');
    expect(config.environment, 'test');
  });

  test('reads the device location by default', () {
    const config = EnvConfig(
      apiBaseUrl: 'http://localhost:8080',
      environment: 'test',
      placesApiKey: 'test-places-api-key',
    );

    expect(config.useDeviceLocation, isTrue);
  });

  test('can be told not to read the device location', () {
    const config = EnvConfig(
      apiBaseUrl: 'http://localhost:8080',
      environment: 'test',
      placesApiKey: 'test-places-api-key',
      useDeviceLocation: false,
    );

    expect(config.useDeviceLocation, isFalse);
  });
}
