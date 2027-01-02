import 'package:user_app/core/config/customer_env_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('exposes the values it was constructed with', () {
    const config = CustomerEnvConfig(apiBaseUrl: 'http://localhost:8080', placesApiKey: 'test-places-api-key');

    expect(config.apiBaseUrl, 'http://localhost:8080');
  });

  test('reads the device location by default', () {
    const config = CustomerEnvConfig(apiBaseUrl: 'http://localhost:8080', placesApiKey: 'test-places-api-key');

    expect(config.useDeviceLocation, isTrue);
  });

  test('can be told not to read the device location', () {
    const config = CustomerEnvConfig(
      apiBaseUrl: 'http://localhost:8080',
      placesApiKey: 'test-places-api-key',
      useDeviceLocation: false,
    );

    expect(config.useDeviceLocation, isFalse);
  });

  test('has no Google server client id until one is configured', () {
    const config = CustomerEnvConfig(apiBaseUrl: 'http://localhost:8080', placesApiKey: 'test-places-api-key');

    expect(config.googleServerClientId, isEmpty);
  });

  test('carries the Google server client id it was given', () {
    const config = CustomerEnvConfig(
      apiBaseUrl: 'http://localhost:8080',
      placesApiKey: 'test-places-api-key',
      googleServerClientId: 'web-client.apps.googleusercontent.com',
    );

    expect(config.googleServerClientId, 'web-client.apps.googleusercontent.com');
  });
}
