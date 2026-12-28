import 'package:amansi_env_config/amansi_env_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('resolveApiBaseUrl', () {
    test('a release build without a configured address uses the live backend', () {
      expect(resolveApiBaseUrl(configured: '', isRelease: true), 'https://api.naddinaexpress.com');
    });

    test('a development build without a configured address uses the local backend', () {
      expect(resolveApiBaseUrl(configured: '', isRelease: false), 'http://localhost:8080');
    });

    test('a configured address always wins', () {
      const staging = 'https://staging.example.com';

      expect(resolveApiBaseUrl(configured: staging, isRelease: true), staging);
      expect(resolveApiBaseUrl(configured: staging, isRelease: false), staging);
    });
  });
}
